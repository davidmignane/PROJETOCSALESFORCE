/**
 * @description       : 
 * @author            : Imen JAOUADI
 * @group             : 
 * @last modified on  : 22/01/25
 * @last modified by  : Imen JAOUADI
**/

//Execution:
// BAT_EFrecordType batch = new BAT_EFrecordType();
// Database.executeBatch(batch);

public without sharing class BAT_EFrecordType implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{

    public String recordTypeId_PM ;
    public String recordTypeId_PP ;

    public BAT_EFrecordType(){
        recordTypeId_PP = [SELECT id FROM RecordType WHERE DeveloperName = 'EntiteFacturationPP' LIMIT 1].id;
        recordTypeId_PM = [SELECT id FROM RecordType WHERE DeveloperName = 'EntiteFacturationPM' LIMIT 1].id;
    }

    public Database.querylocator start(Database.BatchableContext bc){
        
        String listEF = 'select ActeurEntreprise__c, RecordTypeId from EntiteFacturation__c WHERE RecordTypeId = null ';
        if(Test.isRunningTest()){
            listEF='select ActeurEntreprise__c, RecordTypeId from EntiteFacturation__c';
        }
        return Database.getQueryLocator(listEF);
    }

    public void execute(Database.BatchableContext bc, List<EntiteFacturation__c> listEF){

        for (EntiteFacturation__c ef : listEF) {
            if ( ef.ActeurEntreprise__c == 'B' ) {
                ef.RecordTypeId= recordTypeId_PM;
            } 
            else if ( ef.ActeurEntreprise__c == 'P' ) {
                ef.RecordTypeId= recordTypeId_PP;
            } 
        }
        update listEF;
    }

    public void finish(Database.BatchableContext bc){
      
    }
}