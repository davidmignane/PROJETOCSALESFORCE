/**
 * @description       : Batch creation de dossier
 * @author            : AMARA DIABATE
 * @group             : 
 * @last modified on  : 09-02-2025
 * @last modified by  : Ariane TANGUY
**/
public with sharing class SYNC_PropagationEF implements Schedulable{
    
    public void execute(SchedulableContext sc){
        
        // Get next scheduled time
        DateTime now  = DateTime.now();
        DateTime nextRunTime = now.addMinutes(5);
        
        String cronString = '' + nextRunTime.second() + ' ' + nextRunTime.minute() + ' ' + 
            nextRunTime.hour() + ' ' + nextRunTime.day() + ' ' + 
            nextRunTime.month() + ' ? ' + nextRunTime.year(); 
        
        System.schedule('Synchronisation des entités de facturation vers Odyssee' + '-' + now.format(), cronString, new SYNC_PropagationEF());
        
        List<SYNC_MDT001_ParametrageSynchro__mdt> metas = [SELECT Valeur__c 
                                                           FROM SYNC_MDT001_ParametrageSynchro__mdt 
                                                           WHERE QualifiedApiName = 'maxProcessedMajClient'];
        Integer maxProcessedMajClient = 20;
        if(metas.size() > 0){
            maxProcessedMajClient = Integer.valueOf(metas[0].Valeur__c);
        }
        
        // Abort the current job
        Id jobId = sc.getTriggerId();
        System.abortJob(jobId);
        
        // Launch the propagation
        BAT_PropagationEF bPro = new BAT_PropagationEF();
        Database.executeBatch(bPro, maxProcessedMajClient);
    }
    
// Méthode à appeler une seule fois pour planifier les jobs
    public static void scheduleEvery20Minutes() {
        List<Integer> minutes = new List<Integer>{0, 20, 40};

        for (Integer m : minutes) {
            String cronExp = '0 ' + m + ' * * * ?';
            String jobName = 'SYNC_PropagationEF_' + m;
            System.schedule(jobName, cronExp, new SYNC_PropagationEF());
        }
    }
}