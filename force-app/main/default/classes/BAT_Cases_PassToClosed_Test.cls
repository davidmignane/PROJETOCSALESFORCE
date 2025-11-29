/**
 * @description       : 
 * @author            : Imen Jaouadi
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
private class BAT_Cases_PassToClosed_Test {

    @testSetup
    static void setupTestData() {
  

        // Create test Cases
        String recordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'Demande_Assainissement'].id;
        List<Case> testCases = new List<Case>();
        Case c1=new Case(Status = 'En cours', RecordTypeId=recordTypeId);
        Case c2=new Case(Status = 'En cours', RecordTypeId=recordTypeId);
        testCases.add(c1); testCases.add(c2); 
        insert testCases;
    }

    @isTest
    static void testBatchExecution() {
        Test.startTest();
        
        BAT_Cases_PassToClosed batchInstance = new BAT_Cases_PassToClosed();
        Database.executeBatch(batchInstance);
        
        Test.stopTest();
        

        // Validate case status update
        List<Case> updatedCases = [SELECT Id, Status FROM Case];
        for (Case cas : updatedCases) {
            System.assertEquals('Clôturée Traitée Restituée', cas.Status, 'Case status should be updated');
        }
    }
}