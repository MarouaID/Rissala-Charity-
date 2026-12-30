// Portail - etape 1 : role "Direction" pour l'administratrice.
// Un utilisateur de portail ne peut etre cree que si le proprietaire
// de son compte partenaire a un role.
UserRole[] roles = [SELECT Id FROM UserRole WHERE DeveloperName = 'Direction' LIMIT 1];
UserRole direction;
if (roles.isEmpty()) {
    direction = new UserRole(Name = 'Direction', DeveloperName = 'Direction');
    insert direction;
} else {
    direction = roles[0];
}
update new User(Id = UserInfo.getUserId(), UserRoleId = direction.Id);
System.debug('Role Direction attribue a ' + UserInfo.getUserName());
