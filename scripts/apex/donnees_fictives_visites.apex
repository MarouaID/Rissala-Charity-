// =====================================================================
// Données fictives de démonstration : visites (partie C)
// ---------------------------------------------------------------------
// À lancer APRÈS les scripts de Mariam (les enfants doivent exister) :
//   sf apex run --file scripts/apex/donnees_fictives_visites.apex --target-org <alias>
//
// Pour chaque enfant (sauf les enfants « Test ») : une visite annuelle
// il y a environ 13 mois, et une visite annuelle récente, qui racontent
// une évolution. Plus 2 visites d'urgence.
//
// Précautions pour ne déclencher ni l'IA ni des e-mails pendant l'import :
// - aucune visite n'est créée au statut « Soumise » (le Flow Résumé IA
//   ne se déclenche donc pas) ;
// - les visites annuelles validées ont déjà un « Message au parrain »,
//   donc le Flow Rapport parrain ne renvoie rien ;
// - les visites au niveau « Élevé » créent des tâches d'urgence
//   (Flow Alerte urgence) : c'est voulu, pour la démo.
// Les résumés IA sont pré-remplis à la main pour l'historique ;
// pour la démo en direct, créer une nouvelle visite et la soumettre.
// =====================================================================

// Chaque scénario : [ancienne visite, visite récente]
// Champs : scolaire, sante, familiale, observations, besoins, urgence, resume
List<List<Map<String, String>>> scenarios = new List<List<Map<String, String>>>{
    new List<Map<String, String>>{
        new Map<String, String>{
            'scolaire' => 'En CE2. Résultats moyens, difficultés en lecture.',
            'sante' => 'Bonne santé générale.',
            'familiale' => 'La mère cherche un emploi. Revenus irréguliers.',
            'observations' => 'Enfant timide mais souriant. La mère souhaite un soutien scolaire.',
            'besoins' => 'Fournitures scolaires;Autre',
            'urgence' => 'Moyen',
            'resume' => 'Enfant en bonne santé, en difficulté en lecture. La mère, sans emploi stable, demande un soutien scolaire. Besoins prioritaires : fournitures et soutien scolaire.'
        },
        new Map<String, String>{
            'scolaire' => 'En CE3. Nets progrès en lecture grâce au soutien scolaire, 5e de sa classe.',
            'sante' => 'Bonne santé générale.',
            'familiale' => 'La mère travaille désormais comme couturière à domicile.',
            'observations' => 'Enfant plus confiant. Famille stable.',
            'besoins' => 'Fournitures scolaires',
            'urgence' => 'Faible',
            'resume' => 'Enfant en bonne santé, en net progrès scolaire. La mère a trouvé un travail de couturière. Besoin prioritaire : fournitures scolaires.'
        }
    },
    new List<Map<String, String>>{
        new Map<String, String>{
            'scolaire' => 'Au collège. Se plaint de ne pas voir le tableau.',
            'sante' => 'Maux de tête fréquents, vue à contrôler.',
            'familiale' => 'Vit avec sa mère et deux frères.',
            'observations' => 'Une consultation chez un ophtalmologue est recommandée.',
            'besoins' => 'Soins médicaux',
            'urgence' => 'Moyen',
            'resume' => 'Enfant scolarisé au collège, gêné par des problèmes de vue. Une consultation ophtalmologique est recommandée. Besoin prioritaire : soins médicaux.'
        },
        new Map<String, String>{
            'scolaire' => 'Au collège. Résultats en hausse depuis qu''il porte des lunettes.',
            'sante' => 'Porte des lunettes depuis 8 mois, plus de maux de tête.',
            'familiale' => 'Situation familiale inchangée.',
            'observations' => 'Lunettes en bon état. Enfant motivé.',
            'besoins' => 'Vêtements',
            'urgence' => 'Faible',
            'resume' => 'Le problème de vue est réglé grâce aux lunettes et les résultats progressent. Situation stable. Besoin prioritaire : vêtements.'
        }
    },
    new List<Map<String, String>>{
        new Map<String, String>{
            'scolaire' => 'Au lycée. Bon élève.',
            'sante' => 'Asthme léger, traitement suivi.',
            'familiale' => 'La mère est femme de ménage.',
            'observations' => 'Logement humide, ce qui aggrave l''asthme.',
            'besoins' => 'Soins médicaux;Logement',
            'urgence' => 'Moyen',
            'resume' => 'Bon élève au lycée, asthmatique, vivant dans un logement humide. Besoins prioritaires : soins médicaux et amélioration du logement.'
        },
        new Map<String, String>{
            'scolaire' => 'Au lycée. Toujours bon élève.',
            'sante' => 'Crises d''asthme plus fréquentes cet hiver, plus de médicaments depuis un mois.',
            'familiale' => 'La mère a perdu son emploi.',
            'observations' => 'Logement toujours humide. La famille ne peut plus acheter le traitement.',
            'besoins' => 'Soins médicaux;Logement;Aide alimentaire',
            'urgence' => 'Élevé',
            'resume' => 'Aggravation de l''asthme sans traitement depuis un mois, dans un logement humide ; la mère a perdu son emploi. Besoins prioritaires : soins médicaux, logement, aide alimentaire.'
        }
    },
    new List<Map<String, String>>{
        new Map<String, String>{
            'scolaire' => 'En primaire. Assidu.',
            'sante' => 'Bonne santé.',
            'familiale' => 'Vit chez sa mère et sa grand-mère.',
            'observations' => 'Famille unie. Manque de vêtements chauds pour l''hiver.',
            'besoins' => 'Vêtements',
            'urgence' => 'Faible',
            'resume' => 'Enfant assidu et en bonne santé, dans une famille unie. Besoin prioritaire : vêtements chauds.'
        },
        new Map<String, String>{
            'scolaire' => 'En primaire. Toujours assidu, félicité par son enseignant.',
            'sante' => 'Bonne santé.',
            'familiale' => 'Situation inchangée.',
            'observations' => 'Situation stable, aucun besoin urgent.',
            'besoins' => 'Fournitures scolaires',
            'urgence' => 'Faible',
            'resume' => 'Situation stable : enfant en bonne santé et bon élève. Besoin prioritaire : fournitures scolaires pour la rentrée.'
        }
    },
    new List<Map<String, String>>{
        new Map<String, String>{
            'scolaire' => 'Au collège. Absences répétées.',
            'sante' => 'Bonne santé.',
            'familiale' => 'La mère travaille de nuit, l''enfant est souvent seul.',
            'observations' => 'Risque de décrochage scolaire. Un suivi est nécessaire.',
            'besoins' => 'Autre',
            'urgence' => 'Moyen',
            'resume' => 'Collégien en bonne santé mais souvent absent, faute d''encadrement le soir. Risque de décrochage : un suivi est nécessaire.'
        },
        new Map<String, String>{
            'scolaire' => 'Au collège. Inscrit à l''aide aux devoirs de l''association, plus d''absences.',
            'sante' => 'Bonne santé.',
            'familiale' => 'La mère a obtenu un emploi de jour.',
            'observations' => 'Nette amélioration de l''assiduité.',
            'besoins' => 'Fournitures scolaires',
            'urgence' => 'Faible',
            'resume' => 'L''assiduité s''est nettement améliorée grâce à l''aide aux devoirs et au nouvel emploi de jour de la mère. Besoin prioritaire : fournitures scolaires.'
        }
    }
};

List<Orphelin__c> enfants = [
    SELECT Id, Name FROM Orphelin__c
    WHERE (NOT Name LIKE '%Test%')
    ORDER BY Name
    LIMIT 20
];

Id assistante = UserInfo.getUserId();
String messageDemo = 'Donnée de démonstration : aucun e-mail n''a été envoyé.';
List<Visite__c> visites = new List<Visite__c>();

for (Integer i = 0; i < enfants.size(); i++) {
    List<Map<String, String>> scenario = scenarios[Math.mod(i, scenarios.size())];
    Map<String, String> ancienne = scenario[0];
    Map<String, String> recente = scenario[1];

    // Visite annuelle il y a environ 13 mois (validée)
    visites.add(new Visite__c(
        Orphelin__c = enfants[i].Id,
        Date_visite__c = Date.today().addMonths(-13).addDays(i),
        Type_visite__c = 'Annuelle',
        Statut__c = 'Validée',
        Assistante__c = assistante,
        Situation_scolaire__c = ancienne.get('scolaire'),
        Situation_sante__c = ancienne.get('sante'),
        Situation_familiale__c = ancienne.get('familiale'),
        Observations__c = ancienne.get('observations'),
        Besoins_identifies__c = ancienne.get('besoins'),
        Niveau_urgence__c = ancienne.get('urgence'),
        Resume_IA__c = ancienne.get('resume'),
        Evolution_IA__c = 'Première visite : pas de comparaison possible.',
        Message_parrain__c = messageDemo
    ));

    // Visite annuelle récente : les 2 premiers enfants restent en Brouillon,
    // pour pouvoir les soumettre en direct pendant la démo (l'IA tournera alors)
    Boolean brouillonDemo = (i < 2);
    visites.add(new Visite__c(
        Orphelin__c = enfants[i].Id,
        Date_visite__c = Date.today().addMonths(-1).addDays(i),
        Type_visite__c = 'Annuelle',
        Statut__c = brouillonDemo ? 'Brouillon' : 'Validée',
        Assistante__c = assistante,
        Situation_scolaire__c = recente.get('scolaire'),
        Situation_sante__c = recente.get('sante'),
        Situation_familiale__c = recente.get('familiale'),
        Observations__c = recente.get('observations'),
        Besoins_identifies__c = recente.get('besoins'),
        Niveau_urgence__c = brouillonDemo ? null : recente.get('urgence'),
        Resume_IA__c = brouillonDemo ? null : recente.get('resume'),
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
        Observations__c = 'Signalement de l''école. Rendez-vous de contrôle dans 3 semaines à financer.',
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
        Resume_IA__c = 'La famille est menacée d''expulsion à la fin du mois. Besoins prioritaires : logement et aide alimentaire.'
    ));
}

insert visites;
System.debug('Visites créées : ' + visites.size() + ' pour ' + enfants.size() + ' enfants.');
