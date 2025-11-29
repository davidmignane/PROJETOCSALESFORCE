/**
 * @description       : 
 * @author            : David DIOP
 * @group             : 
 * @last modified on  : 19/12/2024
 * @last modified by  : Ariane TANGUY - 367679 - Harmonisation des WSL
**/
public with sharing class BAT_PropagationSitePatrimoine implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts {
    
    public Integer maxdelaiMajSite;
    
    public BAT_PropagationSitePatrimoine() {
    }
    
    public Database.querylocator start(Database.BatchableContext bc){
        
        List<SYNC_MDT001_ParametrageSynchro__mdt> metas = [SELECT QualifiedApiName,Valeur__c 
                                                           FROM SYNC_MDT001_ParametrageSynchro__mdt 
                                                           WHERE QualifiedApiName  = 'maxdelaiMajClient'];
        
        for (SYNC_MDT001_ParametrageSynchro__mdt meta : metas) {
            if (metas.size() > 0) {
                System.debug('ApiNAme++++++ '+meta.QualifiedApiName);
                maxdelaiMajSite =  Integer.valueOf(meta.Valeur__c);
            }
        }
        
        String query = 'SELECT Id, TECH_SynchroStatus__c,ODYSiteID__c,TypeResidence__c,' + 
            'TypeSite__c,CodeAPE__c,NomProprietaire__c' +
            ' FROM Site__c '+
            'WHERE TECH_SynchroStatus__c =\'A synchroniser\' OR (TECH_SynchroStatus__c = \'KO\' AND FirstSyncDate__c = LAST_N_DAYS:' +
            maxdelaiMajSite +') ORDER BY TECH_SynchroStatus__c';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<Site__c> sites){
        
        System.debug('sites'+sites);
        System.debug('##### EXECUTE #####');
        
        Map<Id,Map<String,String>> inputMaps = new Map<Id,Map<String,String>>();
        Map<Id,String> inputMapError = new Map<Id,String>();
        
        for(Site__c site : sites){
            Map<String,String> inputMap = new Map<String,String>();
            try{
                inputMap.put('input_applicationSource', 'Y');
                inputMap.put('input_codeSystem', '98');
                inputMap.put('input_origine', 'CRM');
                inputMap.put('input_idSite', site.ODYSiteID__c);
                inputMap.put('input_proprietaire', site.NomProprietaire__c);
                inputMap.put('input_typeResidence', site.TypeResidence__c);
                inputMap.put('input_typeSite', site.TypeSite__c);
                inputMap.put('input_codeApe', site.CodeAPE__c);
                inputMap.put('input_IdRecordSite', site.Id);
                inputMap.put('callFromApexClass', 'Batch');
                inputMaps.put(site.Id, inputMap);
            }
            catch (Exception e){
                inputMapError.put(site.Id, e.getMessage());
            }
        }
        if(!Test.isRunningTest()){
            CallMajSiteCallout(inputMaps, inputMapError);
        }
    }
    
    public void CallMajSiteCallout(Map<Id, Map<String, String>> inputMaps, Map<Id, String>inputMapError){
        
        Map<String, String> inputMap = New Map<String, String>();
        List<Site__c> siteToUpdateList = new List<Site__c>();
        List<WebServiceLogs__c> logList = new List<WebServiceLogs__c>();
        
        for (Id key : inputMaps.keySet()) {
            
            Flow.Interview.WS021_MajPatrimoine myFlow = new Flow.Interview.WS021_MajPatrimoine(inputMaps.get(key));
            myFlow.start();
            WebServiceLogs__c l = WS_CreateLogRecord.webServiceLogCreate((String)myFlow.getVariableValue('output_ResponseCode'), 
                                                                         (String)myFlow.getVariableValue('output_responseBody'), 
                                                                         (String)myFlow.getVariableValue('output_requestBody'), 
                                                                         'MajSitePatrimoine', 
                                                                         (String)myFlow.getVariableValue('output_errorMessage'), 
                                                                         key);
            logList.add(l);
            
            Site__c s = new Site__c(Id = key, 
                                    TECH_SynchroStatus__c = String.valueOf(myFlow.getVariableValue('output_statut_synchro')));
            siteToUpdateList.add(s);
        }
        
        Map<id, Site__c> siteToUpdateMap = new Map<id, Site__c>();
        for(Id key : inputMapError.keySet()){
            Site__c s = new Site__c(Id = key, TECH_SynchroStatus__c = 'KO');
            siteToUpdateMap.put(key, s);
        }
        if(siteToUpdateMap.keySet().size() > 0){
            siteToUpdateList.addAll(siteToUpdateMap.values());
        }
        
        update siteToUpdateList;
        upsert logList;
    }
    
    public void finish(Database.BatchableContext bc){
        System.debug('##### BATCH DONE EXECUTING #####');
    }
}