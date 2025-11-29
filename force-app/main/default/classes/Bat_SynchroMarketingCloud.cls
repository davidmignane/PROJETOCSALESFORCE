/**
* @description       : 
* @author            : Siwar ben hamida
* @group             : 
* @last modified on  : 11-21-2025
* @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
*18/11/2025 - SBH - 388921 - Ajouter le champ "Demande associée" sur l'objet IER Email
**/
public with sharing class Bat_SynchroMarketingCloud implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
     
    
    // Bat_SynchroMarketingCloud b = new Bat_SynchroMarketingCloud();
    // Database.executeBatch(b);
     public String s;
     public List<et4ae5__IndividualEmailResult__c> EmailToUpdate;
     public List<ExternalService.EXTSRV015MARKETINGCLOUD_getDataExtensionRows_OUT_200_items> ListItems;
     public Bat_SynchroMarketingCloud(){
      s = '';
        
    }
    
    public Database.querylocator start(Database.BatchableContext bc){
          s = 'Id; objet; url;demande \n';
          String query = 
            'SELECT Id, Objet__c, Visueldelemail__c, Demande_associee__c, et4ae5__Contact__c, et4ae5__JobId__c  ' +
            'FROM et4ae5__IndividualEmailResult__c  '+
            'WHERE ILI_Tech_MC_GetDataExtention__c = false'; 
        return Database.getQueryLocator(query);
        
    }
    
    
    public void execute(Database.BatchableContext bc, List<et4ae5__IndividualEmailResult__c> EmailList) {
     Map<String, String> inputMap = new Map<String, String>(); 
     Set<Id> EmailIds = new Set<Id>();    
     Map<Id, String> MapEmail = new Map<id, String>(); 
     List<et4ae5__IndividualEmailResult__c> EmailToUpdate =  new List<et4ae5__IndividualEmailResult__c>();
     List<ExternalService.EXTSRV015MARKETINGCLOUD_getDataExtensionRows_OUT_200_items>  ListItems = new List<ExternalService.EXTSRV015MARKETINGCLOUD_getDataExtensionRows_OUT_200_items>();  
     List<String> caseIdStrings = new List<String>();

     
     Flow.Interview.WS025_MC_GetDataFromDataExtentionbyKey myFlow = new Flow.Interview.WS025_MC_GetDataFromDataExtentionbyKey(inputMap);
     myFlow.start();
        
     String responseCode = String.valueOf(myFlow.getVariableValue('ResponseCode'));   
     ListItems = (List<ExternalService.EXTSRV015MARKETINGCLOUD_getDataExtensionRows_OUT_200_items>) myFlow.getVariableValue('responseItemsList'); 
     
        for (ExternalService.EXTSRV015MARKETINGCLOUD_getDataExtensionRows_OUT_200_items it : ListItems) {
                ExternalService.EXTSRV015MARKETINGCLOUD_getDataExtensionRows_OUT_200_items_values v = it.values;

                if (v != null && v.caseid !=null && v.caseid !='') {
                caseIdStrings.add(v.caseid);
                System.debug('ID collecté : ' + v.caseid);
               }
        }

            // 2 : Faire une seule requête SOQL
          Map<Id, Case> caseMap = new Map<Id, Case>(
          [SELECT Id FROM Case WHERE Id IN :caseIdStrings]
            );   
        
    
       if (responseCode != null && responseCode.contains('200') && ListItems != null) {
        for (et4ae5__IndividualEmailResult__c Email :EmailList) {
         for (ExternalService.EXTSRV015MARKETINGCLOUD_getDataExtensionRows_OUT_200_items it: ListItems){
             
             ExternalService.EXTSRV015MARKETINGCLOUD_getDataExtensionRows_OUT_200_items_values v = it.values;
             ExternalService.EXTSRV015MARKETINGCLOUD_getDataExtensionRows_OUT_200_items_keys k = it.keys;
 
             if (String.valueOf(Email.et4ae5__Contact__c) == k.subscriberkey && String.valueOf(Email.et4ae5__JobId__c) == k.jobid) {
                
                 if (v.emailsubject != null) {
                 Email.Objet__c = v.emailsubject;
                     system.debug('Objet__c'+Email.Objet__c);
                 }
                 
                 if (v.webviewurl != null) {
                 Email.Visueldelemail__c = v.webviewurl;  
                      system.debug('Visueldelemail__c'+Email.Visueldelemail__c);
                  }
                 
                if (v.caseid != null && v.caseid != '' && caseMap.containsKey(v.caseid)) {
                Email.Demande_associee__c = caseMap.get(v.caseid).Id;
   
            }
                 Email.ILI_Tech_MC_GetDataExtention__c = true;    
             
         }
        }      
             s += Email.Id + ';' + Email.Objet__c + ';' + Email.Visueldelemail__c + ';' + Email.Demande_associee__c + '\n';
         EmailToUpdate.add(Email);
      }
     }
        List<Database.SaveResult> EmailResults = Database.update(EmailToUpdate, false);
        for (Database.SaveResult sr : EmailResults) {
            if (!sr.isSuccess()) {
                s += sr.getErrors() + '\n';
            }
        } 
          
    }
    public void finish(Database.BatchableContext bc){
        
          if (s != '') {   
            String currentDate = DateTime.now().format('yyyy-MM-dd');            
            ContentVersion errorCv = new ContentVersion();
            errorCv.Title = 'Marketing_Cloud_' + currentDate + '.csv'; 
            errorCv.PathOnClient = 'Marketing_Cloud_' + currentDate + '.csv';
            errorCv.VersionData = Blob.valueOf(s);
            insert errorCv;
        }
    }
    
    
    
}