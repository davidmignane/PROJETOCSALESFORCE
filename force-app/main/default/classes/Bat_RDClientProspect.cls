/**
* @description       : 
* @author            : Siwar ben hamida
* @group             : 
* @last modified on  : 05-14-2025
* @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
*01/10/2025 - SBH - 387164 - Reprise des données pour les comptes avec ef propsect et compte sans EF 
**/
public with sharing class Bat_RDClientProspect implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    
   
    public String s;
    
    // Excution
    // Bat_RDClientProspect b = new Bat_RDClientProspect();
    // Database.executeBatch(b, 10);
    
    public Bat_RDClientProspect(){
        s = '';
    }
    
    
    public Database.querylocator start(Database.BatchableContext bc){
        
        String query = 'SELECT Id, Client_Prospect__c FROM Account WHERE Client_Prospect__c =\'Sans EF\' and NombreEntiteFacturation__c != 0';
        
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<Account> ACCList) {
        
        Map<Id, List<EntiteFacturation__c>> MapAccEFlist= new  Map<Id, List<EntiteFacturation__c>>();
        Set<Id> accountIds = new Set<Id>();
        List<Account> accountsToUpdate = new List<Account>();
        
        for (Account Acc :ACCList) {
            
            accountIds.add(Acc.id);
        }
        
        List<EntiteFacturation__c> EFlist = [SELECT Id, CompteClient__c, Client_Prospect__c FROM EntiteFacturation__c WHERE CompteClient__c IN :accountIds];
    
        for(EntiteFacturation__c EF:EFlist){
            
            if (!MapAccEFlist.containsKey(EF.CompteClient__c)) {
                
                MapAccEFlist.put(EF.CompteClient__c,new List<EntiteFacturation__c>());
            }
            
            MapAccEFlist.get(EF.CompteClient__c).add(EF);
                
        }
        system.debug ('MapAccEFlist'+MapAccEFlist);
        
        
        for (Account Acc :ACCList) {
            
            List<EntiteFacturation__c> RelatedEf = MapAccEFlist.get(Acc.id);
            Set<String> Status = new Set<String>();
            
            if (RelatedEf != null && !RelatedEf.isEmpty()) {
                
                for(EntiteFacturation__c EF:RelatedEf ){
                    
                    if (String.isNotBlank(EF.Client_Prospect__c)) {
                        Status.add(EF.Client_Prospect__c);
                    }
                } 
                
                system.debug ('Status'+Status);
                if(status.contains('Client Actif')){
                    
                    Acc.Client_Prospect__c ='Client Actif'; 
                    
                } else if (status.contains('Prospect')) {
                    
                    Acc.Client_Prospect__c ='Prospect'; 
                    
                } else if(status.contains('Client Inactif') || status.contains('Client réactivé') ){
                    
                    Acc.Client_Prospect__c ='Client Inactif'; 
                    
                } else {
                    
                    Acc.Client_Prospect__c =''; 
                    
                }
                
                
            } else {
                Acc.Client_Prospect__c ='Sans EF';      
            }
            
            accountsToUpdate.add(Acc);
        }
        
        
        List<Database.SaveResult> srList = database.update(accountsToUpdate, false);
        
        
        for (Integer i = 0; i < srList.size(); i++) {
    Database.SaveResult sr = srList[i];
    if (!sr.isSuccess()) {
        Account acc = accountsToUpdate[i];
        for (Database.Error err : sr.getErrors()) {
            s += 'AccountId: ' + acc.Id + ' - Error: ' + err.getMessage() + '\n';
        }
    }
}        
        
    }
    
    
    public void finish(Database.BatchableContext bc){
        
        if(s != ''){
            String name = 'ErrRD.csv';
            ContentVersion errorCv = new ContentVersion();
            errorCv.Title = name; 
            errorCv.PathOnClient = name;
            errorCv.VersionData = Blob.valueOf(s);
            insert errorCv;
        }
        
    }
}