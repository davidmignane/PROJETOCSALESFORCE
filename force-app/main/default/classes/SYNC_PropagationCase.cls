/**
 * @description       : Batch creation de dossier
 * @author            : AMARA DIABATE
 * @group             : 
 * @last modified on  : 19-03-2024
 * @last modified by  : AMARA DIABATE
**/
public with sharing class SYNC_PropagationCase implements Schedulable{
	public Integer maxProcessedMajClient ;
    public void execute(SchedulableContext sc){
        List<SYNC_MDT001_ParametrageSynchro__mdt> metas = [SELECT QualifiedApiName,Valeur__c FROM SYNC_MDT001_ParametrageSynchro__mdt where QualifiedApiName = 'maxProcessedMajClient'];
        for (SYNC_MDT001_ParametrageSynchro__mdt meta : metas) {
            if (metas.size() > 0) {
                System.debug('ApiNAme++++++ '+meta.QualifiedApiName);
                maxProcessedMajClient =  Integer.valueOf(meta.Valeur__c);
            }
    	}
        
        BAT_PropagationCase bPro = new BAT_PropagationCase();
            Database.executeBatch(bPro,maxProcessedMajClient);
    }
}