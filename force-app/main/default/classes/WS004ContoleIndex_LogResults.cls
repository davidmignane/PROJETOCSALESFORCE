/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 05-25-2023
 * @last modified by  : David Mignane Diop
**/
public with sharing class WS004ContoleIndex_LogResults {
    public class Requests {
        @InvocableVariable(label='index response 200  ')
        public ExternalService.EXTSRV006SICPATRIMOINE_GETx20Index_OUT_200 indexResponse200;

        @InvocableVariable(label='index response 400  ')
        public String indexResponse400;

        @InvocableVariable(label='index response 500  ')
        public String indexResponse500;

        @InvocableVariable(label='index response default  ')
        public String indexResponseDefault;

        @InvocableVariable(label='index request ')
        public String indexRequest; 

        @InvocableVariable(label='request name')
        public String  requestName;

        @InvocableVariable(label='request code')
        public String  requestCode;

        @InvocableVariable(label='request message')
        public String  errorMsg;
    }
        // Attributes passed back to the Flow
        public class Results {
            @InvocableVariable
            public String outputString;
        }

    @InvocableMethod
    public static List<Results> translateADR(List<Requests> requestList) {
        List<Results> responseWrapper = new List<Results>();
        List<creationLogEvent__e>  recordEvtList =  new List<creationLogEvent__e>();
        ExternalService.EXTSRV006SICPATRIMOINE_GETx20Index_OUT_200 response200= new ExternalService.EXTSRV006SICPATRIMOINE_GETx20Index_OUT_200() ;   
        List<WebServiceLogs__c>  recordList =  new List<WebServiceLogs__c>();
        for (Requests req : requestList) { 
            response200 = req.indexResponse200;
            if(req.requestCode == '200'){
                response200 = req.indexResponse200;
                String stringOutput = JSON.serialize(response200);
                creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,req.indexRequest,req.requestName,stringOutput,'',req.errorMsg);
                recordEvtList.add(logRecord);
            }
            else if(req.requestCode == '400'){
                creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,req.indexRequest,req.requestName,req.indexResponse400,'',req.errorMsg);
                recordEvtList.add(logRecord);
            }
            else if(req.requestCode == '500'){
                creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,req.indexRequest,req.requestName,req.indexResponse500,'',req.errorMsg);
                recordEvtList.add(logRecord);
            } 
            else {
                creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,req.indexRequest,req.requestName,req.indexResponseDefault,'',req.errorMsg);
                recordEvtList.add(logRecord);
            }
        }
         //createLogs(JSON.serialize(recordList));
         SYNC_MDT001_ParametrageSynchro__mdt meta = [SELECT Label,Valeur__c FROM SYNC_MDT001_ParametrageSynchro__mdt where Label = 'WSLogsActivation' limit 1 ];
         if(meta!=null && meta.Valeur__c == '1'){
            EventBus.publish(recordEvtList);
            System.debug('event');
         }
        return responseWrapper;
    }

    public static creationLogEvent__e  webServiceLogEvtCreate(String responseCode,String requestBody,String name,String responseBody,String recordId,String errorMsg){
        creationLogEvent__e log = new creationLogEvent__e();
        log.ResponseCode__c = responseCode;
        log.ResquestBody__c = requestBody;
        log.Name__c = name;
        log.ResponseBody__c = responseBody;
        log.RecordId__c = recordId;
        log.ErrorMsg__c = errorMsg;
        return  log;
    }
    
   /* public static WebServiceLogs__c  WebServiceLogCreate(String responseCode,String requestBody,String name,String responseBody,String recordId,String errorMsg){
        WebServiceLogs__c log = new WebServiceLogs__c();
        log.ResponseCode__c = responseCode;
        log.ResquestBody__c = requestBody;
        log.Name = name;
        log.ResponseBody__c = responseBody;
        log.RecordId__c = recordId;
        log.ErrorMsg__c = errorMsg;
        return  log;
    }
    @future
    public Static void createLogs(String  Logs){
        List<WebServiceLogs__c> logsList =  (List<WebServiceLogs__c>)JSON.deserializeStrict(Logs,List<WebServiceLogs__c>.class);
        insert  logsList;
    }*/
}