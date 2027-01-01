// Données fictives - étape 2 (membre B)
// À lancer une minute après donnees_fictives_parrainage.apex, quand NPSP a créé les versements.
// Marque comme reçu le versement du mois en cours de chaque parrainage (alimente le rapport "Dons du mois").
List<Opportunity> versements = [SELECT Id FROM Opportunity
    WHERE npe03__Recurring_Donation__r.Orphelin_parraine__c != null
    AND StageName != 'Closed Won' AND CloseDate = THIS_MONTH];
for (Opportunity o : versements) {
    o.StageName = 'Closed Won';
}
update versements;
