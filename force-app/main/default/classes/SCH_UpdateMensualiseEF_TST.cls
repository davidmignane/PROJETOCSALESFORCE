@isTest
public class SCH_UpdateMensualiseEF_TST {
    
     @isTest
    public static void Test_UpdateMensualiseEF() {        
        String cronExpression = '0 0 0 1 1 ? *'; 
        Test.startTest();
        system.schedule('test schedule',cronExpression ,new SCH_UpdateMensualiseEF());
        Test.stopTest();
    }
}