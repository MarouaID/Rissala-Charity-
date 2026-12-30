@IsTest
private class RIS_RapportParrain_Test {

    // La doublure : fait semblant d'être Gemini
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

    // Fabrique une réponse Gemini en texte simple
    private static String reponseTexte(String texte) {
        Map<String, Object> content = new Map<String, Object>{
            'parts' => new List<Object>{ new Map<String, Object>{ 'text' => texte } }
        };
        Map<String, Object> candidat = new Map<String, Object>{ 'content' => content };
        return JSON.serialize(new Map<String, Object>{ 'candidates' => new List<Object>{ candidat } });
    }

    private static Visite__c visiteAvecParrain() {
        return [SELECT Id FROM Visite__c WHERE Orphelin__r.Parrain__c != null LIMIT 1];
    }

    private static Visite__c visiteSansParrain() {
        return [SELECT Id FROM Visite__c WHERE Orphelin__r.Parrain__c = null LIMIT 1];
    }

    // Données : une mère, un parrain, un enfant parrainé et un enfant non parrainé, chacun avec une visite
    @TestSetup
    static void creerDonnees() {
        Beneficiaire__c mere = new Beneficiaire__c(Name = 'Mère Test', Statut__c = 'Active');
        insert mere;

        Contact parrain = new Contact(FirstName = 'Ouli', LastName = 'Test', Email = 'parrain.test@example.com');
        insert parrain;

        Orphelin__c parraine = new Orphelin__c(
            Name = 'Yassine Test', Beneficiaire__c = mere.Id,
            Date_de_naissance__c = Date.newInstance(2015, 1, 1), Parrain__c = parrain.Id
        );
        Orphelin__c nonParraine = new Orphelin__c(
            Name = 'Amine Test', Beneficiaire__c = mere.Id,
            Date_de_naissance__c = Date.newInstance(2016, 1, 1)
        );
        insert new List<Orphelin__c>{ parraine, nonParraine };

        insert new List<Visite__c>{
            new Visite__c(Orphelin__c = parraine.Id, Observations__c = 'Bonne visite.', Resume_IA__c = 'L\'enfant progresse.'),
            new Visite__c(Orphelin__c = nonParraine.Id, Observations__c = 'Bonne visite.', Resume_IA__c = 'L\'enfant progresse.')
        };
    }

    @IsTest
    static void leMessageEstRedigeEtEnregistre() {
        Test.setMock(HttpCalloutMock.class, new FausseReponseGemini(200, reponseTexte('Yassine progresse bien à l\'école.')));
        Visite__c v = visiteAvecParrain();

        Test.startTest();
        RIS_RapportParrain.envoyer(new List<Id>{ v.Id });
        Test.stopTest();

        v = [SELECT Message_parrain__c FROM Visite__c WHERE Id = :v.Id];
        Assert.isTrue(v.Message_parrain__c.startsWith('Bonjour Ouli,'), 'Le message doit saluer le parrain.');
        Assert.isTrue(v.Message_parrain__c.contains('Yassine progresse bien à l\'école.'), 'Le paragraphe de l\'IA doit être inclus.');
        Assert.isTrue(v.Message_parrain__c.contains('L\'équipe de l\'association Rissala'), 'La signature doit être présente.');
    }

    @IsTest
    static void sansParrainRienNEstEnvoye() {
        Test.setMock(HttpCalloutMock.class, new FausseReponseGemini(200, reponseTexte('Texte.')));
        Visite__c v = visiteSansParrain();

        Test.startTest();
        RIS_RapportParrain.envoyer(new List<Id>{ v.Id });
        Test.stopTest();

        v = [SELECT Message_parrain__c FROM Visite__c WHERE Id = :v.Id];
        Assert.isNull(v.Message_parrain__c, 'Sans parrain, aucun message ne doit être créé.');
    }

        @IsTest
    static void unMessageDejaEnvoyeNEstPasRenvoye() {
        Visite__c v = RIS_VisiteSelector.pourRapportParrain(new List<Id>{ visiteAvecParrain().Id })[0];

        Assert.isTrue(RIS_RapportParrainService.peutEnvoyer(v), 'Avec un parrain et sans message, l\'envoi est autorisé.');

        v.Message_parrain__c = 'Déjà envoyé.';   // en mémoire seulement, sans écriture en base
        Assert.isFalse(RIS_RapportParrainService.peutEnvoyer(v), 'Un message déjà envoyé ne doit pas être renvoyé.');
    }
    @IsTest
    static void uneErreurDeGeminiNEnvoieRien() {
        Test.setMock(HttpCalloutMock.class, new FausseReponseGemini(500, '{"error":"panne"}'));
        Visite__c v = visiteAvecParrain();

        Test.startTest();
        RIS_RapportParrain.envoyer(new List<Id>{ v.Id });
        Test.stopTest();

        v = [SELECT Message_parrain__c FROM Visite__c WHERE Id = :v.Id];
        Assert.isNull(v.Message_parrain__c, 'En cas d\'erreur, aucun message ne doit être créé.');
    }

    @IsTest
    static void laConsigneProtegeLesDonneesSensibles() {
        Visite__c v = RIS_VisiteSelector.pourRapportParrain(new List<Id>{ visiteAvecParrain().Id })[0];

        String consigne = RIS_RapportParrainService.construireConsigne(v);

        Assert.isTrue(consigne.contains('Règles de confidentialité'), 'La consigne doit contenir les règles de confidentialité.');
        Assert.isTrue(consigne.contains('Prénom de l\'enfant : Yassine'), 'Seul le prénom de l\'enfant doit être envoyé.');
        Assert.isFalse(consigne.contains('Yassine Test'), 'Le nom complet ne doit pas être envoyé.');
    }

    @IsTest
    static void uneListeVideNeLanceRien() {
        Test.startTest();
        RIS_RapportParrain.envoyer(new List<Id>());
        Test.stopTest();

        Assert.areEqual(0, [SELECT COUNT() FROM AsyncApexJob WHERE JobType = 'Queueable'], 'Aucun travail ne doit être lancé.');
    }

     // L'e-mail part de l'adresse « Association Rissala » si elle existe dans l'org,
    // sinon il garde simplement ce nom d'affichage (les deux ne peuvent pas être combinés).
    @IsTest
    static void lExpediteurEstLAssociation() {
        Contact parrain = [SELECT Id FROM Contact LIMIT 1];
        Visite__c v = new Visite__c();
        v.Orphelin__r = new Orphelin__c(Name = 'Yassine Test', Parrain__c = parrain.Id);

        Messaging.SingleEmailMessage mail = RIS_RapportParrainService.preparerEmail(v, 'Message de test');

        Id adresse = RIS_RapportParrainService.adresseOrganisation();
        if (adresse != null) {
            Assert.areEqual(adresse, mail.getOrgWideEmailAddressId(), 'Doit partir de l\'adresse de l\'association');
            Assert.isNull(mail.getSenderDisplayName(), 'Pas de nom d\'affichage en plus de l\'adresse');
        } else {
            Assert.areEqual(RIS_RapportParrainService.EXPEDITEUR, mail.getSenderDisplayName(), 'Nom d\'affichage attendu');
            Assert.isNull(mail.getOrgWideEmailAddressId(), 'Aucune adresse de l\'organisation');
        }
    }

}