/**
 * @description       : Batch de reprise des données EF suite à l'envoi B via Bat_PropagationEF
 * @author            : Ariane TANGUY
 * @last modified on  : 
 * @last modified by  : 
**/
global class BAT_SynchroEFParticulier implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    
    global String EFIdListString = '';
    
    global BAT_SynchroEFParticulier() {
    }
    
    global Database.QueryLocator start(Database.BatchableContext bc){
        
        ContentVersion cv = [SELECT id, VersionData 
                             FROM ContentVersion 
                             WHERE PathOnClient = 'EFIdList.csv'];
        EFIdListString = cv.VersionData.toString();
        
        String q = 'SELECT id ' + 
            'FROM EntiteFacturation__c ' + 
            'LIMIT ' + EFIdListString.countMatches('\n');
        return Database.getQueryLocator(q);
    }
    
    global void execute(Database.BatchableContext bc, List<EntiteFacturation__c> efList){
        
        Long start = system.now().getTime();
        String currentId = EFIdListString.left(EFIdListString.indexOf('\n'));
        
        // Get the related EF
        EntiteFacturation__c e = new EntiteFacturation__c(id = currentId.left(18), 
                                                          TECH_SynchroStatus__c = 'A synchroniser', 
                                                          ActeurEntreprise__c = 'P');
        update e;
        EFIdListString = EFIdListString.remove(currentId + '\n');
        
        //while(DateTime.now().getTime() - start < 5000);
    }
    
    global void finish(Database.BatchableContext bc){
    }
}