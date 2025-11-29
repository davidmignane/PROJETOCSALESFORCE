public with sharing class ScriptProxyController {
    @AuraEnabled(cacheable=true)
    public static String getChunkVendorsJs() {
        Http h = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://smartsolution-onconnectcoach.azureedge.net/smartcoachpro/integration/latest/chunk-vendors.js');
        req.setMethod('GET');
        HttpResponse res = h.send(req);
        if (res.getStatusCode() == 200) return res.getBody();
        throw new AuraHandledException('Erreur de chargement JS: ' + res.getStatus());
    }
}