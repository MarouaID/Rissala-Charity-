// La logique métier de l'analyse des visites par l'IA.
public with sharing class RIS_ResumeIAService {

    private static final Set<String> NIVEAUX = new Set<String>{ 'Faible', 'Moyen', 'Élevé' };
    public static final String PREMIERE_VISITE = 'Première visite : pas de comparaison possible.';

    // Ce que l'IA renvoie : un résumé, un niveau d'urgence et l'évolution
    public class Resultat {
        public String resume;
        public String niveauUrgence;
        public String evolution;
    }

    // Analyse les visites et met à jour Résumé IA, Niveau d'urgence et Évolution IA
    public static void analyserVisites(List<Id> visiteIds) {
        List<Visite__c> visites = RIS_VisiteSelector.parIds(visiteIds);

        Set<Id> orphelinIds = new Set<Id>();
        for (Visite__c v : visites) {
            orphelinIds.add(v.Orphelin__c);
        }
        List<Visite__c> historique = RIS_VisiteSelector.historiqueDesOrphelins(orphelinIds);
        Map<Id, Visite__c> parId = new Map<Id, Visite__c>(historique);

        List<Visite__c> aMettreAJour = new List<Visite__c>();
        for (Visite__c v : visites) {
            Visite__c actuelle = parId.get(v.Id);
            Visite__c precedente = trouverPrecedente(actuelle, historique);

            String texte = RIS_GeminiClient.generer(construireConsigne(actuelle, precedente), true);
            Resultat r = String.isBlank(texte) ? null : lireResultat(texte);
            if (r == null || String.isBlank(r.resume)) {
                continue;
            }
            appliquerReglesFixes(actuelle, r);
            aMettreAJour.add(preparerMiseAJour(v, precedente, r));
        }
        if (!aMettreAJour.isEmpty()) {
            update aMettreAJour;
        }
    }

        // Règle fixe, indépendante de l'IA : une visite d'urgence n'est jamais classée Faible
    public static void appliquerReglesFixes(Visite__c actuelle, Resultat r) {
        if (actuelle.Type_visite__c == 'Urgence' && r.niveauUrgence == 'Faible') {
            r.niveauUrgence = 'Moyen';
        }
    }

    // Décide ce qu'on écrit : l'IA ne remplace pas un niveau choisi par l'assistante
    public static Visite__c preparerMiseAJour(Visite__c v, Visite__c precedente, Resultat r) {
        Visite__c maj = new Visite__c(Id = v.Id, Resume_IA__c = r.resume);
        maj.Evolution_IA__c = (precedente == null) ? PREMIERE_VISITE : r.evolution;
        if (String.isBlank(v.Niveau_urgence__c) && r.niveauUrgence != null) {
            maj.Niveau_urgence__c = r.niveauUrgence;
        }
        return maj;
    }

    // La visite précédente : la plus récente du même enfant, antérieure à la visite actuelle
    public static Visite__c trouverPrecedente(Visite__c actuelle, List<Visite__c> historique) {
        for (Visite__c h : historique) {   // l'historique est trié de la plus récente à la plus ancienne
            if (h.Orphelin__c != actuelle.Orphelin__c || h.Id == actuelle.Id) {
                continue;
            }
            Boolean avant = h.Date_visite__c < actuelle.Date_visite__c
                || (h.Date_visite__c == actuelle.Date_visite__c && h.CreatedDate < actuelle.CreatedDate);
            if (avant) {
                return h;
            }
        }
        return null;
    }

    // Consigne sans visite précédente
    public static String construireConsigne(Visite__c v) {
        return construireConsigne(v, null);
    }

    // Construit le texte envoyé à Gemini (les rubriques vides ne sont pas envoyées)
    public static String construireConsigne(Visite__c v, Visite__c precedente) {
        String consigne = 'Tu es assistant d\'une association marocaine qui aide les orphelins. '
            + 'Analyse le compte rendu de la VISITE ACTUELLE ci-dessous et réponds uniquement en JSON, avec les clés suivantes :\n'
            + '- "resume" : un résumé en français de la visite actuelle, neutre et factuel, de 3 phrases maximum, qui se termine par les besoins prioritaires ;\n'
            + '- "niveau_urgence" : exactement "Faible", "Moyen" ou "Élevé". '
            + 'Élevé = danger pour la santé ou la sécurité de l\'enfant, ou besoin vital immédiat. '
            + 'Moyen = besoin réel à traiter dans le mois. Faible = situation stable. '
            + 'Exemples : fièvre depuis plusieurs jours sans soins = Élevé ; enfant sans logement ou sans nourriture = Élevé ; '
            + 'besoin de fournitures scolaires ou de vêtements = Moyen ; enfant en bonne santé et scolarisé, sans besoin particulier = Faible.\n';
        if (precedente != null) {
            consigne += '- "evolution" : en 2 phrases maximum, les changements significatifs de la situation de l\'enfant '
                + 'et de sa famille depuis la VISITE PRÉCÉDENTE (santé, scolarité, famille, besoins) ; si rien n\'a changé, dis-le.\n';
        }
        consigne += '\nVISITE ACTUELLE\n' + bloc(v);
        if (precedente != null) {
            consigne += '\nVISITE PRÉCÉDENTE\n' + bloc(precedente);
        }
        return consigne;
    }

    // Lit le JSON renvoyé par Gemini ; ignore un niveau qui n'est pas dans la liste
    public static Resultat lireResultat(String texte) {
        try {
            Map<String, Object> m = (Map<String, Object>) JSON.deserializeUntyped(texte);
            Resultat r = new Resultat();
            String resume = (String) m.get('resume');
            r.resume = resume == null ? null : resume.trim();
            String niveau = (String) m.get('niveau_urgence');
            r.niveauUrgence = NIVEAUX.contains(niveau) ? niveau : null;
            String evolution = (String) m.get('evolution');
            r.evolution = evolution == null ? null : evolution.trim();
            return r;
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Réponse de Gemini illisible : ' + texte);
            return null;
        }
    }

    // Les rubriques d'une visite, une par ligne
    private static String bloc(Visite__c v) {
        String b = '';
        if (v.Date_visite__c != null) {
            b += ligne('Date', v.Date_visite__c.format());
        }
        b += ligne('Type de visite', v.Type_visite__c);
        b += ligne('Situation scolaire', v.Situation_scolaire__c);
        b += ligne('Situation de santé', v.Situation_sante__c);
        b += ligne('Situation familiale', v.Situation_familiale__c);
        b += ligne('Observations', v.Observations__c);
        if (String.isNotBlank(v.Besoins_identifies__c)) {
            b += ligne('Besoins identifiés', v.Besoins_identifies__c.replace(';', ', '));
        }
        return b;
    }

    // Ajoute une ligne « Libellé : valeur » seulement si la valeur est renseignée
    private static String ligne(String libelle, String valeur) {
        return String.isBlank(valeur) ? '' : libelle + ' : ' + valeur + '\n';
    }
}