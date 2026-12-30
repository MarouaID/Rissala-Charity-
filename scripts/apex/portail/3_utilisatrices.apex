// Portail - etape 3 : utilisatrices Partner Community liees aux contacts.
// A lancer APRES 2_compte_contacts.apex.
// Remplacer VOTRE_EMAIL par votre propre adresse (non Gmail de preference) :
// les e-mails de mot de passe arriveront chez vous.
String EMAIL = 'VOTRE_EMAIL';
// Profil personnalise clone de Partner Community User
// (Salesforce deconseille les profils externes standard).
String NOM_PROFIL = 'Assistante Rissala';

Profile profil = [SELECT Id FROM Profile WHERE Name = :NOM_PROFIL LIMIT 1];
Contact[] contacts = [SELECT Id, FirstName, LastName FROM Contact
                      WHERE Account.Name = 'Assistantes sociales Rissala'
                      ORDER BY FirstName];

User[] utilisatrices = new User[]{};
for (Contact c : contacts) {
    String identifiant = c.FirstName.toLowerCase() + '.' + c.LastName.toLowerCase();
    utilisatrices.add(new User(
        ContactId = c.Id,
        ProfileId = profil.Id,
        FirstName = c.FirstName,
        LastName = c.LastName,
        Email = EMAIL,
        Username = identifiant + '.portail@rissala-pfs.org',
        Alias = (c.FirstName.left(1) + c.LastName).left(8).toLowerCase(),
        CommunityNickname = identifiant,
        TimeZoneSidKey = 'Africa/Casablanca',
        LocaleSidKey = 'fr_FR',
        LanguageLocaleKey = 'fr',
        EmailEncodingKey = 'UTF-8'
    ));
}
insert utilisatrices;
for (User u : utilisatrices) {
    System.debug('Utilisatrice creee : ' + u.Username);
}
