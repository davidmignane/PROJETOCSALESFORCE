/**
 * @description       : Batch creation de dossier
 * @author            : AMARA DIABATE
 * @group             : 
 * @last modified on  : 10-15-2025
 * @last modified by  : Ariane TANGUY
 * Ajout input  IdFacture / IdPdsOdy 361834 pour le demande de type DEG
 * 06/04/2024 - DD - 358431 - vérification isFalseOutput4  pour annuler la création des logs 
 * 05/07/2024 - ATA - 363945 - Ajout de la firstSyncDate si 1ere synchro KO
 * 15/07/2024 - ADIA- 363001 - Mise à jour de la nature de la demande via transco
 * 01/08/2024 - ATA - 362404 - Gestion des demandes MPA
 * 27/09/2024 - ATA - 367402 - Doublon de synchro
 * 22/10/2024 - SBH - 367676 - Retravailler les flow autour de la création d'un dossier
 * 13/11/2024 - DD -  366743 - [Gestion de la demande] Création d'un champ Email client
 * 05/12/2024 - ATA - 374838 - Envoi de la nature de la demande au lieu de la transco
 * 09/01/2025 - ATA - 375970 - Correction de la nature envoyée
 * 11/02/2025 - ATA - 374557 - Synchroniser les demandes une fois que le batch de rattrapage a rejoué les EF
 * 09/04/2025 - AJR - 379542 : Optimisation des flow WS
 * 25/07/2025 - DD -  384643 : suppression de la création en double des dossiers depuis le batch de propagation 
 * 15/10/2025 - DD -  388595 :  la synchro Case ne se lance pas si la synchro EF est en train de tourner
 **/
public with sharing class BAT_PropagationCase implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{	
    
    // var global 
    public Integer maxdelaiMajClient;
    public static final String DATEFORMAT = 'yyyy-MM-dd\'T\'HH:mm:ss.SSS\'Z\'';
    public Map<Id, Map<String, String>> bodyAPI;
    
    public Database.querylocator start(Database.BatchableContext bc){
        
        // Check whether there's already a similar batch running 
        List<AsyncApexJob> processingJobList = [SELECT Id
                                                FROM AsyncApexJob 
                                                WHERE Status = 'Processing' 
                                                AND ApexClass.Name = 'BAT_PropagationCase' 
                                                AND JobType = 'BatchApex'];
        if(processingJobList.size() > 0){
            return Database.getQueryLocator('SELECT id FROM Case LIMIT 0');
        }
        
        System.debug('##### START #####');
        List<SYNC_MDT001_ParametrageSynchro__mdt> metas = [SELECT QualifiedApiName,Valeur__c 
                                                           FROM SYNC_MDT001_ParametrageSynchro__mdt 
                                                           WHERE QualifiedApiName = 'maxdelaiMajClient'];
        for (SYNC_MDT001_ParametrageSynchro__mdt meta : metas) {
            if (metas.size() > 0) {
                System.debug('ApiNAme++++++ ' + meta.QualifiedApiName);
                maxdelaiMajClient = Integer.valueOf(meta.Valeur__c);
            }
        }
        
        // recuperation des demandes KO ou à envoyer vers odyssee
        String query = 'SELECT Id, ' +
            'CommunicationsSortantesCourrier__c, CommunicationsSortantesMail__c, CommunicationsSortantesSMS__c, ' + 
            'Date_ASI_DSI__c, Description, CommentaireInterne__c,Status,CaseNumber, ' + 
            'EntiteDeFacturationDemande__r.Client_Prospect__c, EntiteDeFacturationDemande__r.ODYCompteID__c, ' + 
            'FactureSurconsommation__c, Nature__c, OdyPDSId__c, ODYActeurID__c, ODYSiteID__c,ODYDossierID__c, ' +
            'Soustype__c, ssType__c, TECH_Source__c, Type,Origin,Tech_LastModifiedCommentByUserId__c,CreatedBy.Alias, ' + 
            'TypologieDemande__r.Demande_Client__c,TypologieDemande__r.Type__c,TypologieDemande__r.SousType__c ' + 
            'FROM Case ' +  
            'WHERE ODYDossierID__c = NULL ' +
            'AND (TECH_SynchroStatus__c = \'A synchroniser\' ' + 
            'OR (TECH_SynchroStatus__c = \'KO\' AND FirstSyncDate__c = LAST_N_DAYS:' + maxdelaiMajClient + ')) ' +
            'ORDER BY TECH_SynchroStatus__c ';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<Case> demandesList){
        
        System.debug(' List des Demandes' + demandesList);
        System.debug('##### EXECUTE #####');
        
        Map<String, Map<String, Object>> mapMapMap = creactionDemande.propagationCase(demandesList,true);
        Map<String, Map<String, String>> inputMap = (Map<String, Map<String, String>>)mapMapMap.get('input');
        Map<String, String> errorMap = (Map<String, String>)mapMapMap.get('error');
        createDossierCallout(inputMap, errorMap);
    }
    
    public void finish(Database.BatchableContext bc){
        System.debug('##### BATCH DONE EXECUTING #####');
    }
    
    // creation de dossier
    public void createDossierCallout(Map<String, Map<String, String>> inputMaps, Map<String, String> inputMapError){
        
        List<Case> caseToUpdateList = new List<Case>();
        Map<id, Case> caseToUpdateMap = new Map<id, Case>();
        List<WebServiceLogs__c> logList = new List<WebServiceLogs__c>();
        //AJR 
        String  bouchonVal = [  SELECT id, valeur__c from SYNC_MDT001_ParametrageSynchro__mdt
                                WHERE DeveloperName = 'Bouchon_WS008_MajClientModPerso2'].Valeur__c;
        String  keyVal = [      SELECT id, valeur__c from SYNC_MDT001_ParametrageSynchro__mdt
                                 WHERE Label = 'Key'].valeur__c;

        for (String key : inputMaps.keySet()) {
            
             //AJR
            inputMaps.get(key).put('ApiKey',keyVal);            
            inputMaps.get(key).put('BouchonValue', bouchonVal);
            
            Flow.Interview.WS004_creation_dossier myFlow = new Flow.Interview.WS004_creation_dossier(inputMaps.get(key));
            myFlow.start();
            
            WebServiceLogs__c l = WS_CreateLogRecord.webServiceLogCreate(String.valueOf(myFlow.getVariableValue('responseCode')),
                                                                         String.valueOf(myFlow.getVariableValue('output_log_Response_Body')),
                                                                         String.valueOf(myFlow.getVariableValue('output_log_Request_Body')),
                                                                         String.valueOf(myFlow.getVariableValue('output_log_name')),
                                                                         String.valueOf(myFlow.getVariableValue('messageRetour')),
                                                                         Key);
            logList.add(l);
                
            // Update the related case
            Case newCase = new Case(Id = key, 
                                    ODYDossierID__c = String.valueOf(myFlow.getVariableValue('idDossier')), 
                                    TECH_SynchroStatus__c = String.valueOf(myFlow.getVariableValue('output_Case_statut_synchro')),
                                    Message_de_synchronisation__c = String.valueOf(myFlow.getVariableValue('messageRetour'))); 
            if(newCase.TECH_SynchroStatus__c == 'OK'){
                caseToUpdateList.add(newCase);
            } else {
                caseToUpdateMap.put(key, newCase);
            }
        }
        
        for(String key : inputMapError.keySet()){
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
        if(logList.size() > 0){
            insert logList;
        }
    }
}