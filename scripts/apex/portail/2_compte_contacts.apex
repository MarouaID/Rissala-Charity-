// Portail - etape 2 : compte partenaire et contacts des assistantes de test.
// A lancer APRES 1_role.apex.
Account[] existants = [SELECT Id FROM Account WHERE Name = 'Assistantes sociales Rissala' LIMIT 1];
Account compte;
if (existants.isEmpty()) {
    compte = new Account(Name = 'Assistantes sociales Rissala', OwnerId = UserInfo.getUserId());
    // NPSP : on cree un compte de type Organisation (pas un foyer)
    RecordType[] rt = [SELECT Id FROM RecordType
                       WHERE SobjectType = 'Account' AND DeveloperName = 'Organization' LIMIT 1];
    if (!rt.isEmpty()) {
        compte.RecordTypeId = rt[0].Id;
    }
    insert compte;
} else {
    compte = existants[0];
}
// Un compte doit etre "partenaire" pour accueillir des utilisateurs Partner Community
compte.IsPartner = true;
update compte;

Contact[] contacts = new Contact[]{
    new Contact(FirstName = 'Salma', LastName = 'Amrani', AccountId = compte.Id,
                Email = 'salma.amrani@exemple.org', Title = 'Assistante sociale'),
    new Contact(FirstName = 'Nadia', LastName = 'Berrada', AccountId = compte.Id,
                Email = 'nadia.berrada@exemple.org', Title = 'Assistante sociale')
};
insert contacts;
System.debug('Compte partenaire et ' + contacts.size() + ' contacts crees.');
