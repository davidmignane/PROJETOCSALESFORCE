/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 12-11-2024
 * @last modified by  : David mignane DIOP 
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   12-11-2024   david.diop.ext@suez.com   Initial Version
**/
public with sharing class BAT_MajCommentaireDemande implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    public Database.querylocator start(Database.BatchableContext bc){
        String query = 'SELECT id,Description,CommentaireInterne__c '+
            ' FROM Case ' ;
        return Database.getQueryLocator(query);
    }
    public void execute(Database.BatchableContext bc, List<Case> caseList){
        List<Case> cases =  new List<Case>();
        for(Case c:caseList){
            if(String.isNotBlank(c.Description) && String.isBlank(c.CommentaireInterne__c)){
            c.CommentaireInterne__c = c.Description;
            cases.add(c);
        }
        }

        Database.update(cases);
    }
    public void finish(Database.BatchableContext bc){
        System.debug('##### BATCH DONE EXECUTING #####');
    }
}