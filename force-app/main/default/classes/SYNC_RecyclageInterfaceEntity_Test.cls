@isTest
public with sharing class SYNC_RecyclageInterfaceEntity_Test {
   
    @TestSetup
    static void makeData(){
        List<ActeurInterface__c> acteurList = new List<ActeurInterface__c>();
        List<ActeurInterface__c> compteList = new List<ActeurInterface__c>();
        
        List<Account> accList = TestDataFactory.createAccount(10);
        insert accList;

        for (Account acc : accList) {
            ActeurInterface__c actInter = new ActeurInterface__c();
            actInter.Compte__c = acc.Id;
            actInter.StatutFluxActeurODY__c = 'ERREUR';
            actInter.DateImport__c = System.now().addDays(-5);
            actInter.TentativeImport__c = 0;
            acteurList.add(actInter);
        }
        insert acteurList;

        for (ActeurInterface__c ai : acteurList) {
            Test.setCreatedDate(ai.Id, System.now());
        }
    }
    
    @isTest
    static void scheduleEntityInterfaceKO(){
        
        Test.startTest();
            String cron = '0 05 * * * ?';

            //SCHEDULE
            try {
                SYNC_RecyclageInterfaceEntity.scheduleJob('ActeurInterface',cron);
            } catch (InterfaceRecyclageAnomalies.ScheduleBatchException e) {
                System.debug(e.getMessage());
            }

            //ASSERTIONS
            List<CronTrigger> scheduledJob = [SELECT Id, CronJobDetailId,CronJobDetail.Name, NextFireTime, StartTime, EndTime, CronExpression FROM CronTrigger WHERE CronJobDetail.Name LIKE 'ActeurInterface%'];
            System.assert(true, scheduledJob.size() == 0 );
            //System.debug(scheduledJob);
        Test.stopTest();
        
    }

    @isTest
    static void scheduleActeurInterface(){
        
        Test.startTest();
            String cron = '0 0 * * * ?';

            //SCHEDULE
            SYNC_RecyclageInterfaceEntity.scheduleJob('ActeurInterface__c',cron);

         
            //ASSERTIONS
            List<CronTrigger> scheduledJob = [SELECT Id, CronJobDetailId,CronJobDetail.Name, NextFireTime, StartTime, EndTime, CronExpression FROM CronTrigger WHERE CronJobDetail.Name LIKE '%ActeurInterface%'];
            System.assert(true, scheduledJob[0].Id != null);
            //System.debug(scheduledJob);
        Test.stopTest();
        
    }

    @isTest
    static void scheduleDossierInterface(){
        
        Test.startTest();
            String cron = '0 0 * * * ?';

            SYNC_RecyclageInterfaceEntity.scheduleJob('DossierInterface__c',cron);
            List<CronTrigger> scheduledJob = [SELECT Id, CronJobDetailId,CronJobDetail.Name, NextFireTime, StartTime, EndTime, CronExpression FROM CronTrigger WHERE CronJobDetail.Name LIKE '%DossierInterface%'];
            System.assert(true, scheduledJob[0].Id != null);
        Test.stopTest();
        
    }
}