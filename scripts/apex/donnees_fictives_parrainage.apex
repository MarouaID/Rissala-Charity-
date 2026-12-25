// Données fictives - parrainage (membre B)
// Exécution : sf apex run --file scripts/apex/donnees_fictives_parrainage.apex --target-org <alias>
// Crée 4 mamans, 10 enfants, 5 parrains et 5 dons récurrents mensuels.
// Étape 2 (une minute après) : sf apex run --file scripts/apex/donnees_fictives_versements.apex --target-org <alias>
// Yassine reste "Non parrainé" : il sert à la démo (création du don de Karim en direct).
// Pour la démo de l'email de remerciement, mettez votre propre adresse email sur le contact Karim Alaoui.

npe03__Recurring_Donation__c parrainage(Contact p, Orphelin__c e, Decimal montant) {
    return new npe03__Recurring_Donation__c(
        Name = 'Parrainage ' + e.Name + ' - ' + p.FirstName + ' ' + p.LastName,
        npe03__Contact__c = p.Id,
        npe03__Amount__c = montant,
        npe03__Installment_Period__c = 'Monthly',
        npe03__Open_Ended_Status__c = 'Open',
        npe03__Date_Established__c = Date.today().toStartOfMonth(),
        Orphelin_parraine__c = e.Id);
}

// Mamans
Beneficiaire__c fatima = new Beneficiaire__c(Name = 'Fatima Zahra El Idrissi', Statut__c = 'Active', Ville__c = 'Casablanca', Situation_familiale__c = 'Veuve', Profession__c = 'Couturière', Revenu_mensuel__c = 1800);
Beneficiaire__c khadija = new Beneficiaire__c(Name = 'Khadija Benali', Statut__c = 'Active', Ville__c = 'Rabat', Situation_familiale__c = 'Veuve', Profession__c = 'Femme de ménage', Revenu_mensuel__c = 1500);
Beneficiaire__c naima = new Beneficiaire__c(Name = 'Naima Ouazzani', Statut__c = 'Active', Ville__c = 'Fès', Situation_familiale__c = 'Veuve', Profession__c = 'Sans emploi', Revenu_mensuel__c = 0);
Beneficiaire__c samira = new Beneficiaire__c(Name = 'Samira Tahiri', Statut__c = 'Active', Ville__c = 'Marrakech', Situation_familiale__c = 'Veuve', Profession__c = 'Vendeuse', Revenu_mensuel__c = 1200);
insert new List<Beneficiaire__c>{ fatima, khadija, naima, samira };

// Enfants
Orphelin__c yassine = new Orphelin__c(Name = 'Yassine El Idrissi', Beneficiaire__c = fatima.Id, Date_de_naissance__c = Date.newInstance(2016, 3, 12), Sexe__c = 'Garcon', Niveau_scolaire__c = 'Primaire', Etablissement_scolaire__c = 'École Al Massira, Casablanca');
Orphelin__c salma = new Orphelin__c(Name = 'Salma El Idrissi', Beneficiaire__c = fatima.Id, Date_de_naissance__c = Date.newInstance(2012, 7, 4), Sexe__c = 'Fille', Niveau_scolaire__c = 'College', Etablissement_scolaire__c = 'Collège Ibn Toufail, Casablanca');
Orphelin__c adam = new Orphelin__c(Name = 'Adam Benali', Beneficiaire__c = khadija.Id, Date_de_naissance__c = Date.newInstance(2014, 1, 20), Sexe__c = 'Garcon', Niveau_scolaire__c = 'Primaire');
Orphelin__c imane = new Orphelin__c(Name = 'Imane Benali', Beneficiaire__c = khadija.Id, Date_de_naissance__c = Date.newInstance(2009, 11, 2), Sexe__c = 'Fille', Niveau_scolaire__c = 'Lycee');
Orphelin__c hamza = new Orphelin__c(Name = 'Hamza Benali', Beneficiaire__c = khadija.Id, Date_de_naissance__c = Date.newInstance(2018, 5, 15), Sexe__c = 'Garcon', Niveau_scolaire__c = 'Prescolaire', Etat_de_sante__c = 'Asthme léger, suivi au centre de santé du quartier');
Orphelin__c aya = new Orphelin__c(Name = 'Aya Ouazzani', Beneficiaire__c = naima.Id, Date_de_naissance__c = Date.newInstance(2013, 9, 30), Sexe__c = 'Fille', Niveau_scolaire__c = 'College');
Orphelin__c omar = new Orphelin__c(Name = 'Omar Ouazzani', Beneficiaire__c = naima.Id, Date_de_naissance__c = Date.newInstance(2011, 2, 14), Sexe__c = 'Garcon', Niveau_scolaire__c = 'Non_scolarise', Etat_de_sante__c = 'A quitté l\'école en 2025 pour aider sa mère');
Orphelin__c nour = new Orphelin__c(Name = 'Nour Tahiri', Beneficiaire__c = samira.Id, Date_de_naissance__c = Date.newInstance(2015, 6, 8), Sexe__c = 'Fille', Niveau_scolaire__c = 'Primaire');
Orphelin__c ilyas = new Orphelin__c(Name = 'Ilyas Tahiri', Beneficiaire__c = samira.Id, Date_de_naissance__c = Date.newInstance(2010, 12, 21), Sexe__c = 'Garcon', Niveau_scolaire__c = 'Lycee');
Orphelin__c rim = new Orphelin__c(Name = 'Rim Tahiri', Beneficiaire__c = samira.Id, Date_de_naissance__c = Date.newInstance(2017, 4, 3), Sexe__c = 'Fille', Niveau_scolaire__c = 'Primaire');
insert new List<Orphelin__c>{ yassine, salma, adam, imane, hamza, aya, omar, nour, ilyas, rim };

// Parrains
Contact karim = new Contact(FirstName = 'Karim', LastName = 'Alaoui', MailingCity = 'Casablanca');
Contact youssef = new Contact(FirstName = 'Youssef', LastName = 'Bennani', MailingCity = 'Rabat');
Contact leila = new Contact(FirstName = 'Leila', LastName = 'Chraibi', MailingCity = 'Paris');
Contact mehdi = new Contact(FirstName = 'Mehdi', LastName = 'Fassi', MailingCity = 'Fès');
Contact sara = new Contact(FirstName = 'Sara', LastName = 'Lahlou', MailingCity = 'Montréal');
insert new List<Contact>{ karim, youssef, leila, mehdi, sara };

// Dons récurrents : Salma, Imane, Aya, Nour et Ilyas sont parrainés ; Yassine, Adam, Hamza, Omar et Rim restent en attente
List<npe03__Recurring_Donation__c> dons = new List<npe03__Recurring_Donation__c>{
    parrainage(youssef, salma, 300),
    parrainage(leila, imane, 400),
    parrainage(mehdi, aya, 300),
    parrainage(sara, nour, 250),
    parrainage(youssef, ilyas, 300)
};
insert dons;

// NPSP crée les versements en différé : lancer ensuite donnees_fictives_versements.apex
