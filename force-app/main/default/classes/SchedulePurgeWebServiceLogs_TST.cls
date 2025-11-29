/**
 * @description classe de test pour tester la planification du batch
 * @author Madicke BALDE
 */
@isTest
private class SchedulePurgeWebServiceLogs_TST {
    @testSetup
    static void setupData() {
             List<WebServiceLogs__c> oldLogs = new List<WebServiceLogs__c>();
              for (Integer i = 0; i < 500; i++) {
                    oldLogs.add(
                        new WebServiceLogs__c(
                            Name = 'Log ' + i,
                            CreatedDate = System.today().addDays(-15) // plus de 7 jours
                    ));
                }
            for(Integer i=0; i<3; i++){
                oldLogs.add(
                    new WebServiceLogs__c(
                        Name ='LogNew '+ i,
                        CreatedDate = system.today()
                ));
            }
           insert oldLogs;
    }
    @isTest
    static void testExecute(){
        String cronExp = '0 0 0 * * ?'; // Tous les jours à 00h00
        String jobName = 'Daily_PurgeWebServiceLogs';
        Test.startTest();
        String scheduledJobId =System.schedule(
             jobName,
             cronExp,
             new SchedulePurgeWebServiceLogs_Cls());
        Test.stopTest();
        CronTrigger checkCronTrigger = [
            SELECT CronExpression, timesTriggered, nextFireTime
            FROM CronTrigger
            WHERE Id = :scheduledJobId
            LIMIT 1
        ];
        Assert.areEqual(
            cronExp,
            checkCronTrigger.cronExpression,
            'These two cron statempents should ne equal'
        );
    }

}