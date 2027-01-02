// La logique du rapport annuel au parrain.
public with sharing class RIS_RapportParrainService {

    // Nom d'affichage de l'adresse e-mail de l'organisation (Configuration >
    // Adresses e-mail de l'organisation). Si elle existe, les rapports partent
    // toujours de cette adresse, quelle que soit la personne qui valide la visite.
    public static final String EXPEDITEUR = 'Association Rissala';
    private static Boolean adresseCherchee = false;
    private static Id idAdresseOrganisation;

    // Rédige le message, l'enregistre sur la visite et l'envoie au parrain
    public static void envoyerRapports(List<Id> visiteIds) {
        List<Visite__c> visites = RIS_VisiteSelector.pourRapportParrain(visiteIds);

        List<Visite__c> aMettreAJour = new List<Visite__c>();
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

        for (Visite__c v : visites) {
            if (!peutEnvoyer(v)) {
                continue;
            }
            String paragraphe = RIS_GeminiClient.generer(construireConsigne(v), false);
            if (String.isBlank(paragraphe)) {
                continue;
            }
            String message = composerMessage(v, paragraphe);
            aMettreAJour.add(new Visite__c(Id = v.Id, Message_parrain__c = message));
            emails.add(preparerEmail(v, message));
        }

        // D'abord enregistrer (archive), ensuite envoyer
        if (!aMettreAJour.isEmpty()) {
            update aMettreAJour;
        }
        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails, false);
        }
    }

    // On n'envoie qu'une fois, et seulement s'il y a un parrain avec une adresse e-mail
    public static Boolean peutEnvoyer(Visite__c v) {
        return String.isBlank(v.Message_parrain__c)
            && v.Orphelin__r.Parrain__c != null
            && String.isNotBlank(v.Orphelin__r.Parrain__r.Email);
    }

    // La consigne : un seul paragraphe, avec des règles de confidentialité
    public static String construireConsigne(Visite__c v) {
        String consigne = 'Tu rédiges, pour l\'association marocaine Rissala, un paragraphe de nouvelles destiné au parrain d\'un orphelin. '
            + 'Écris en français, sur un ton chaleureux et respectueux, 4 à 5 phrases, en texte simple, '
            + 'sans titre, sans formule de salutation et sans signature. '
            + 'Règles de confidentialité : ne mentionne aucun diagnostic ni détail médical précis, '
            + 'ni la situation financière ou les difficultés de la famille ; '
            + 'parle de la scolarité, du bien-être général et des progrès de l\'enfant. '
            + 'N\'invente aucun fait absent des informations ci-dessous et reste nuancé (pas d\'exagération). '
            + 'Ne remercie pas le parrain et ne rappelle pas qu\'il s\'agit d\'une visite annuelle : '
            + 'le message qui entoure ton paragraphe le fait déjà.\n\n';
        consigne += ligne('Prénom de l\'enfant', prenom(v.Orphelin__r.Name));
        consigne += ligne('Sexe', v.Orphelin__r.Sexe__c);
        consigne += ligne('Niveau scolaire', v.Orphelin__r.Niveau_scolaire__c);
        consigne += ligne('Situation scolaire', v.Situation_scolaire__c);
        consigne += ligne('Résumé de la visite annuelle', v.Resume_IA__c);
        consigne += ligne('Évolution depuis la visite précédente', v.Evolution_IA__c);
        return consigne;
    }

    // Le cadre fixe du message, autour du paragraphe écrit par l'IA
    public static String composerMessage(Visite__c v, String paragraphe) {
        String enfant = prenom(v.Orphelin__r.Name);
        String parrain = v.Orphelin__r.Parrain__r.FirstName;
        String salutation = String.isBlank(parrain) ? 'Bonjour,' : 'Bonjour ' + parrain + ',';
        String dateVisite = v.Date_visite__c == null ? '' : ' du ' + v.Date_visite__c.format();

        return salutation + '\n\n'
            + 'Voici des nouvelles de ' + enfant + ', recueillies lors de sa visite annuelle' + dateVisite + '.\n\n'
            + paragraphe.trim() + '\n\n'
            + 'Votre parrainage permet à ' + enfant + ' de grandir dans de meilleures conditions. '
            + 'Merci de tout cœur pour votre fidélité et votre générosité.\n\n'
            + 'Avec toute notre reconnaissance,\n'
            + 'L\'équipe de l\'association Rissala';
    }

    // L'e-mail au parrain, enregistré dans l'historique d'activité de la visite
    public static Messaging.SingleEmailMessage preparerEmail(Visite__c v, String message) {
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setTargetObjectId(v.Orphelin__r.Parrain__c);
        mail.setWhatId(v.Id);
        mail.setSaveAsActivity(true);
        // Salesforce interdit d'utiliser les deux en même temps :
        // l'adresse de l'association si elle existe, sinon le nom d'affichage seul
        Id adresse = adresseOrganisation();
        if (adresse != null) {
            mail.setOrgWideEmailAddressId(adresse);
        } else {
            mail.setSenderDisplayName(EXPEDITEUR);
        }
        mail.setSubject('Des nouvelles de ' + prenom(v.Orphelin__r.Name) + ' - Association Rissala');
        mail.setPlainTextBody(message);
        return mail;
    }

    // L'adresse e-mail de l'organisation « Association Rissala », ou null si elle
    // n'existe pas (par exemple dans une org de développement).
    // Recherchée une seule fois par transaction (une seule requête, même pour 200 visites).
    @TestVisible
    private static Id adresseOrganisation() {
        if (!adresseCherchee) {
            for (OrgWideEmailAddress a : [
                SELECT Id FROM OrgWideEmailAddress WHERE DisplayName = :EXPEDITEUR LIMIT 1
            ]) {
                idAdresseOrganisation = a.Id;
            }
            adresseCherchee = true;
        }
        return idAdresseOrganisation;
    }

    // Le prénom : le premier mot du nom de l'enfant
    private static String prenom(String nomComplet) {
        return String.isBlank(nomComplet) ? '' : nomComplet.trim().split(' ')[0];
    }

    // Ajoute une ligne « Libellé : valeur » seulement si la valeur est renseignée
    private static String ligne(String libelle, String valeur) {
        return String.isBlank(valeur) ? '' : libelle + ' : ' + valeur + '\n';
    }
}