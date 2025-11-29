@isTest
public with sharing class InterfaceRecyclageAnomalies_Test {
    @IsTest
    static void throwScheduleBatchException(){
        
        Test.startTest();
            try {
                throw new InterfaceRecyclageAnomalies.ScheduleBatchException();
            } catch (Exception ex) {
                System.assertEquals(ex.getMessage(), 'SObject not found, make sure you have correct spelling.','');
                System.assert(ex.getCause() !=null,'');
            }
        Test.stopTest();
        
    }
    @IsTest
    static void throwInitBatchException(){
        
        Test.startTest();
            try {
                throw new InterfaceRecyclageAnomalies.InitBatchException();
            } catch (Exception e) {
                System.assertEquals(e.getMessage(), 'Field not found in Sobject, make sure you created it.','');
                System.assert(e.getCause() != null,'');

            }
        Test.stopTest();
        
    }
}