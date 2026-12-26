public with sharing class RIS_ResumeIA {

    private static final String MODELE = 'gemini-flash-lite-latest';
    private static final Set<String> NIVEAUX = new Set<String>{ 'Faible', 'Moyen', 'Élevé' };

    // Ce que l'IA renvoie : un résumé et un niveau d'urgence
    public class Resultat {
        public String resume;
        public String niveauUrgence;
    }

    // Appelée par le Flow : reçoit les Id des visites à analyser
    @InvocableMethod(label='Générer le résumé IA' description='Envoie la visite à Gemini, remplit Résumé IA et propose un niveau d\'urgence')
    public static void genererResumes(List<Id> visiteIds) {
        if (visiteIds == null || visiteIds.isEmpty()) {
            return;
        }
        // L'appel à Gemini se fait en arrière-plan
        System.enqueueJob(new GenerationJob(visiteIds));
    }

    // Le travail en arrière-plan, autorisé à appeler l'extérieur
    public class GenerationJob implements Queueable, Database.AllowsCallouts {
        private List<Id> ids;

        public GenerationJob(List<Id> ids) {
            this.ids = ids;
        }

        public void execute(QueueableContext ctx) {
            List<Visite__c> visites = [
                SELECT Id, Type_visite__c, Situation_scolaire__c, Situation_sante__c,
                       Situation_familiale__c, Observations__c, Besoins_identifies__c,
                       Niveau_urgence__c
                FROM Visite__c
                WHERE Id IN :ids
            ];
            List<Visite__c> aMettreAJour = new List<Visite__c>();
            for (Visite__c v : visites) {
                Resultat r = analyser(construireConsigne(v));
                if (r == null || String.isBlank(r.resume)) {
                    continue;
                }
                Visite__c maj = new Visite__c(Id = v.Id, Resume_IA__c = r.resume);
                // L'IA propose un niveau seulement si l'assistante n'en a pas choisi
                if (String.isBlank(v.Niveau_urgence__c) && r.niveauUrgence != null) {
                    maj.Niveau_urgence__c = r.niveauUrgence;
                }
                aMettreAJour.add(maj);
            }
            if (!aMettreAJour.isEmpty()) {
                update aMettreAJour;
            }
        }
    }

    // Construit le texte envoyé à Gemini (les rubriques vides ne sont pas envoyées)
    public static String construireConsigne(Visite__c v) {
        String consigne = 'Tu es assistant d\'une association marocaine qui aide les orphelins. '
            + 'Analyse le compte rendu de visite ci-dessous et réponds uniquement en JSON, avec deux clés :\n'
            + '- "resume" : un résumé en français, neutre et factuel, de 3 phrases maximum, qui se termine par les besoins prioritaires ;\n'
            + '- "niveau_urgence" : exactement "Faible", "Moyen" ou "Élevé". '
            + 'Élevé = danger pour la santé ou la sécurité de l\'enfant, ou besoin vital immédiat. '
            + 'Moyen = besoin réel à traiter dans le mois. Faible = situation stable.\n\n';
        consigne += ligne('Type de visite', v.Type_visite__c);
        consigne += ligne('Situation scolaire', v.Situation_scolaire__c);
        consigne += ligne('Situation de santé', v.Situation_sante__c);
        consigne += ligne('Situation familiale', v.Situation_familiale__c);
        consigne += ligne('Observations', v.Observations__c);
        if (String.isNotBlank(v.Besoins_identifies__c)) {
            consigne += ligne('Besoins identifiés', v.Besoins_identifies__c.replace(';', ', '));
        }
        return consigne;
    }

    // Appelle Gemini puis lit sa réponse
    public static Resultat analyser(String consigne) {
        String texte = appelerGemini(consigne);
        if (String.isBlank(texte)) {
            return null;
        }
        return lireResultat(texte);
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
            return r;
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Réponse de Gemini illisible : ' + texte);
            return null;
        }
    }

    // Envoie la consigne à Gemini et renvoie le texte de sa réponse (ou null en cas d'erreur)
    public static String appelerGemini(String consigne) {
        Map<String, Object> partie = new Map<String, Object>{ 'text' => consigne };
        Map<String, Object> contenu = new Map<String, Object>{ 'parts' => new List<Object>{ partie } };
        Map<String, Object> config = new Map<String, Object>{ 'responseMimeType' => 'application/json' };
        Map<String, Object> corps = new Map<String, Object>{
            'contents' => new List<Object>{ contenu },
            'generationConfig' => config
        };

        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:Gemini_API/v1beta/models/' + MODELE + ':generateContent');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(120000);
        req.setBody(JSON.serialize(corps));

        try {
            HttpResponse res = new Http().send(req);
            if (res.getStatusCode() != 200) {
                System.debug(LoggingLevel.ERROR, 'Gemini a répondu ' + res.getStatusCode() + ' : ' + res.getBody());
                return null;
            }
            Map<String, Object> r = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            Map<String, Object> candidat = (Map<String, Object>) ((List<Object>) r.get('candidates'))[0];
            Map<String, Object> c = (Map<String, Object>) candidat.get('content');

            // La réponse peut arriver en plusieurs morceaux : on les recolle
            String texte = '';
            for (Object morceau : (List<Object>) c.get('parts')) {
                Object t = ((Map<String, Object>) morceau).get('text');
                if (t != null) {
                    texte += (String) t;
                }
            }
            return texte.trim();
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Erreur lors de l\'appel à Gemini : ' + e.getMessage());
            return null;
        }
    }

    // Ajoute une ligne « Libellé : valeur » seulement si la valeur est renseignée
    private static String ligne(String libelle, String valeur) {
        return String.isBlank(valeur) ? '' : libelle + ' : ' + valeur + '\n';
    }
}