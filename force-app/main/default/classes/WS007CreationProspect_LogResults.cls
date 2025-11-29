/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 05-26-2023
 * @last modified by  : David Mignane Diop
**/
public with sharing class WS007CreationProspect_LogResults {
    public class Requests {
        @InvocableVariable(label='response 200  ')
        public ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_OUT_200 response200;

        @InvocableVariable(label='response 400  ')
        public ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_EXC_400_problemDetailDocument indexResponse400;

        @InvocableVariable(label='response 500 ')
        public ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_EXC_500_problemDetailDocument indexResponse500;

        @InvocableVariable(label='response default  ')
        public String responseDefault;

        @InvocableVariable(label='request body ')
        public ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_IN_body request; 

        @InvocableVariable(label='request name')
        public String  requestName;

        @InvocableVariable(label='request code')
        public String  requestCode;

        @InvocableVariable(label='request message')
        public String  errorMsg;
    }

    public class Results {
        @InvocableVariable
        public String outputString;
    }

    @InvocableMethod
    public static List<Results> translateADR(List<Requests> requestList) {
        List<Results> responseWrapper = new List<Results>();  
        List<WebServiceLogs__c>  recordList =  new List<WebServiceLogs__c>();
        List<creationLogEvent__e>  recordEvtList =  new List<creationLogEvent__e>();
        for (Requests req : requestList) { 
            if(req.requestCode == '200'){
                String stringOutput = JSON.serialize(req.response200);
                System.debug('stringOutput'+req.response200);
                String stringRequest = JSON.serialize(req.request);
                creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,stringRequest,req.requestName,stringOutput,'',req.errorMsg);
                recordEvtList.add(logRecord);
            }
           else if(req.requestCode == '400'){
                String stringOutput = JSON.serialize(req.indexResponse400);
                String stringRequest = JSON.serialize(req.request);
                creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,stringRequest,req.requestName,stringOutput,'',req.errorMsg);
                recordEvtList.add(logRecord);
            }
            else if(req.requestCode == '500'){
                String stringOutput = JSON.serialize(req.indexResponse500);
                String stringRequest = JSON.serialize(req.request);
                creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,stringRequest,req.requestName,stringOutput,'',req.errorMsg);
                recordEvtList.add(logRecord);
            } 
            else {
                String stringRequest = JSON.serialize(req.request);
                creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,stringRequest,req.requestName,req.responseDefault,'',req.errorMsg);
                recordEvtList.add(logRecord);
            }
        }
         //createLogs(JSON.serialize(recordList));
        //createEvtLog(JSON.serialize(recordEvtList));
        
        SYNC_MDT001_ParametrageSynchro__mdt meta = [SELECT Label,Valeur__c FROM SYNC_MDT001_ParametrageSynchro__mdt where Label = 'WSLogsActivation' limit 1 ];
        if(meta!=null && meta.Valeur__c == '1'){
           EventBus.publish(recordEvtList);
           System.debug('event');
        }
        return responseWrapper;
    }
    @future (callout=true)
    public Static void createEvtLog(string logListRecord){
        List<creationLogEvent__e> logsList =  (List<creationLogEvent__e>)JSON.deserializeStrict(logListRecord,List<creationLogEvent__e>.class);
        EventBus.publish(logsList);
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
    
        /*public static WebServiceLogs__c  webServiceLogCreate(String responseCode,String requestBody,String name,String responseBody,String recordId,String errorMsg){
        WebServiceLogs__c log = new WebServiceLogs__c();
        log.ResponseCode__c = responseCode;
        log.ResquestBody__c = requestBody;
        log.Name = name;
        log.ResponseBody__c = responseBody;
        log.RecordId__c = recordId;
        log.ErrorMsg__c = errorMsg;
        return  log;
    }*/
    
    /*@future
    public Static void createLogs(String  logs){
        
        List<Requests>  requestList =  (List<Requests>)JSON.deserializeStrict(logs, List<Requests>.class);
        List<WebServiceLogs__c>  recordList =  new List<WebServiceLogs__c>();
        for (Requests req : requestList) { 
            if(req.requestCode == '200'){
                String stringOutput = JSON.serialize(req.response200);
                System.debug('stringOutput'+req.response200);
                String stringRequest = JSON.serialize(req.request);
                WebServiceLogs__c logRecord = webServiceLogCreate(req.requestCode,stringRequest,req.requestName,stringOutput,'',req.errorMsg);
                recordList.add(logRecord);
            }
           else if(req.requestCode == '400'){
                String stringOutput = JSON.serialize(req.indexResponse400);
                String stringRequest = JSON.serialize(req.request);
                WebServiceLogs__c logRecord = webServiceLogCreate(req.requestCode,stringRequest,req.requestName,stringOutput,'',req.errorMsg);
                recordList.add(logRecord);
            }
            else if(req.requestCode == '500'){
                String stringOutput = JSON.serialize(req.indexResponse500);
                String stringRequest = JSON.serialize(req.request);
                WebServiceLogs__c logRecord = webServiceLogCreate(req.requestCode,stringRequest,req.requestName,stringOutput,'',req.errorMsg);
                recordList.add(logRecord);
            } 
            else {
                String stringRequest = JSON.serialize(req.request);
                WebServiceLogs__c logRecord = webServiceLogCreate(req.requestCode,stringRequest,req.requestName,req.responseDefault,'',req.errorMsg);
                recordList.add(logRecord);
            }
        }
        Database.insert(recordList, false);
        //insert recordList;
         //createLogs(JSON.serialize(recordList));*/   
        //List<WebServiceLogs__c> logsList =  (List<WebServiceLogs__c>)JSON.deserializeStrict(logs,List<WebServiceLogs__c>.class);
        //insert  logsList;
    //}
}