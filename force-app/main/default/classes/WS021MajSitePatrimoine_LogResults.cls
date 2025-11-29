/**
 * @description       :
 * @author            : David DIOP
 * @group             :
 * @last modified on  : 07-12-2024
 * @last modified by  : David DIOP
 **/
public with sharing class WS021MajSitePatrimoine_LogResults {
    public class Requests {
        @InvocableVariable(label='response 200  ')
        public String  response200;
        
        @InvocableVariable(label='response 400  ')
        public ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument majResponse400;
        
        @InvocableVariable(label='response 500 ')
        public ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument majResponse500;
        
        @InvocableVariable(label='response default  ')
        public String responseDefault;
        
        @InvocableVariable(label='request body ')
        public ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5frequest request;
        
        @InvocableVariable(label='request name')
        public String  requestName;
        
        @InvocableVariable(label='request code')
        public String  requestCode;
        
        @InvocableVariable(label='request message')
        public String  errorMsg;
        
        @InvocableVariable(label='record id')
        public String  recordId;
    }
    
    public class Results {
        @InvocableVariable
        public String outputString;
    }
    
    @InvocableMethod(label='MajSitePatrimoine' iconName='slds:standard:invocable_action')
    public static List<Results> translateADR(List<Requests> requestList) {
        List<Results> responseWrapper = new List<Results>();
        List<WebServiceLogs__c>  recordList =  new List<WebServiceLogs__c>();
        List<creationLogEvent__e>  recordEvtList =  new List<creationLogEvent__e>();
        for (Requests req : requestList) {
            if(req.requestCode == '200'){
                
                Map<String,String> responseBody = new Map<String,String> ();
                if(req.response200 == '1'){
                    responseBody.put('messageRetour','Mise à jour effectué avec success');
                    responseBody.put('codeRetour',req.response200);
                } else {
                    responseBody.put('messageRetour','La mise à jour a échoué');
                    responseBody.put('codeRetour',req.response200);
                }
                String stringOutput = JSON.serialize(responseBody);
                
                String stringRequest = JSON.serialize(req.request);
                creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,stringRequest,req.requestName,
                                                                        stringOutput,req.recordId,req.errorMsg);
                recordEvtList.add(logRecord);
            }
            else if(req.requestCode == '400'){
                String stringOutput = JSON.serialize(req.majResponse400);
                String stringRequest = JSON.serialize(req.request);
                creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,stringRequest,req.requestName,
                                                                        stringOutput,req.recordId,req.errorMsg);
                recordEvtList.add(logRecord);
            }
            else if(req.requestCode == '500'){
                String stringOutput = JSON.serialize(req.majResponse500);
                String stringRequest = JSON.serialize(req.request);
                creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,stringRequest,req.requestName,stringOutput,
                                                                        req.recordId,req.errorMsg);
                recordEvtList.add(logRecord);
            }
            else {
                String stringRequest = JSON.serialize(req.request);
                creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,stringRequest,req.requestName,
                                                                        req.responseDefault,req.recordId,req.errorMsg);
                recordEvtList.add(logRecord);
            }
        }
        SYNC_MDT001_ParametrageSynchro__mdt meta = [SELECT Label,Valeur__c FROM SYNC_MDT001_ParametrageSynchro__mdt where Label = 'WSLogsActivation' limit 1 ];
        if(meta!=null && meta.Valeur__c == '1'){
            EventBus.publish(recordEvtList);
            System.debug('event');
        }
        //createLogs(JSON.serialize(recordList));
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
}