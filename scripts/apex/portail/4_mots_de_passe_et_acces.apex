// Portail - etape 4 : mot de passe de demo et permission set RIS_Visites.
// A lancer APRES 3_utilisatrices.apex.
// Remplacer MOT_DE_PASSE par un mot de passe de demo (8 caracteres min.,
// lettres et chiffres). NE PAS committer ce fichier avec le vrai mot de passe.
String MOT_DE_PASSE = 'MOT_DE_PASSE';

User[] utilisatrices = [SELECT Id, Username FROM User
                        WHERE Username LIKE '%.portail@rissala-pfs.org'];

for (User u : utilisatrices) {
    System.setPassword(u.Id, MOT_DE_PASSE);
}

PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = 'RIS_Visites' LIMIT 1];
PermissionSetAssignment[] attributions = new PermissionSetAssignment[]{};
for (User u : utilisatrices) {
    attributions.add(new PermissionSetAssignment(AssigneeId = u.Id, PermissionSetId = ps.Id));
}
// false = on continue meme si une attribution echoue, et on affiche l'erreur
Database.SaveResult[] resultats = Database.insert(attributions, false);
for (Integer i = 0; i < resultats.size(); i++) {
    if (resultats[i].isSuccess()) {
        System.debug('RIS_Visites attribue a ' + utilisatrices[i].Username);
    } else {
        System.debug('ECHEC pour ' + utilisatrices[i].Username + ' : '
                     + resultats[i].getErrors()[0].getMessage());
    }
}
