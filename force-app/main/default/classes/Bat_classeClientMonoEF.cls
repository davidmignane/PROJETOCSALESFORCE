/**
 * @description       : 
 * @author            : Siwar ben hamida
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
public with sharing class Bat_classeClientMonoEF  implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    
    // EXECUTION : 
    // Bat_classeClientMonoEF b = new Bat_classeClientMonoEF();
    // Database.executeBatch(b, 10);
    public List<Id> conflictingAccounts;
    public List<String> ListOfIdAccount;
    public Map<Id, List<EntiteFacturation__c>> accountToEFsMap;
    public List<Account> accountsToUpdate;
    
    public String s;
    
    public Bat_classeClientMonoEF(){
        conflictingAccounts = new List<Id>();
        s = '';
    }
    
    public Database.querylocator start(Database.BatchableContext bc){
        
        
        
       
        
        String listAccount = 'SELECT Id, ClasseClient__c'+
                       ' FROM Account';
      


       
        
        return Database.getQueryLocator(listAccount);
    }

    public void execute(Database.BatchableContext bc, List<Account> accountList){
        Set<Id> accountIds = new Set<Id>();
        accountToEFsMap = new Map<Id, List<EntiteFacturation__c>>();      
      //List<Id> conflictingAccounts = new List<Id>();
      List<Account> accountsToUpdate = new List<Account>();
     for (Account acc : accountList) {
             accountIds.add(acc.Id);
        }
       List<EntiteFacturation__c> listEF =  [SELECT Id, CompteClient__c, ClasseClient__c FROM EntiteFacturation__c WHERE CompteClient__c IN :accountIds];

      for (EntiteFacturation__c ef : listEF) {
          if (!accountToEFsMap.containsKey(ef.CompteClient__c)) {
                   accountToEFsMap.put(ef.CompteClient__c, new List<EntiteFacturation__c>());
              }
           accountToEFsMap.get(ef.CompteClient__c).add(ef);
                  }
        
        //system.debug('accountToEFsMap'+accountToEFsMap);
      //system.debug('accountList'+accountList);
        
      for (Account acc : accountList) {
          system.debug('accountToEFsMap'+accountToEFsMap);
            if (accountToEFsMap == null) {
              accountToEFsMap = new Map<Id, List<EntiteFacturation__c>>();
             }
          if (accountToEFsMap != null && accountToEFsMap.containsKey(acc.Id)) {
              
         
              
               List<EntiteFacturation__c> relatedEFs = accountToEFsMap.get(acc.Id);
              
               system.debug('relatedEFsTST'+relatedEFs);
              
              if (relatedEFs == null || relatedEFs.isEmpty()) {
                continue;
           }
     
          
     Set<String> uniqueClasses = new Set<String>();
          
     for (EntiteFacturation__c ef : relatedEFs) {
         uniqueClasses.add(ef.ClasseClient__c);
        
            }
          
    system.debug('uniqueClasses'+uniqueClasses);
          
     if (uniqueClasses.size() == 1) {
     
        acc.ClasseClient__c = uniqueClasses.contains(null) ? null : uniqueClasses.iterator().next();
        accountsToUpdate.add(acc);
         
         system.debug('accountsToUpdate : '+accountsToUpdate);
         
       } else {
        conflictingAccounts.add(acc.Id);
        system.debug('conflictingAccounts : '+conflictingAccounts);
           
              }
                  }
      }
    
        List<Database.SaveResult> srList = database.update(accountsToUpdate, false);
    
        
        for(Database.SaveResult sr : srList){
            if(!sr.isSuccess()){
                s+=sr.getErrors() + '\n';
                system.debug('-- ' + sr);
            }
        }
         
         }
        
        
         
    public void finish(Database.BatchableContext bc){
        if (!conflictingAccounts.isEmpty()) {
            String csvContent = 'Conflicting Account IDs\n';
            for (Id accId : conflictingAccounts) {
                csvContent += accId + '\n';
            }
            
            ContentVersion errorCv = new ContentVersion();
            errorCv.Title = 'ConflictingAccounts.csv';
            errorCv.PathOnClient = 'ConflictingAccounts.csv';
            errorCv.VersionData = Blob.valueOf(csvContent);
            insert errorCv;
        }
     if(s != ''){
            String name = 'ErrClasseClient.csv';
            ContentVersion errorCv = new ContentVersion();
            errorCv.Title = name; 
            errorCv.PathOnClient = name;
            errorCv.VersionData = Blob.valueOf(s);
            insert errorCv;
        }
    }
}