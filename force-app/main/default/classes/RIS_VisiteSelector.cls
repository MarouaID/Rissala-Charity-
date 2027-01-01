// Toutes les requêtes SOQL sur les visites, à un seul endroit.
public with sharing class RIS_VisiteSelector {

    // Les visites demandées, avec ce qu'il faut pour décider quoi mettre à jour
    public static List<Visite__c> parIds(List<Id> ids) {
        return [
            SELECT Id, Orphelin__c, Niveau_urgence__c
            FROM Visite__c
            WHERE Id IN :ids
        ];
    }

    // Toutes les visites de ces enfants, de la plus récente à la plus ancienne
    public static List<Visite__c> historiqueDesOrphelins(Set<Id> orphelinIds) {
        return [
            SELECT Id, Orphelin__c, CreatedDate, Date_visite__c, Type_visite__c,
                   Situation_scolaire__c, Situation_sante__c, Situation_familiale__c,
                   Observations__c, Besoins_identifies__c
            FROM Visite__c
            WHERE Orphelin__c IN :orphelinIds
            ORDER BY Date_visite__c DESC, CreatedDate DESC
        ];
    }

        // Les visites à transmettre au parrain, avec l'enfant et son parrain
    public static List<Visite__c> pourRapportParrain(List<Id> ids) {
        return [
            SELECT Id, Date_visite__c, Situation_scolaire__c, Resume_IA__c, Evolution_IA__c,
                   Message_parrain__c,
                   Orphelin__r.Name, Orphelin__r.Sexe__c, Orphelin__r.Niveau_scolaire__c,
                   Orphelin__r.Parrain__c, Orphelin__r.Parrain__r.FirstName, Orphelin__r.Parrain__r.Email
            FROM Visite__c
            WHERE Id IN :ids
        ];
    }
}