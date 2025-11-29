/**
 * @description       : Batch d'envoi des données à ODY lorsqu'il y a plus de 50 EF modifiées
 * @author            : Ariane TANGUY
 * @group             :
 * @last modified on  : 11-27-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 * 12/03/2024 - DD - 366117 : Permettre la propagation en temps réel des EF vers ODY
 * 18/02/2025 - ATA - 367679 : Harmonisation des WSL
 * 09/04/2025 - AJR - 379542 : Optimisation des flow WS
 **/
public with sharing class BAT_MajModPerso2 implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts {
    
    Map<String, Map<String, String>> inputMap;
    Map<String, String> errorMap;
    
    public BAT_MajModPerso2(Map<String, Map<String, String>> i, Map<String, String> e) {
        inputMap = i;
        errorMap = e;
    }
    
    public Database.querylocator start(Database.BatchableContext bc){
        List<String> formattedKeys = new List<String>();
        for (Id key : inputMap.keySet()) {
            formattedKeys.add('\'' + key + '\'');
        }
        String s = '(' + String.join(formattedKeys, ', ')+')';
        String query = 'SELECT id ' +
            'FROM EntiteFacturation__c WHERE id IN ' + s;
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<EntiteFacturation__c> efList){
        
        if(!Test.isRunningTest()){
            createProspectCallout(inputMap, errorMap);
        }
    }
    
    public static void createProspectCallout(Map<String, Map<String, String>> inputMaps, Map<String, String> inputMapError){
        
        Map<String, String> inputMap = New Map<String, String>();
        List<EntiteFacturation__c> EFToUpdateList = new List<EntiteFacturation__c>();
        Map<id, EntiteFacturation__c> EFToUpdateMap = new Map<id, EntiteFacturation__c>();
        List<creationLogEvent__e> logEventList = new List<creationLogEvent__e>();
           //AJR   
           String  bouchonVal = [  SELECT id , valeur__c FROM SYNC_MDT001_ParametrageSynchro__mdt 
                                    WHERE DeveloperName = 'Bouchon_WS008_MajClientModPerso2'].Valeur__c;
            String  keyVal = [      SELECT id, valeur__c  FROM SYNC_MDT001_ParametrageSynchro__mdt 
                                    WHERE Label = 'Key'].valeur__c;

        for (String key : inputMaps.keySet()) {
            
            //AJR 
            inputMaps.get(key).put('ApiKey',keyVal);            
            inputMaps.get(key).put('BouchonValue', bouchonVal);
            inputMaps.get(key).put('output_id', key); 
           
            Flow.Interview.WS008_MajClientModPerso2 myFlow = new Flow.Interview.WS008_MajClientModPerso2(inputMaps.get(key));
            myFlow.start();
            
            WebServiceLogs__c LogRecord = new WebServiceLogs__c();
            
            // Create Log Record using Platform Event 
            String messageSynchro = String.valueOf(myFlow.getVariableValue('message_Synchronisation'));
            if(messageSynchro != NULL && messageSynchro.length() > 254){
                messageSynchro = messageSynchro.left(254);
            }
            creationLogEvent__e l = WS_CreateLogRecord.webServiceLogEvtCreate(String.valueOf(myFlow.getVariableValue('responseCode')), 
                                                                              String.valueOf(myFlow.getVariableValue('output_response_body')), 
                                                                              String.valueOf(myFlow.getVariableValue('output_request_body')), 
                                                                              String.valueOf(myFlow.getVariableValue('output_log_name')), 
                                                                              String.valueOf(myFlow.getVariableValue('message_Synchronisation')), 
                                                                              key, 
                                                                              messageSynchro, 
                                                                              String.valueOf(myFlow.getVariableValue('output_ef_statut_synchro')),
                                                                              false);
            logEventList.add(l);
            
            EntiteFacturation__c e = new EntiteFacturation__c(Id = key, 
                                                              TECH_Bypass__c = TRUE,
                                                              TECH_SynchroStatus__c = String.valueOf(myFlow.getVariableValue('output_ef_statut_synchro')),
                                                              MessageDeSynchronisation__c = messageSynchro);
            if(e.TECH_SynchroStatus__c == 'OK'){
                EFToUpdateList.add(e);
            } else {
                EFToUpdateMap.put(key, e);
            }
        } 
        
        for(Id key : inputMapError.keySet()){
            EntiteFacturation__c e = new EntiteFacturation__c(Id = key, 
                                                              TECH_Bypass__c = TRUE,
                                                              TECH_SynchroStatus__c = 'KO', 
                                                              TECH_SynchroErreur__c = inputMapError.get(Key));
            EFToUpdateMap.put(key, e);
        }
        
        if(EFToUpdateMap.keySet().size() > 0){
            // Query the related EF and check the FirstSyncDate__c
            Map<id, EntiteFacturation__c> relatedEFMap = new Map<id, EntiteFacturation__c>([SELECT id, FirstSyncDate__c
                                                                                            FROM EntiteFacturation__c 
                                                                                            WHERE id IN: EFToUpdateMap.keySet()
                                                                                            AND FirstSyncDate__c = NULL]);
            for(String i : relatedEFMap.keySet()){
                EFToUpdateMap.get(i).FirstSyncDate__c = system.today();
            }
            EFToUpdateList.addAll(EFToUpdateMap.values());
        }
        
        if(EFToUpdateList.size() > 0){
            update EFToUpdateList; 
        }
        update EFToUpdateList;
        
        EventBus.publish(logEventList);
    }
    
    public void finish(Database.BatchableContext bc){
        System.debug('##### BATCH DONE EXECUTING #####');
    }
}