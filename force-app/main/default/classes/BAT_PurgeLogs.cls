/**
     * @author Madicke BALDE
     * @description suppréssion des logs des flux   dont la date de création (CreatedDate) est antérieure aux 15 derniers jours.
     */
     
   
    public with sharing class BAT_PurgeLogs implements Database.Batchable<sObject> {
        
  
        public Database.querylocator start(Database.BatchableContext ctx){
           SYNC_MDT001_ParametrageSynchro__mdt parametrageSynchro  = SYNC_MDT001_ParametrageSynchro__mdt.getInstance('ProfondeurRetentionWebserviceLogs');
            String currentClassName='BAT_PurgeLogs';
            Id batchJobClassId = [
                SELECT Id 
                FROM ApexClass
                WHERE Name =: currentClassName 
                LIMIT 1 
            ]
            .Id;
            List<AsyncApexJob> runningJobs =[
                SELECT Status, CreatedDate
                FROM AsyncApexJob
                WHERE
                   ApexClassId =: batchJobClassId
                   AND (Status ='Processing' or Status= 'Queued')
                   AND CreatedDate >= : System.now().addHours(-24)
                   ORDER BY CreatedDate DESC
            ];
            if(!runningJobs.isEmpty()){
                throw new BatchExecutionException(
                 currentClassName + '  est déjà en cours d\'exécution ou en attente. Replanification du travail.'
                );
            }
            String query = 'SELECT CreatedDate FROM WebServiceLogs__c WHERE CreatedDate < LAST_N_DAYS: ' + Integer.valueOf((parametrageSynchro.Valeur__c));
            return Database.getQueryLocator(query);
        }

        public void execute(
                Database.BatchableContext ctx, 
                List<sObject> recordsToDel
            ){
            Database.DeleteResult[] result=  Database.delete(recordsToDel,false);
        }

        public void finish(Database.BatchableContext ctx){}
        private class BatchExecutionException extends Exception{}
}