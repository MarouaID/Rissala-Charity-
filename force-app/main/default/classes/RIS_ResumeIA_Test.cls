@IsTest
private class RIS_ResumeIA_Test {

    // La doublure : fait semblant d'être Gemini et renvoie une réponse écrite à la main
    private class FausseReponseGemini implements HttpCalloutMock {
        private Integer statut;
        private String corps;

        FausseReponseGemini(Integer statut, String corps) {
            this.statut = statut;
            this.corps = corps;
        }

        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(statut);
            res.setBody(corps);
            return res;
        }
    }

    // Fabrique une réponse Gemini dont le texte arrive en plusieurs morceaux
    private static String reponseGemini(List<String> morceaux) {
        List<Object> parts = new List<Object>();
        for (String m : morceaux) {
            parts.add(new Map<String, Object>{ 'text' => m });
        }
        Map<String, Object> content = new Map<String, Object>{ 'parts' => parts };
        Map<String, Object> candidat = new Map<String, Object>{ 'content' => content };
        return JSON.serialize(new Map<String, Object>{ 'candidates' => new List<Object>{ candidat } });
    }

    // Données de test : une mère, un enfant, une visite sans niveau d'urgence
    @TestSetup
    static void creerDonnees() {
        Beneficiaire__c mere = new Beneficiaire__c(Name = 'Mère Test', Statut__c = 'Active');
        insert mere;

        Orphelin__c enfant = new Orphelin__c(
            Name = 'Enfant Test',
            Beneficiaire__c = mere.Id,
            Date_de_naissance__c = Date.newInstance(2015, 1, 1)
        );
        insert enfant;

        insert new Visite__c(
            Orphelin__c = enfant.Id,
            Observations__c = 'L\'enfant a de la fièvre depuis une semaine.',
            Besoins_identifies__c = 'Soins médicaux;Vêtements'
        );
    }

    @IsTest
    static void leResumeEtLUrgenceSontEcrits() {
        String reponse = reponseGemini(new List<String>{
            '{"resume": "Résumé de test.", ',
            '"niveau_urgence": "Élevé"}'
        });
        Test.setMock(HttpCalloutMock.class, new FausseReponseGemini(200, reponse));
        Visite__c v = [SELECT Id FROM Visite__c LIMIT 1];

        Test.startTest();
        RIS_ResumeIA.genererResumes(new List<Id>{ v.Id });
        Test.stopTest();   // force l'exécution du travail en arrière-plan

        v = [SELECT Resume_IA__c, Niveau_urgence__c FROM Visite__c WHERE Id = :v.Id];
        Assert.areEqual('Résumé de test.', v.Resume_IA__c, 'Le résumé doit être écrit.');
        Assert.areEqual('Élevé', v.Niveau_urgence__c, 'Le niveau proposé doit être écrit s\'il était vide.');
    }

    @IsTest
    static void leNiveauChoisiParLAssistanteEstConserve() {
        Visite__c v = [SELECT Id FROM Visite__c LIMIT 1];
        v.Niveau_urgence__c = 'Faible';
        update v;

        String reponse = reponseGemini(new List<String>{ '{"resume": "Résumé de test.", "niveau_urgence": "Élevé"}' });
        Test.setMock(HttpCalloutMock.class, new FausseReponseGemini(200, reponse));

        Test.startTest();
        RIS_ResumeIA.genererResumes(new List<Id>{ v.Id });
        Test.stopTest();

        v = [SELECT Resume_IA__c, Niveau_urgence__c FROM Visite__c WHERE Id = :v.Id];
        Assert.areEqual('Résumé de test.', v.Resume_IA__c, 'Le résumé doit être écrit.');
        Assert.areEqual('Faible', v.Niveau_urgence__c, 'L\'IA ne doit pas écraser le choix de l\'assistante.');
    }

    @IsTest
    static void uneErreurDeGeminiNeChangeRien() {
        Test.setMock(HttpCalloutMock.class, new FausseReponseGemini(500, '{"error":"panne"}'));
        Visite__c v = [SELECT Id FROM Visite__c LIMIT 1];

        Test.startTest();
        RIS_ResumeIA.genererResumes(new List<Id>{ v.Id });
        Test.stopTest();

        v = [SELECT Resume_IA__c, Niveau_urgence__c FROM Visite__c WHERE Id = :v.Id];
        Assert.isNull(v.Resume_IA__c, 'En cas d\'erreur, Résumé IA doit rester vide.');
        Assert.isNull(v.Niveau_urgence__c, 'En cas d\'erreur, le niveau doit rester vide.');
    }

    @IsTest
    static void unNiveauHorsListeEstIgnore() {
        RIS_ResumeIA.Resultat r = RIS_ResumeIA.lireResultat('{"resume": "Texte.", "niveau_urgence": "Critique"}');
        Assert.areEqual('Texte.', r.resume, 'Le résumé doit être lu.');
        Assert.isNull(r.niveauUrgence, 'Un niveau qui n\'est pas dans la liste doit être ignoré.');
    }

    @IsTest
    static void uneReponseIllisibleRenvoieNull() {
        Assert.isNull(RIS_ResumeIA.lireResultat('ceci n\'est pas du JSON'), 'Une réponse illisible doit renvoyer null.');
    }

    @IsTest
    static void laConsigneIgnoreLesRubriquesVides() {
        Visite__c v = new Visite__c(
            Observations__c = 'Enfant en bonne santé.',
            Besoins_identifies__c = 'Logement;Autre'
        );

        String consigne = RIS_ResumeIA.construireConsigne(v);

        Assert.isTrue(consigne.contains('Observations : Enfant en bonne santé.'), 'Les observations doivent être envoyées.');
        Assert.isTrue(consigne.contains('Logement, Autre'), 'Les besoins doivent être séparés par des virgules.');
        Assert.isFalse(consigne.contains('Situation scolaire'), 'Une rubrique vide ne doit pas être envoyée.');
    }

    @IsTest
    static void uneListeVideNeLanceRien() {
        Test.startTest();
        RIS_ResumeIA.genererResumes(new List<Id>());
        Test.stopTest();

        Assert.areEqual(0, [SELECT COUNT() FROM AsyncApexJob WHERE JobType = 'Queueable'], 'Aucun travail ne doit être lancé.');
    }
}