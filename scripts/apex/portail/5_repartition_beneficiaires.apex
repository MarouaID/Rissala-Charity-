// Portail - etape 5 : chaque assistante devient proprietaire de ses beneficiaires.
// Les orphelins et les visites suivent (relation maitre-detail).
// A lancer APRES 4_mots_de_passe_et_acces.apex.
Map<String, String> repartition = new Map<String, String>{
    'Fatima Zahra El Idrissi' => 'salma.amrani.portail@rissala-pfs.org',
    'Khadija Benali'          => 'salma.amrani.portail@rissala-pfs.org',
    'Naima Ouazzani'          => 'nadia.berrada.portail@rissala-pfs.org',
    'Samira Tahiri'           => 'nadia.berrada.portail@rissala-pfs.org'
};

Map<String, Id> idParUsername = new Map<String, Id>();
for (User u : [SELECT Id, Username FROM User WHERE Username IN :repartition.values()]) {
    idParUsername.put(u.Username, u.Id);
}

Beneficiaire__c[] aModifier = new Beneficiaire__c[]{};
for (Beneficiaire__c b : [SELECT Id, Name FROM Beneficiaire__c WHERE Name IN :repartition.keySet()]) {
    b.OwnerId = idParUsername.get(repartition.get(b.Name));
    aModifier.add(b);
}
update aModifier;
for (Beneficiaire__c b : aModifier) {
    System.debug(b.Name + ' -> ' + b.OwnerId);
}
