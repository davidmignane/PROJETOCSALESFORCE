/**
* @description       : 
* @author            : Siwar ben hamida
* @group             : 
* @last modified on  : 03-27-2025
* @last modified by  : siwar ben hamida
*
**/
public with sharing class Bat_RepriseIdActeurOdyCompte implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    
     Public Map<Id,EntiteFacturation__c > MapLastEF ;
     Public List<Account> ListAccountToUpdate; 
     public Set<Id> accountIds;
    
    // EXECUTION : 
    // Bat_RepriseIdActeurOdyCompte batchJob = new Bat_RepriseIdActeurOdyCompte();
    // Database.executeBatch(batchJob);
    
    public Bat_RepriseIdActeurOdyCompte(){
      
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        String query = 'SELECT Id, ODY_Acteur_ID__c FROM Account ' +
                       'WHERE RecordType.DeveloperName = \'EntrepriseCollectivite\' ' +
                       'AND ODY_Acteur_ID__c = null';
        return Database.getQueryLocator(query);
    }
   
    public void execute(Database.BatchableContext bc, List<Account> accountList) {
        
        Map<Id,EntiteFacturation__c > MapLastEF = new Map<Id,EntiteFacturation__c >();
        List<Account> ListAccountToUpdate = new List<Account>();
        Set<Id> accountIds = new Set<Id>();
        
        for (Account acc : accountList) {
            accountIds.add(acc.Id);
        }
        
        
        List<EntiteFacturation__c> EFList = [
            SELECT Id, ODYActeurID__c, LastModifiedDate, CompteClient__c 
            FROM EntiteFacturation__c 
            WHERE CompteClient__c IN :accountIds
            ORDER BY LastModifiedDate DESC
        ];
        
        
        
        for (EntiteFacturation__c EF : EFList) {
            
             if( !MapLastEF.containsKey(EF.CompteClient__c)){
                MapLastEF.put(EF.CompteClient__c,EF);
                
              }
            
        }
        
         for(Account  ACC: accountList){
             if ( MapLastEF.containsKey(ACC.id)){
                ACC.ODY_Acteur_ID__c = MapLastEF.get(ACC.id).ODYActeurID__c;
                ListAccountToUpdate.add(ACC);
             
             }
         }            
        
        
        
        List<Database.SaveResult> srList = Database.update(ListAccountToUpdate, false);
        
    }
    
    
    
    
    
    public void finish(Database.BatchableContext bc){
        
    }
}