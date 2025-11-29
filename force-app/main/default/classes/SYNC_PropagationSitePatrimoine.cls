/**
 * @description       : 
 * @author            : David DIOP
 * @group             : 
 * @last modified on  : 07-12-2024
 * @last modified by  : David DIOP
**/
public  class SYNC_PropagationSitePatrimoine implements Schedulable{
    
    public Integer maxProcessedMajSite;
    
    public void execute(SchedulableContext sc){
        
        List<SYNC_MDT001_ParametrageSynchro__mdt> metas = [SELECT QualifiedApiName,Valeur__c 
                                                           FROM SYNC_MDT001_ParametrageSynchro__mdt 
                                                           WHERE QualifiedApiName = 'maxProcessedMajClient'];
        for (SYNC_MDT001_ParametrageSynchro__mdt meta : metas) {
            if (metas.size() > 0) {
                System.debug('ApiNAme++++++ '+meta.QualifiedApiName);
                maxProcessedMajSite =  Integer.valueOf(meta.Valeur__c);
            }
    	}
        
        BAT_PropagationSitePatrimoine bPro = new BAT_PropagationSitePatrimoine();
            Database.executeBatch(bPro,maxProcessedMajSite);
    }
}