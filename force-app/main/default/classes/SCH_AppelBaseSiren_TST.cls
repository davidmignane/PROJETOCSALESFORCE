@isTest
public class SCH_AppelBaseSiren_TST {

    @isTest
    public static void testSCH_AppelBaseSiren() {        
        String cronExpression = '0 0 0 1 1 ? *'; 
        Test.startTest();
        system.schedule('test schedule',cronExpression ,new SCH_AppelBaseSiren());
        Test.stopTest();
    }
}