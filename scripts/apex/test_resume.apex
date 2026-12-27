String modele = 'gemini-flash-lite-latest';
String consigne = 'Résume en 2 phrases, en français, ces observations d\'une assistante sociale : '
    + 'L\'enfant va bien à l\'école mais a besoin de lunettes. La mère a perdu son travail le mois dernier.';

Map<String, Object> partie = new Map<String, Object>{ 'text' => consigne };
Map<String, Object> contenu = new Map<String, Object>{ 'parts' => new List<Object>{ partie } };
Map<String, Object> corps = new Map<String, Object>{ 'contents' => new List<Object>{ contenu } };

HttpRequest req = new HttpRequest();
req.setEndpoint('callout:Gemini_API/v1beta/models/' + modele + ':generateContent');
req.setMethod('POST');
req.setHeader('Content-Type', 'application/json');
req.setTimeout(120000);
req.setBody(JSON.serialize(corps));

HttpResponse res = new Http().send(req);
System.debug('STATUT : ' + res.getStatusCode());

if (res.getStatusCode() != 200) {
    System.debug('ERREUR : ' + res.getBody());
} else {
    Map<String, Object> r = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
    Map<String, Object> candidat = (Map<String, Object>) ((List<Object>) r.get('candidates'))[0];
    Map<String, Object> c = (Map<String, Object>) candidat.get('content');
    Map<String, Object> p = (Map<String, Object>) ((List<Object>) c.get('parts'))[0];
    System.debug('RESUME : ' + p.get('text'));
}