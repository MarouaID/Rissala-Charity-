# Bénéficiaires fictives pour la démonstration

Le fichier `beneficiaires.csv` contient 8 dossiers entièrement fictifs pour l’objet `Beneficiaire__c`.
Les noms commencent par DEMO et les CIN sont des identifiants de démonstration.
Les téléphones sont laissés vides et les adresses e-mail utilisent example.org.

## Colonnes

Les en-têtes correspondent aux noms API des champs Salesforce. Les dates utilisent
le format AAAA-MM-JJ. Les revenus sont des nombres sans symbole monétaire.
Les valeurs de statut et de situation familiale correspondent aux listes du projet.

## Import de démonstration

Coordonner l’import avec l’équipe. Le document d’organisation prévoit un seul
import dans l’org commune, réalisé par A. Vérifier les colonnes et les éventuelles
différences de configuration dans cette org avant l’import.

Après l’import, partager avec B les identifiants Salesforce des bénéficiaires
créées afin de préparer les liens avec les enfants. Aucun import n’est exécuté
par la présence de ce fichier dans Git.
