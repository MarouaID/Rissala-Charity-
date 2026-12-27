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

    private static Visite__c visiteAncienne() {
        return [SELECT Id FROM Visite__c WHERE Date_visite__c < TODAY LIMIT 1];
    }

    private static Visite__c visiteRecente() {
        return [SELECT Id FROM Visite__c WHERE Date_visite__c = TODAY LIMIT 1];
    }

    // Données de test : une mère, un enfant, une visite il y a 6 mois et une aujourd'hui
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

        insert new List<Visite__c>{
            new Visite__c(
                Orphelin__c = enfant.Id,
                Date_visite__c = Date.today().addMonths(-6),
                Observations__c = 'Enfant en bonne santé, bons résultats scolaires.'
            ),
            new Visite__c(
                Orphelin__c = enfant.Id,
                Date_visite__c = Date.today(),
                Observations__c = 'L\'enfant a de la fièvre depuis une semaine.',
                Besoins_identifies__c = 'Soins médicaux;Vêtements'
            )
        };
    }

    @IsTest
    static void leResumeLUrgenceEtLEvolutionSontEcrits() {
        String reponse = reponseGemini(new List<String>{
            '{"resume": "Résumé de test.", "niveau_urgence": "Élevé", ',
            '"evolution": "La santé s\'est dégradée."}'
        });
        Test.setMock(HttpCalloutMock.class, new FausseReponseGemini(200, reponse));
        Visite__c v = visiteRecente();

        Test.startTest();
        RIS_ResumeIA.genererResumes(new List<Id>{ v.Id });
        Test.stopTest();   // force l'exécution du travail en arrière-plan

        v = [SELECT Resume_IA__c, Niveau_urgence__c, Evolution_IA__c FROM Visite__c WHERE Id = :v.Id];
        Assert.areEqual('Résumé de test.', v.Resume_IA__c, 'Le résumé doit être écrit.');
        Assert.areEqual('Élevé', v.Niveau_urgence__c, 'Le niveau proposé doit être écrit s\'il était vide.');
        Assert.areEqual('La santé s\'est dégradée.', v.Evolution_IA__c, 'L\'évolution doit être écrite.');
    }

    @IsTest
    static void unePremiereVisiteNAPasDEvolution() {
        String reponse = reponseGemini(new List<String>{ '{"resume": "Résumé de test.", "niveau_urgence": "Faible"}' });
        Test.setMock(HttpCalloutMock.class, new FausseReponseGemini(200, reponse));
        Visite__c v = visiteAncienne();

        Test.startTest();
        RIS_ResumeIA.genererResumes(new List<Id>{ v.Id });
        Test.stopTest();

        v = [SELECT Evolution_IA__c FROM Visite__c WHERE Id = :v.Id];
        Assert.areEqual(RIS_ResumeIAService.PREMIERE_VISITE, v.Evolution_IA__c, 'Sans visite précédente, le texte fixe doit être écrit.');
    }

    @IsTest
    static void leNiveauChoisiParLAssistanteEstConserve() {
        Visite__c v = visiteRecente();
        v.Niveau_urgence__c = 'Faible';
        update v;

        String reponse = reponseGemini(new List<String>{ '{"resume": "Résumé de test.", "niveau_urgence": "Élevé", "evolution": "x"}' });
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
        Visite__c v = visiteRecente();

        Test.startTest();
        RIS_ResumeIA.genererResumes(new List<Id>{ v.Id });
        Test.stopTest();

        v = [SELECT Resume_IA__c, Niveau_urgence__c, Evolution_IA__c FROM Visite__c WHERE Id = :v.Id];
        Assert.isNull(v.Resume_IA__c, 'En cas d\'erreur, Résumé IA doit rester vide.');
        Assert.isNull(v.Niveau_urgence__c, 'En cas d\'erreur, le niveau doit rester vide.');
        Assert.isNull(v.Evolution_IA__c, 'En cas d\'erreur, Évolution IA doit rester vide.');
    }

    @IsTest
    static void laVisitePrecedenteEstLaBonne() {
        List<Visite__c> historique = [
            SELECT Id, Orphelin__c, CreatedDate, Date_visite__c
            FROM Visite__c
            ORDER BY Date_visite__c DESC, CreatedDate DESC
        ];
        Visite__c recente = historique[0];
        Visite__c ancienne = historique[1];

        Assert.areEqual(ancienne.Id, RIS_ResumeIAService.trouverPrecedente(recente, historique).Id, 'La précédente de la récente est l\'ancienne.');
        Assert.isNull(RIS_ResumeIAService.trouverPrecedente(ancienne, historique), 'La plus ancienne n\'a pas de précédente.');
    }

    @IsTest
    static void laConsigneContientLaVisitePrecedente() {
        Visite__c actuelle = new Visite__c(Observations__c = 'Fièvre.');
        Visite__c precedente = new Visite__c(Observations__c = 'Bonne santé.');

        String avec = RIS_ResumeIAService.construireConsigne(actuelle, precedente);
        String sans = RIS_ResumeIAService.construireConsigne(actuelle);

        Assert.isTrue(avec.contains('VISITE PRÉCÉDENTE'), 'La visite précédente doit être envoyée.');
        Assert.isTrue(avec.contains('Bonne santé.'), 'Les observations précédentes doivent être envoyées.');
        Assert.isTrue(avec.contains('"evolution"'), 'L\'évolution doit être demandée.');
        Assert.isFalse(sans.contains('VISITE PRÉCÉDENTE'), 'Sans précédente, rien ne doit être envoyé.');
        Assert.isFalse(sans.contains('"evolution"'), 'Sans précédente, l\'évolution ne doit pas être demandée.');
    }

    @IsTest
    static void unNiveauHorsListeEstIgnore() {
        RIS_ResumeIAService.Resultat r = RIS_ResumeIAService.lireResultat('{"resume": "Texte.", "niveau_urgence": "Critique"}');
        Assert.areEqual('Texte.', r.resume, 'Le résumé doit être lu.');
        Assert.isNull(r.niveauUrgence, 'Un niveau qui n\'est pas dans la liste doit être ignoré.');
    }

    @IsTest
    static void uneReponseIllisibleRenvoieNull() {
        Assert.isNull(RIS_ResumeIAService.lireResultat('ceci n\'est pas du JSON'), 'Une réponse illisible doit renvoyer null.');
    }

    @IsTest
    static void laConsigneIgnoreLesRubriquesVides() {
        Visite__c v = new Visite__c(
            Observations__c = 'Enfant en bonne santé.',
            Besoins_identifies__c = 'Logement;Autre'
        );

        String consigne = RIS_ResumeIAService.construireConsigne(v);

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

        @IsTest
    static void uneVisiteUrgenceNEstJamaisFaible() {
        Visite__c v = new Visite__c(Type_visite__c = 'Urgence');
        RIS_ResumeIAService.Resultat r = new RIS_ResumeIAService.Resultat();
        r.niveauUrgence = 'Faible';

        RIS_ResumeIAService.appliquerReglesFixes(v, r);

        Assert.areEqual('Moyen', r.niveauUrgence, 'Une visite d\'urgence classée Faible par l\'IA doit passer à Moyen.');
    }

    @IsTest
    static void uneVisiteAnnuelleFaibleResteFaible() {
        Visite__c v = new Visite__c(Type_visite__c = 'Annuelle');
        RIS_ResumeIAService.Resultat r = new RIS_ResumeIAService.Resultat();
        r.niveauUrgence = 'Faible';

        RIS_ResumeIAService.appliquerReglesFixes(v, r);

        Assert.areEqual('Faible', r.niveauUrgence, 'La règle ne concerne que les visites d\'urgence.');
    }
}