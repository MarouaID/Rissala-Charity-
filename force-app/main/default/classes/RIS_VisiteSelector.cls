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
}