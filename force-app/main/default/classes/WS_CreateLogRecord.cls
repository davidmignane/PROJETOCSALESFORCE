/**
 * @description       : 
 * @author            : Imen JAOUADI
 * @group             : 
 * @last modified on  : 11-27-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
public with sharing class WS_CreateLogRecord {
    
    public class Log {
        
        @InvocableVariable(label='response code')
        public String  responseCode;
        
        @InvocableVariable(label='response body')
        public String  responseBody;
        
        @InvocableVariable(label='request body')
        public String requestBody;
        
        @InvocableVariable(label='request name')
        public String requestName;
        
        @InvocableVariable(label='error message')
        public String errorMessage; 
        
        @InvocableVariable(label='record id')
        public String  recordId;
        
        @InvocableVariable(label='message synchro')
        public String  messageSynchro;
        
        @InvocableVariable(label='tech synchro status')
        public String  techSynchStatus;

        
        @InvocableVariable(label='Is_changed_classeClient')
        public Boolean  Is_changed_classeClient;
    }
    
    @InvocableMethod
    public static void logsToLogsEvent(List<Log> logsList) {
        
        List<creationLogEvent__e>  recordEvtList =  new List<creationLogEvent__e>();
        
        system.debug('log to create:'+logsList);
        for (Log req : logsList) { 
            creationLogEvent__e logEvent = webServiceLogEvtCreate(req.responseCode, 
                                                                  JSON.serialize(req.responseBody),
                                                                  JSON.serialize(req.requestBody), 
                                                                  req.requestName, 
                                                                  req.errorMessage, 
                                                                  req.recordId, 
                                                                  req.messageSynchro, 
                                                                  req.techSynchStatus,
                                                                  req.Is_changed_classeClient
                                                                  );
            recordEvtList.add(logEvent);
        }
        
        SYNC_MDT001_ParametrageSynchro__mdt meta = [SELECT Label,Valeur__c 
                                                    FROM SYNC_MDT001_ParametrageSynchro__mdt 
                                                    WHERE Label = 'WSLogsActivation' 
                                                    LIMIT 1];
        if(meta!=null && meta.Valeur__c == '1'){
            EventBus.publish(recordEvtList);
        }
    }

    public static creationLogEvent__e  webServiceLogEvtCreate(String responseCode, 
                                                              String responseBody, 
                                                              String requestBody, 
                                                              String name, 
                                                              String errorMsg,
                                                              String recordId, 
                                                              String messageSynchro,
                                                              String TechSynchroStatus,
                                                              Boolean Is_changed_classeClient){
        creationLogEvent__e logEv = new creationLogEvent__e();
        logEv.ResponseCode__c = responseCode;
        if(responseBody != NULL && responseBody.length() > 131000) {
            logEv.ResponseBody__c = responseBody.substring(0, 131000);
        } else {
            logEv.ResponseBody__c = responseBody;
        }
                                                                  
        logEv.ResquestBody__c = requestBody;
        logEv.Name__c = name;
        if(errorMsg != NULL && errorMsg.length() > 131000) {
            logEv.ErrorMsg__c = errorMsg.substring(0, 131000);
        } else {
            logEv.ErrorMsg__c = errorMsg;
        }
                                                                  
        if(recordId != NULL){
            logEv.RecordId__c = recordId;
        } else {
            logEv.RecordId__c = '';
        }
        if(TechSynchroStatus != NULL){
            logEv.Tech_SynchroStatus__c = TechSynchroStatus;
        } else {
            logEv.Tech_SynchroStatus__c = '';
        }
        if(messageSynchro != NULL){
            logEv.MessageDeSynchronisation__c = messageSynchro;
        } else {
            logEv.MessageDeSynchronisation__c = '';
        }

        if(Is_changed_classeClient != NULL){ 
        logEv.ILI_TECH_IsChangedClasseClient__c = Is_changed_classeClient;
        }

        
        system.debug('log event record:'+logEV); 
        return logEv;
    }
    
    public static creationDossierEvent__e creationDossierEventCreate(String idDossier, String idRecord, String Tech_SynchroStatus, String msgSynchro){
        
        creationDossierEvent__e creationDossierEvt = new creationDossierEvent__e();
        creationDossierEvt.dossierId__c = idDossier;
        creationDossierEvt.recordId__c = idRecord;
        creationDossierEvt.Tech_SynchroStatus__c = Tech_SynchroStatus; 
        creationDossierEvt.firstSyncDate__c = System.today();
        creationDossierEvt.Message_de_synchronisation__c = msgSynchro;
        return creationDossierEvt;
    }
    
    public static WebServiceLogs__c webServiceLogCreate(String responseCode, 
                                                        String responseBody, 
                                                        String requestBody, 
                                                        String name, 
                                                        String errorMsg, 
                                                        String recordId){
        
        WebServiceLogs__c w = new WebServiceLogs__c(Name = name, 
                                                    RecordId__c = recordId);
                                    
		if(responseCode != NULL){
            w.ResponseCode__c = responseCode.contains('.0') ? responseCode.replace('.0', '') : responseCode;
        }
        
        if(!Test.isRunningTest()){
            if(responseBody != NULL){
                responseBody = responseBody.contains('\\n') ? responseBody.replace('\\n', '\n') : responseBody;
                responseBody = responseBody.contains('\\') ? responseBody.replace('\\', '') : responseBody;
                if(responseBody.length() > 131000) {
                    w.ResponseBody__c = responseBody.substring(0, 131000);
                } else{
                    w.ResponseBody__c = responseBody;
                }
            }
            if(requestBody != NULL){
                requestBody = requestBody.contains('\\n') ? requestBody.replace('\\n', '\n') : requestBody;
                requestBody = requestBody.contains('\\') ? requestBody.replace('\\', '') : requestBody;
                if(requestBody.length() > 131000) {
                    w.ResquestBody__c = requestBody.substring(0, 131000);
                } else{
                    w.ResquestBody__c = requestBody;
                }
            }
            if(errorMsg != NULL){
                errorMsg = errorMsg.contains('\\n') ? errorMsg.replace('\\n', '\n') : errorMsg;
                errorMsg = errorMsg.contains('\\') ? errorMsg.replace('\\', '') : errorMsg;
                if(errorMsg.length() > 131000) {
                    w.ErrorMsg__c = errorMsg.substring(0, 131000);
                } else{
                    w.ErrorMsg__c = errorMsg;
                }
            }
        }
                                                            
		// Assign the lookup
		if(recordId != NULL){
            switch on ((id)recordId).getSObjectType().getDescribe().getName() {
                when 'Case' {
                    w.Demande__c = recordId;
                }	
                when 'EntiteFacturation__c' {
                    w.EntiteFacturation__c = recordId;
                }
                when 'Site__c' {
                    w.Site__c = recordId;
                }
                when 'PDS__c' {
                    w.PDS__c = recordId;
                }
                when else {
                    // NOTHING
                } 
            }
        }
                                                            
        return w;
    }
}