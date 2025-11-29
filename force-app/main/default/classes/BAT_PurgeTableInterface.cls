/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             :  
 * @last modified on  : 07-12-2023
 * @last modified by  : David Mignane Diop
 * 
 * TSJ : 2023-08-10 : "disconnection from StatsCalculationStatus__c, use querylocator for large volumes"
**/
public with sharing class BAT_PurgeTableInterface implements Database.Batchable<sObject> {
    public String entity ; 
    public static final String DATEFORMAT =  'yyyy-MM-dd\' \'HH:mm:ss';
    public Date dateLimit;
    public List<StatsCalculationStatus__c> calculationList;
    public BAT_PurgeTableInterface( String entity) {
        this.entity = entity ;
    }
    public Database.querylocator start(Database.BatchableContext bc){
        String query ;
        SYNC_MDT001_ParametrageSynchro__mdt profondeurRetention = [SELECT QualifiedApiName,Valeur__c FROM SYNC_MDT001_ParametrageSynchro__mdt where QualifiedApiName ='ProfondeurRetention'  LIMIT 1];
        String profondeur = System.now().addDays( -Integer.valueOf(profondeurRetention.Valeur__c)).formatGmt(DATEFORMAT);
        Date dateProfondeur = date.valueOf(profondeur);
        System.debug('dateProfondeur'+date.valueOf(profondeur));

        if (entity!='INTFLOG'){
            String entityLower = entity.toLowercase();
        	String entityChange =  entityLower.substring(0,1).toUpperCase() + entityLower.substring(1,entityLower.length());
        	String entityName = entityChange+'Interface__c';
        	System.debug('entityName'+entityName);
			query =  'SELECT Id,TentativeImport__c, StatutAck__c, MsgErreur__c, DateAck__c, CreatedDate, LastModifiedDate FROM '+entityName+' WHERE DAY_ONLY(DateAck__c) <= :dateProfondeur';
        }
        else{
			query =  'SELECT Id,Objet__c,CreatedDate FROM  IntegrationLogs__c  WHERE DAY_ONLY(CreatedDate) <= :dateProfondeur';
        }
        
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<sObject> recordsToDel){
        System.debug('recordsToDel:'+recordsToDel);
        delete recordsToDel;
    }
    public void finish(Database.BatchableContext bc){
        System.debug('##### BATCH DONE EXECUTING #####');
    }
}