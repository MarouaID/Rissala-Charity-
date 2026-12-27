HttpRequest req = new HttpRequest();
req.setEndpoint('callout:Gemini_API/v1beta/models?pageSize=100');
req.setMethod('GET');
HttpResponse res = new Http().send(req);
System.debug('STATUT : ' + res.getStatusCode());

if (res.getStatusCode() != 200) {
    System.debug('ERREUR : ' + res.getBody());
} else {
    Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
    for (Object o : (List<Object>) body.get('models')) {
        Map<String, Object> m = (Map<String, Object>) o;
        String nom = (String) m.get('name');
        List<Object> methodes = (List<Object>) m.get('supportedGenerationMethods');
        if (nom.contains('flash') && methodes != null && methodes.contains('generateContent')) {
            System.debug('MODELE : ' + nom);
        }
    }
}