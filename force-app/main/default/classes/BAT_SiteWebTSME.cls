/**
 * @description       : 
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
public with sharing class BAT_SiteWebTSME implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    
    // EXECUTION : 
    // BAT_SiteWebTSME b = new BAT_SiteWebTSME();
    // Database.executeBatch(b);
    
    public Database.querylocator start(Database.BatchableContext bc){
        
        // Query the whole thing
        String query = 'SELECT id, Site_Web_TSME__c, Site_Web_TSME_texte__c ' + 
            ' FROM Case ' + 
            ' WHERE Site_Web_TSME_texte__c != NULL ';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<Case> caseList){
        
        // Loop through all the cases
        for(Case c : caseList){
            c.Site_Web_TSME__c = c.Site_Web_TSME_texte__c;
        }
        update caseList;
    }
    
    public void finish(Database.BatchableContext bc){
    }
}