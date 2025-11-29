/**
 * @description       :
 * @author            : david.diop.ext@suez.com
 * @group             :
 * @last modified on  : 02-17-2025
 * @last modified by  : Siwar BEN HAMIDA
 * 28/11/2024 - SBH - 370149 - Mise en place greenId 
 * 14/02/2025 - ATA - 367679 - Harmonisation des WSL
 **/
public with sharing class BAT_RattrapageMajCommentaireDemande247 implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    
    public Integer maxdelaiMajDemande;
    public Database.querylocator start(Database.BatchableContext bc){
        
        System.debug('##### START #####');
        List<SYNC_MDT001_ParametrageSynchro__mdt> metas = [SELECT QualifiedApiName,Valeur__c 
                                                           FROM SYNC_MDT001_ParametrageSynchro__mdt 
                                                           WHERE QualifiedApiName = 'maxdelaiMajClient'];
        for (SYNC_MDT001_ParametrageSynchro__mdt meta : metas) {
            if (metas.size() > 0) {
                System.debug('ApiNAme++++++ ' + meta.QualifiedApiName);
                maxdelaiMajDemande = Integer.valueOf(meta.Valeur__c);
            }
        }
        
        String query = 'SELECT Id, Description, TECH_SynchroStatus__c, ODYDossierID__c, CaseNumber, ' + 
            ' Tech_LastModifiedCommentByUserId__c, CommentaireInterne__c' +
            ' FROM Case ' +
            ' WHERE ODYDossierID__c != null AND (TECH_SynchroStatus__c = \'A synchroniser\' ' +
            ' OR (TECH_SynchroStatus__c = \'KO\' AND FirstSyncDate__c = LAST_N_DAYS:' + maxdelaiMajDemande + '))' +
            ' ORDER BY TECH_SynchroStatus__c ';
        return Database.getQueryLocator(query);
    }
    public void execute(Database.BatchableContext bc, List<Case> demandesList){
        
        // Check whether there's already a similar batch running
        List<AsyncApexJob> processingJobList = [SELECT Id
                                                FROM AsyncApexJob 
                                                WHERE Status = 'Processing' 
                                                AND ApexClass.Name = 'BAT_RattrapageMajCommentaireDemande247' 
                                                AND JobType = 'BatchApex'];
        if(processingJobList.size() > 0){
            finish(bc);
        }
        
        System.debug(' Liste des Demandes' + demandesList);
        System.debug('##### EXECUTE #####');
        
        Set<Id> userIds =  new Set<Id>();
        for(Case demande : demandesList){
            userIds.add(demande.Tech_LastModifiedCommentByUserId__c);
        }
        
        Map<Id, User> userInfoMap = new Map<Id, User>([SELECT Id, FederationIdentifier, UserRole.Name 
                                                       FROM User  
                                                       WHERE Id IN :userIds]);
        Map<Id, Map<String, String>> inputMaps = new Map<Id, Map<String, String>>();
        Map<Id, String> inputMapError = new Map<Id, String>();
        
        for(Case demande : demandesList){
            Map<String, String> inputMap = new Map<String, String>();
            try{
                if(userInfoMap.containsKey(demande.Tech_LastModifiedCommentByUserId__c)){
                    User userInfo = userInfoMap.get(demande.Tech_LastModifiedCommentByUserId__c);
                    String Federation = userInfo.FederationIdentifier != null ? userInfo.FederationIdentifier : 'SF_USER';
                    String userRoleName = userInfo.UserRole != null ? userInfo.UserRole.Name : '';
                    String description = demande.CommentaireInterne__c + '\n'
                        +' Créé par : '+ userRoleName + ' - ' + Federation + ' - Demande ILIADE n°' + demande.CaseNumber;
                    
                    inputMap.put('input_codeSysteme', '98');
                    inputMap.put('input_commentaire', description);
                    inputMap.put('input_idDossier', demande.ODYDossierID__c);
                    inputMap.put('input_origin', 'CRM');
                    inputMap.put('input_utilisateur', Federation);
                    inputMap.put('IdRecordCase', demande.Id);
                    inputMap.put('callFromApexClass', 'Batch');
                    inputMaps.put(demande.Id, inputMap);
                }
            }
            catch (Exception e){
                inputMapError.put(demande.Id, e.getMessage());
            }
        }
        if(!Test.isRunningTest()){
            majCommentaireDemandeCallout(inputMaps, inputMapError);
        }
    }
    public void finish(Database.BatchableContext bc){
        System.debug('##### BATCH DONE EXECUTING #####');
    }
    
    // maj commentaire demande
    public void majCommentaireDemandeCallout(Map<Id, Map<String, String>> inputMaps, Map<Id, String> inputMapError){
        
        Map<String,String> inputMap = New Map<String,String>();
        List<Case> caseToUpdateList = new List<Case>();
        Map<id, Case> caseToUpdateMap = new Map<id, Case>();
        List<WebServiceLogs__c> logList = new List<WebServiceLogs__c>();
        
        for (Id key : inputMaps.keySet()) {
            
            Flow.Interview.WS020_MajDemande myFlow = new Flow.Interview.WS020_MajDemande(inputMaps.get(key));
            myFlow.start();
            
            WebServiceLogs__c l = WS_CreateLogRecord.webServiceLogCreate((String)myFlow.getVariableValue('output_responseCode'), 
                                                                         (String)myFlow.getVariableValue('output_responseBody'), 
                                                                         (String)myFlow.getVariableValue('output_requestBody'), 
                                                                         'MajDossier', 
                                                                         (String)myFlow.getVariableValue('output_errMsg'), 
                                                                         key);
            logList.add(l);
            
            // Update the related case
            Case newCase = new Case(Id = key,
                                    TECH_SynchroStatus__c = String.valueOf(myFlow.getVariableValue('output_synchroStatus')));
            
            if(newCase.TECH_SynchroStatus__c == 'OK'){
                caseToUpdateList.add(newCase);
            } else {
                caseToUpdateMap.put(key, newCase);
            }
            
        }
        for(Id key : inputMapError.keySet()){
            Case errCase = new Case(Id = key,
                                    TECH_SynchroStatus__c = 'KO',
                                    TECH_SynchroErreur__c = inputMapError.get(Key));
            caseToUpdateMap.put(key, errCase);
        }
        
        if(caseToUpdateMap.keySet().size() > 0){
            
            // Query the related cases and check the FirstSyncDate__c
            Map<id, Case> relatedCaseMap = new Map<id, Case>([SELECT id, FirstSyncDate__c
                                                              FROM Case 
                                                              WHERE id IN: caseToUpdateMap.keySet()
                                                              AND FirstSyncDate__c = NULL]);
            for(String i : relatedCaseMap.keySet()){
                caseToUpdateMap.get(i).FirstSyncDate__c = system.today();
            }
            caseToUpdateList.addAll(caseToUpdateMap.values());
        }
        
        if(caseToUpdateList.size() > 0){
            update caseToUpdateList;
        }
        if(LogList.size() > 0){
            insert logList;
        }
    }
}