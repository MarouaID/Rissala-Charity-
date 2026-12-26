// Seul endroit qui sait comment parler à Gemini : modèle, adresse, format de la réponse.
// Réutilisable par toute fonctionnalité IA du projet (résumé de visite, rapport annuel…).
public with sharing class RIS_GeminiClient {

    private static final String MODELE = 'gemini-flash-lite-latest';

    // Envoie une consigne à Gemini et renvoie le texte de sa réponse (ou null en cas d'erreur).
    // enJson = true oblige Gemini à répondre en JSON pur.
    public static String generer(String consigne, Boolean enJson) {
        Map<String, Object> partie = new Map<String, Object>{ 'text' => consigne };
        Map<String, Object> contenu = new Map<String, Object>{ 'parts' => new List<Object>{ partie } };
        Map<String, Object> corps = new Map<String, Object>{ 'contents' => new List<Object>{ contenu } };
        if (enJson) {
            corps.put('generationConfig', new Map<String, Object>{ 'responseMimeType' => 'application/json' });
        }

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
}