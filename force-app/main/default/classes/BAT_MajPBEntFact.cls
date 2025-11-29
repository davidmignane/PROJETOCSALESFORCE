/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 12-10-2024
 * @last modified by  : David mignane DIOP 
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   12-10-2024   david.diop.ext@suez.com   Initial Version
**/
public with sharing class BAT_MajPBEntFact implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    public Database.querylocator start(Database.BatchableContext bc){
        String query = 'SELECT id,Pointbalance__c '+
            ' FROM EntiteFacturation__c ' +
            ' WHERE Pointbalance__c = NULL ' ;
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<EntiteFacturation__c> efList){
        Set<String> efIds = new Set<String>();
        for(EntiteFacturation__c ef : efList){
            efIds.add(ef.id);
        }
        Map<Id,Asset> entiteToFirstAssetMap = new Map<Id,Asset>();
        for(Asset a : [SELECT id,EntiteFacturation__c,PointBalance__c FROM Asset WHERE EntiteFacturation__c IN:efIds  ORDER BY EntiteFacturation__c, CreatedDate DESC]){
            if(!entiteToFirstAssetMap.containsKey(a.EntiteFacturation__c)){
                entiteToFirstAssetMap.put(a.EntiteFacturation__c,a);
            }
        }
        List<EntiteFacturation__c> efToUpdateList = new List<EntiteFacturation__c>();
        for(EntiteFacturation__c EF:efList){
            if(entiteToFirstAssetMap.containsKey(EF.id)){
                EF.PointBalance__c = entiteToFirstAssetMap.get(EF.id).PointBalance__c;
                efToUpdateList.add(EF);
            }
    }
    if(!efToUpdateList.isEmpty()){
        Database.update(efToUpdateList);
    }
}
    public void finish(Database.BatchableContext bc){
        System.debug('##### BATCH DONE EXECUTING #####');
    }
}