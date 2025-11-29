@isTest
public class SCH_SynchroMarketingCloud_TST {
    
     @isTest
    public static void Test_getDataFromExtention() {        
        String cronExpression = '0 0 0 1 1 ? *'; 
        Test.startTest();
        system.schedule('test schedule',cronExpression ,new SCH_SynchroMarketingCloud());
        Test.stopTest();
    }
}