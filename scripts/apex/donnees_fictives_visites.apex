// =====================================================================
// Données fictives de démonstration : visites (partie C)
// ---------------------------------------------------------------------
// À lancer APRÈS les scripts de Mariam (les enfants doivent exister) :
//   sf apex run --file scripts/apex/donnees_fictives_visites.apex --target-org <alias>
//
// Pour chaque enfant (sauf les enfants « Test ») : une visite annuelle
// il y a environ 13 mois et une visite annuelle récente, qui racontent
// une évolution. Plus 2 visites d'urgence.
//
// Précautions pour ne déclencher ni l'IA ni des e-mails pendant l'import :
// - aucune visite n'est créée au statut « Soumise » (le Flow Résumé IA
//   ne se déclenche donc pas) ;
// - les visites annuelles validées ont déjà un « Message au parrain »,
//   donc le Flow Rapport parrain n'envoie rien ;
// - les visites au niveau « Élevé » créent des tâches d'urgence
//   (Flow Alerte urgence) : c'est voulu, pour la démo.
// Les 2 premiers enfants gardent une visite récente en Brouillon,
// à soumettre en direct pendant la démo (l'IA tournera alors).
//
// Rappel Apex : une apostrophe dans un texte s'écrit \' (pas '').
// =====================================================================

// 5 scénarios × 2 visites (ancienne puis récente) × 7 textes par visite,
// dans cet ordre : scolaire, santé, familiale, observations, besoins,
// niveau d'urgence, résumé IA.
Integer NB_CHAMPS = 7;
String[] donnees = new String[]{
    'En CE2. Résultats moyens, difficultés en lecture.',
    'Bonne santé générale.',
    'La mère cherche un emploi. Revenus irréguliers.',
    'Enfant timide mais souriant. La mère souhaite un soutien scolaire.',
    'Fournitures scolaires;Autre',
    'Moyen',
    'Enfant en bonne santé, en difficulté en lecture. La mère, sans emploi stable, demande un soutien scolaire. Besoins prioritaires : fournitures et soutien scolaire.',
    'En CE3. Nets progrès en lecture grâce au soutien scolaire, 5e de sa classe.',
    'Bonne santé générale.',
    'La mère travaille désormais comme couturière à domicile.',
    'Enfant plus confiant. Famille stable.',
    'Fournitures scolaires',
    'Faible',
    'Enfant en bonne santé, en net progrès scolaire. La mère a trouvé un travail de couturière. Besoin prioritaire : fournitures scolaires.',
    'Au collège. Se plaint de ne pas voir le tableau.',
    'Maux de tête fréquents, vue à contrôler.',
    'Vit avec sa mère et deux frères.',
    'Une consultation chez un ophtalmologue est recommandée.',
    'Soins médicaux',
    'Moyen',
    'Enfant scolarisé au collège, gêné par des problèmes de vue. Une consultation ophtalmologique est recommandée. Besoin prioritaire : soins médicaux.',
    'Au collège. Résultats en hausse depuis qu\'il porte des lunettes.',
    'Porte des lunettes depuis 8 mois, plus de maux de tête.',
    'Situation familiale inchangée.',
    'Lunettes en bon état. Enfant motivé.',
    'Vêtements',
    'Faible',
    'Le problème de vue est réglé grâce aux lunettes et les résultats progressent. Situation stable. Besoin prioritaire : vêtements.',
    'Au lycée. Bon élève.',
    'Asthme léger, traitement suivi.',
    'La mère est femme de ménage.',
    'Logement humide, ce qui aggrave l\'asthme.',
    'Soins médicaux;Logement',
    'Moyen',
    'Bon élève au lycée, asthmatique, vivant dans un logement humide. Besoins prioritaires : soins médicaux et amélioration du logement.',
    'Au lycée. Toujours bon élève.',
    'Crises d\'asthme plus fréquentes cet hiver, plus de médicaments depuis un mois.',
    'La mère a perdu son emploi.',
    'Logement toujours humide. La famille ne peut plus acheter le traitement.',
    'Soins médicaux;Logement;Aide alimentaire',
    'Élevé',
    'Aggravation de l\'asthme sans traitement depuis un mois, dans un logement humide ; la mère a perdu son emploi. Besoins prioritaires : soins médicaux, logement, aide alimentaire.',
    'En primaire. Assidu.',
    'Bonne santé.',
    'Vit chez sa mère et sa grand-mère.',
    'Famille unie. Manque de vêtements chauds pour l\'hiver.',
    'Vêtements',
    'Faible',
    'Enfant assidu et en bonne santé, dans une famille unie. Besoin prioritaire : vêtements chauds.',
    'En primaire. Toujours assidu, félicité par son enseignant.',
    'Bonne santé.',
    'Situation inchangée.',
    'Situation stable, aucun besoin urgent.',
    'Fournitures scolaires',
    'Faible',
    'Situation stable : enfant en bonne santé et bon élève. Besoin prioritaire : fournitures scolaires pour la rentrée.',
    'Au collège. Absences répétées.',
    'Bonne santé.',
    'La mère travaille de nuit, l\'enfant est souvent seul.',
    'Risque de décrochage scolaire. Un suivi est nécessaire.',
    'Autre',
    'Moyen',
    'Collégien en bonne santé mais souvent absent, faute d\'encadrement le soir. Risque de décrochage : un suivi est nécessaire.',
    'Au collège. Inscrit à l\'aide aux devoirs de l\'association, plus d\'absences.',
    'Bonne santé.',
    'La mère a obtenu un emploi de jour.',
    'Nette amélioration de l\'assiduité.',
    'Fournitures scolaires',
    'Faible',
    'L\'assiduité s\'est nettement améliorée grâce à l\'aide aux devoirs et au nouvel emploi de jour de la mère. Besoin prioritaire : fournitures scolaires.'
};
Integer nbScenarios = donnees.size() / (2 * NB_CHAMPS);

Orphelin__c[] enfants = [
    SELECT Id, Name FROM Orphelin__c
    WHERE (NOT Name LIKE '%Test%')
    ORDER BY Name
    LIMIT 20
];

Id assistante = UserInfo.getUserId();
String messageDemo = 'Donnée de démonstration : aucun e-mail n\'a été envoyé.';
Visite__c[] visites = new Visite__c[]{};

for (Integer i = 0; i < enfants.size(); i++) {
    // Position des 2 visites du scénario de cet enfant dans le tableau
    Integer a = Math.mod(i, nbScenarios) * 2 * NB_CHAMPS; // ancienne visite
    Integer r = a + NB_CHAMPS;                           // visite récente

    // Visite annuelle il y a environ 13 mois (validée)
    visites.add(new Visite__c(
        Orphelin__c = enfants[i].Id,
        Date_visite__c = Date.today().addMonths(-13).addDays(i),
        Type_visite__c = 'Annuelle',
        Statut__c = 'Validée',
        Assistante__c = assistante,
        Situation_scolaire__c = donnees[a + 0],
        Situation_sante__c = donnees[a + 1],
        Situation_familiale__c = donnees[a + 2],
        Observations__c = donnees[a + 3],
        Besoins_identifies__c = donnees[a + 4],
        Niveau_urgence__c = donnees[a + 5],
        Resume_IA__c = donnees[a + 6],
        Evolution_IA__c = 'Première visite : pas de comparaison possible.',
        Message_parrain__c = messageDemo
    ));

    // Visite annuelle récente : les 2 premiers enfants restent en Brouillon (démo)
    Boolean brouillonDemo = (i < 2);
    visites.add(new Visite__c(
        Orphelin__c = enfants[i].Id,
        Date_visite__c = Date.today().addMonths(-1).addDays(i),
        Type_visite__c = 'Annuelle',
        Statut__c = brouillonDemo ? 'Brouillon' : 'Validée',
        Assistante__c = assistante,
        Situation_scolaire__c = donnees[r + 0],
        Situation_sante__c = donnees[r + 1],
        Situation_familiale__c = donnees[r + 2],
        Observations__c = donnees[r + 3],
        Besoins_identifies__c = donnees[r + 4],
        Niveau_urgence__c = brouillonDemo ? null : donnees[r + 5],
        Resume_IA__c = brouillonDemo ? null : donnees[r + 6],
        Message_parrain__c = brouillonDemo ? null : messageDemo
    ));
}

// Deux visites d'urgence récentes, sur les deux derniers enfants
if (enfants.size() >= 2) {
    visites.add(new Visite__c(
        Orphelin__c = enfants[enfants.size() - 1].Id,
        Date_visite__c = Date.today().addDays(-5),
        Type_visite__c = 'Urgence',
        Statut__c = 'Validée',
        Assistante__c = assistante,
        Situation_sante__c = 'Fracture du bras après une chute, plâtre posé aux urgences.',
        Situation_familiale__c = 'La mère ne peut pas payer les frais de suivi.',
        Observations__c = 'Signalement de l\'école. Rendez-vous de contrôle dans 3 semaines à financer.',
        Besoins_identifies__c = 'Soins médicaux',
        Niveau_urgence__c = 'Moyen',
        Resume_IA__c = 'Fracture du bras prise en charge aux urgences ; le suivi médical reste à financer. Besoin prioritaire : soins médicaux.'
    ));
    visites.add(new Visite__c(
        Orphelin__c = enfants[enfants.size() - 2].Id,
        Date_visite__c = Date.today().addDays(-2),
        Type_visite__c = 'Urgence',
        Statut__c = 'Validée',
        Assistante__c = assistante,
        Situation_familiale__c = 'Expulsion du logement annoncée pour la fin du mois.',
        Observations__c = 'La famille risque de se retrouver sans logement. Hébergement provisoire à trouver.',
        Besoins_identifies__c = 'Logement;Aide alimentaire',
        Niveau_urgence__c = 'Élevé',
        Resume_IA__c = 'La famille est menacée d\'expulsion à la fin du mois. Besoins prioritaires : logement et aide alimentaire.'
    ));
}

insert visites;
System.debug('Visites créées : ' + visites.size() + ' pour ' + enfants.size() + ' enfants.');
