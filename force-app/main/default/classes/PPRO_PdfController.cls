public with sharing class PPRO_PdfController {
   
    public static Map<String,String> getPdf(String namedCredentialName, Map<String,String> parametres){
        //String responseService;
       Map<String,String> responseService = new Map<String,String>();
        try {
            Http  http = new Http();
            HttpRequest req = new HttpRequest();
            string params = '';
            for(String key : parametres.keySet()){
                 params += key + '=' + EncodingUtil.urlEncode(parametres.get(key), 'UTF-8') + '&';
            }
            if(params.endsWith(('&')) ){
                params = params.substring(0, params.length() - 1);
            }
            String endpoint = 'callout:'+namedCredentialName+'/retrieveDoc?'+params;
            req.setEndpoint(endpoint);
            req.setMethod('GET');
            req.setTimeout(20000);
            HttpResponse response = http.send(req);
            if(response.getStatusCode() == 200){
                Blob pdfBlob = response.getBodyAsBlob();
                String resp= EncodingUtil.base64Encode(pdfBlob);
                responseService.put('file',resp);
            }
        } catch (Exception e) {
            responseService.put('erreur',e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
        return responseService;
    }

    @AuraEnabled
    public static Map<String,String> getFacture(String cliendId, String idFacture){
       PPRO_DownloadDocApiParameter__mdt paramsMetadata= PPRO_DownloadDocApiParameter__mdt.getInstance('RecuperartionPdf');
         Map<String, Object> paramsConfig = (Map<String, Object>)JSON.deserializeUntyped(paramsMetadata.params__c);
         Map<String, String> finalMap = new Map<String, String>();
        if(paramsMetadata != null){
            for (String key : paramsConfig.keySet()) {
                finalMap.put(key, String.valueOf(paramsConfig.get(key)));
            }
            finalMap.put('Client',cliendId);
            finalMap.put('Facture',idFacture);
    }
      return getPdf('PPRO_RetrieveDoc_NC',finalMap);
}
}