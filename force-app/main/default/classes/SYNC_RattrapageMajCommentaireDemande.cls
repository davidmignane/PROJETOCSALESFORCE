public class SYNC_RattrapageMajCommentaireDemande implements Schedulable{
public Integer maxProcessedMajClient ;
    public void execute(SchedulableContext sc){
        List<SYNC_MDT001_ParametrageSynchro__mdt> metas = [SELECT QualifiedApiName,Valeur__c FROM SYNC_MDT001_ParametrageSynchro__mdt where QualifiedApiName = 'maxProcessedMajClient'];
        for (SYNC_MDT001_ParametrageSynchro__mdt meta : metas) {
            if (metas.size() > 0) {
                System.debug('ApiNAme++++++ '+meta.QualifiedApiName);
                maxProcessedMajClient =  Integer.valueOf(meta.Valeur__c);
            }
    	}
        
        BAT_RattrapageMajCommentaireDemande247 bPro = new BAT_RattrapageMajCommentaireDemande247();
        Database.executeBatch(bPro,maxProcessedMajClient);
    }
}