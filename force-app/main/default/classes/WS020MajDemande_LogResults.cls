/**
 * @description       : 
 * @author            : David DIOP
 * @group             : 
 * @last modified on  : 06-27-2024
 * @last modified by  : David DIOP
 * DD 363501 Synchronisation des commentaires de Demande Iliade > Ody
**/
public with sharing class WS020MajDemande_LogResults {
    public class Requests {
        @InvocableVariable(label='response 200  ')
        public String  response200;

        @InvocableVariable(label='response 400  ')
        public ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_400 majResponse400;

        @InvocableVariable(label='response 500 ')
        public ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_500 majResponse500;

        @InvocableVariable(label='response default  ')
        public String responseDefault;

        @InvocableVariable(label='request body ')
        public ExternalService.EXTSRV008SicDemande_Postx20MajDemande_IN_body request; 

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

    @InvocableMethod
    public static List<Results> translateADR(List<Requests> requestList) {
        List<Results> responseWrapper = new List<Results>();  
        List<WebServiceLogs__c>  recordList =  new List<WebServiceLogs__c>();
        List<creationLogEvent__e>  recordEvtList =  new List<creationLogEvent__e>();
        for (Requests req : requestList) { 
            if(req.requestCode == '200'){

                Map<String,String> ResponseBody = new Map<String,String> ();
                if(req.response200 == '1'){
                    ResponseBody.put('messageRetour','Mise à jour effectué avec success');
                    ResponseBody.put('codeRetour',req.response200);
                } else {
                    ResponseBody.put('messageRetour','La mise à jour a échoué');
                    ResponseBody.put('codeRetour',req.response200);
                }
                String stringOutput = JSON.serialize(ResponseBody);

                String stringRequest = JSON.serialize(req.request);
                creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,stringRequest,req.requestName,stringOutput,req.recordId,req.errorMsg);
                recordEvtList.add(logRecord);
            }
           else if(req.requestCode == '400'){
                String stringOutput = JSON.serialize(req.majResponse400);
                String stringRequest = JSON.serialize(req.request);
                creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,stringRequest,req.requestName,stringOutput,req.recordId,req.errorMsg);
                recordEvtList.add(logRecord);
            }
            else if(req.requestCode == '500'){
                String stringOutput = JSON.serialize(req.majResponse500);
                String stringRequest = JSON.serialize(req.request);
                creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,stringRequest,req.requestName,stringOutput,req.recordId,req.errorMsg);
                recordEvtList.add(logRecord);
            } 
            else {
                String stringRequest = JSON.serialize(req.request);
                creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,stringRequest,req.requestName,req.responseDefault,req.recordId,req.errorMsg);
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