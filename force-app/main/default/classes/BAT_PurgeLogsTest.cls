/**
 * @author Madicke BALDE
 * @description classe de test de purge des WebServiceLogs
 */
@isTest
private class BAT_PurgeLogsTest {
    private static final String USERNAME = 'suezrcdadminuser@suez.com';
    private static final Integer NOMBRE_JOURS  = Integer.valueOf(SYNC_MDT001_ParametrageSynchro__mdt.getInstance('ProfondeurRetentionWebserviceLogs').Valeur__c);
    private static final Integer BATCH_SIZE=200;
 

    @testSetup
    static void setupData() {
        User execUser = ILI_Cls001_Factoty_TST.createUser ('System Administrator', new Map<String, Object>{'userName'=>USERNAME});
        System.runAs(execUser){
            List<WebServiceLogs__c> oldLogs = new List<WebServiceLogs__c>();
            Integer nbjours = NOMBRE_JOURS+1;
            for (Integer i = 0; i < BATCH_SIZE; i++) {
                oldLogs.add(new WebServiceLogs__c(
                    Name = 'Log ' + i,
                    CreatedDate = System.today().addDays(-nbjours) 
                ));
            }
            for(Integer i=0; i<3; i++){
                oldLogs.add(new WebServiceLogs__c(
                    Name ='LogNew '+ i,
                    CreatedDate = system.today()
                ));
            }
            insert oldLogs;
            }
        }

    @isTest
    static void testBatchExecution() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];
        System.runAs(userTest){
            Test.startTest();
            BAT_PurgeLogs batch = new BAT_PurgeLogs();
            Database.executeBatch(batch,BATCH_SIZE); // Scope de 2 pour simuler plusieurs lots
            Test.stopTest();
            String requete = 'SELECT COUNT() FROM WebServiceLogs__c WHERE CreatedDate < LAST_N_DAYS:'+NOMBRE_JOURS;
            // Vérifier que les logs ont été supprimés
            Assert.areEqual(0, Database.countQuery(requete),'suppéssion des logs de plus de 15 jours');
        }
     
    }

    @isTest
    static void testBatchAlreadyRunning() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];
        System.runAs(userTest){
            Test.startTest();
            Boolean exceptionThrown = false;
            BAT_PurgeLogs batch0 = new BAT_PurgeLogs();
            Database.executeBatch(batch0,BATCH_SIZE); // Scope de 200 pour simuler plusieurs lot
            try {
            BAT_PurgeLogs batch = new BAT_PurgeLogs();
            batch.start(null); // Appel direct à start pour tester l'exception
            } catch (Exception e) {
            exceptionThrown = true;
            }
            Test.stopTest();

            System.assertEquals(true, exceptionThrown, 'L’exception aurait dû être levée si un batch est déjà en cours.');
        }
       
    }
}