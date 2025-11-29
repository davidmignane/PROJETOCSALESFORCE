/**
 * @description       : Reprise marque sur Case
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
public class BAT_RepriseDemandeMarque implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{	
    
    public Database.querylocator start(Database.BatchableContext bc){
        
        // Recuperation des demandes idoines
        String query = 'SELECT id, Marque__c ' + 
            'FROM Case ' +  
            'WHERE Marque__c = \'Suez\'';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<Case> caseList){
        
        List<Case> caseToUpdate = new List<Case>();
        for(Case c : caseList){
            if(c.Marque__c == 'Suez'){
                c.Marque__c = 'SUEZ';
                caseToUpdate.add(c);
            }
        }
        
        update caseToUpdate;
    }
    
    public void finish(Database.BatchableContext bc){
    }
}