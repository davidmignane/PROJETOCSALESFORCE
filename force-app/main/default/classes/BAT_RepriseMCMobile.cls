/**
 * @description       : Reprise des contacts pour renseigner le nouveau champ MC_MobilePhone
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
public class BAT_RepriseMCMobile implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    
    // Database.executeBatch(new BAT_RepriseMCMobile());
    
    public Database.querylocator start(Database.BatchableContext bc){
        
        // Recuperation des demandes idoines
        String query = 'SELECT id, MobilePhone, MC_MobilePhone__c ' + 
            'FROM Contact ' + 
            'WHERE MobilePhone != NULL ';
        query += Test.isRunningTest() ? '' : 'AND MC_MobilePhone__c = NULL';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<Contact> contactList){
        
        for(Contact c : contactList){
            c.MC_MobilePhone__c = '33' + c.MobilePhone.right(9);
        }
        update contactList;
    }
    
    public void finish(Database.BatchableContext bc){
    }
}