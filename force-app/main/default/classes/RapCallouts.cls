/**
 * @description       : 
 * @author            : Khalidou Sow BA
 * @group             : 
 * @last modified on  : 10-30-2024
 * @last modified by  : Khalidou I. Sow BA
**/
public with sharing class RapCallouts {

    public static HttpResponse doCallOut(String endpoint,String method,Object body,Map<String,String> headers,String recordId) {
        HttpRequest req = new HttpRequest();
        HttpResponse res = new HttpResponse(); 
        Http http = new Http();
        try {
            req.setEndpoint(endpoint);
            req.setMethod(method);
            req.setHeader('content-type','application/json');
            if (!headers.isEmpty()) {
                for(String key : headers.keySet()){ 
                    req.setHeader(key, headers.get(key));
                }
            }
            if (body != null) {
                for(String key : ((Map<String,String>) body).keySet()){ 
                    req.setHeader(key, ((Map<String,String>) body).get(key));
                }
            }
            res = http.send(req);
            System.debug('doCallOut'+recordId);
            if (res.getStatusCode() != 200) {
                LogHandlerException.logCallouts('', res.getBody(), res.getStatusCode()+'', req.getBody(), req.getEndpoint(), 'RapCallouts '+System.now().format(), recordId);
            }
        } catch (Exception e) {
            LogHandlerException.LogException(e,recordId);
        }
        return res;
    }


}