/**
* @description       : 
* @author            : Ariane TANGUY
* @group             :
* @last modified on  : 
* @last modified by  : 
**/
public with sharing class BAT_RemediationTypologie implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts {
    
    // BAT_RemediationTypologie b = new BAT_RemediationTypologie();
    // Database.executeBatch(b);
    
    public Database.querylocator start(Database.BatchableContext bc){
        
        String query = 'SELECT id, Nature__c, ReclamationFPEE__c, ' +
            'TypologieDemande__r.NatureDemande__c, ' +
            'TypologieDemande__r.ReclamationFPEE__c ' +
            'FROM Case ' +
            'WHERE Nature__c = \'Demande\' ';
        query += Test.isRunningTest() ? '': 'AND TypologieDemande__c IN (\'a0VSm000001aAWRMA2\',' +
            '\'a0VSm000001aAWgMAM\',' +
            '\'a0VSm000001aAWhMAM\',' +
            '\'a0VSm000001aAWiMAM\',' +
            '\'a0VSm000001aAWjMAM\',' +
            '\'a0VSm000001aAWxMAM\',' +
            '\'a0VSm000001aAWzMAM\',' +
            '\'a0VSm000001aAX0MAM\',' +
            '\'a0VSm000001aAX1MAM\',' +
            '\'a0VSm000001aAXEMA2\',' +
            '\'a0VSm000001aAXFMA2\',' +
            '\'a0VSm000001aAXGMA2\') ';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<Case> caseList){
        
        List<Case> caseToUpdate = new List<Case>();
        for(Case c : caseList){
            if(c.TypologieDemande__r.NatureDemande__c != c.Nature__c){
                c.Nature__c = c.TypologieDemande__r.NatureDemande__c;
                c.ReclamationFPEE__c = c.TypologieDemande__r.ReclamationFPEE__c;
                caseToUpdate.add(c);
            }
        }
        if(caseToUpdate.size() > 0){
            update caseToUpdate;
        }
    }
    
    public void finish(Database.BatchableContext bc){
        System.debug('##### BATCH DONE EXECUTING #####');
    }
}