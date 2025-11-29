/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 10-31-2024
 * @last modified by  : David DIOP
 *  13/06/2024 -DD- 362698 Ajout Record Id EF sur log 
 * 31/10/2024 - DD - 367677 - Retravailler le flow de synchro EF Ajout message synchro
**/
public with sharing class WS008MajClient_LogResults {
    public class Requests {
        @InvocableVariable(label='response 200  ')
        public ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fabonne_OUT_200_cmRcliMod2 response200;
        
        @InvocableVariable(label='response 400  ')
        public ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fabonne_EXC_400_problemDetailDocument indexResponse400;
        
        @InvocableVariable(label='response 500 ')
        public ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fabonne_EXC_500_problemDetailDocument indexResponse500;
        
        @InvocableVariable(label='response default  ')
        public String responseDefault;
        
        @InvocableVariable(label='request body ')
        public ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fabonne_IN_body request; 
        
        @InvocableVariable(label='request name')
        public String  requestName;
        
        @InvocableVariable(label='request code')
        public String  requestCode;
        
        @InvocableVariable(label='request message')
        public String  errorMsg;
        
        @InvocableVariable(label='record id')
        public String  recordId;
        
        @InvocableVariable(label='Tech Synchro Status')
        public String  TechSynchroStatus;

        @InvocableVariable(label='Message Synchro')
        public String  messageSynchro;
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
                creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,
                                                                       stringRequest,
                                                                       req.requestName,
                                                                       stringOutput,
                                                                       req.recordId,
                                                                       req.errorMsg,
                                                                       req.TechSynchroStatus,
                                                                       req.messageSynchro);
                recordEvtList.add(logRecord);
            }
            else if(req.requestCode == '400'){
                String stringOutput = JSON.serialize(req.indexResponse400);
                String stringRequest = JSON.serialize(req.request);
                creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,
                                                                       stringRequest,
                                                                       req.requestName,
                                                                       stringOutput,
                                                                       req.recordId,
                                                                       req.errorMsg,
                                                                       req.TechSynchroStatus,
                                                                       req.messageSynchro);
                recordEvtList.add(logRecord);
            }
            else if(req.requestCode == '500'){
                String stringOutput = JSON.serialize(req.indexResponse500);
                String stringRequest = JSON.serialize(req.request);
                creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,
                                                                       stringRequest,
                                                                       req.requestName,
                                                                       stringOutput,
                                                                       req.recordId,
                                                                       req.errorMsg,
                                                                       req.TechSynchroStatus,
                                                                       req.messageSynchro);
                recordEvtList.add(logRecord);
            } 
            else {
                String stringRequest = JSON.serialize(req.request);
                creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,
                                                                       stringRequest,
                                                                       req.requestName,
                                                                       req.responseDefault,
                                                                       req.recordId,
                                                                       req.errorMsg,
                                                                       req.TechSynchroStatus,
                                                                       req.messageSynchro);
                recordEvtList.add(logRecord);
            }
        }
        SYNC_MDT001_ParametrageSynchro__mdt meta = [SELECT Label,Valeur__c 
                                                    FROM SYNC_MDT001_ParametrageSynchro__mdt 
                                                    where Label = 'WSLogsActivation' 
                                                    limit 1 ];
        if(meta!=null && meta.Valeur__c == '1'){
            EventBus.publish(recordEvtList);
            System.debug('event');
        }
        //createLogs(JSON.serialize(recordList));
        return responseWrapper;
    }
    
    public static creationLogEvent__e  webServiceLogEvtCreate(String responseCode,
                                                              String requestBody,
                                                              String name,
                                                              String responseBody,
                                                              String recordId,
                                                              String errorMsg,
                                                              String TechSynchroStatus,
                                                              String messageSynchro){
        creationLogEvent__e log = new creationLogEvent__e();
        log.ResponseCode__c = responseCode;
        log.ResquestBody__c = requestBody;
        log.Name__c = name;
        if(responseBody != NULL &&
           responseBody.length() > 131000) {
               log.ResponseBody__c = responseBody.substring(0, 131000);
           }
        else{
            log.ResponseBody__c = responseBody;
        }
        log.RecordId__c = recordId;
        if(errorMsg != NULL &&
           errorMsg.length() > 131000) {
               log.ErrorMsg__c = errorMsg.substring(0, 131000);
           }
        else{
            log.ErrorMsg__c = errorMsg;
        }
        log.Tech_SynchroStatus__c = TechSynchroStatus;
        log.MessageDeSynchronisation__c = messageSynchro;
        return  log;
    }

   /* public static WebServiceLogs__c  webServiceLogCreate(String responseCode,String requestBody,String name,String responseBody,String recordId,String errorMsg){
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
    public Static void createLogs(String  logs){
        List<WebServiceLogs__c> logsList =  (List<WebServiceLogs__c>)JSON.deserializeStrict(logs,List<WebServiceLogs__c>.class);
        insert  logsList;
    }*/
}