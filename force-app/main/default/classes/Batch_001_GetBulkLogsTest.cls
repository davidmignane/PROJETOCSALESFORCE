// ========================================================================================================
// * Organisation  :  Iliade
// * File Name    :  Batch_001_GetBulkLogsTest.cls
// * Description  : Test class for Batch_001_BulkRESTAPI
// * Source    :  
// * Date      :  17/11/2022
// * Test Class :   
// * Author    :  Thierry LAM
// ========================================================================================================
@isTest
private with sharing class Batch_001_GetBulkLogsTest {
    @isTest
    static void GetJobInfoSuccessFailedTest() {
        Id idLog = getFakeId(ContentWorkspace.SObjectType);
        Batch_001_GetBulkLogs.idLogLibraryMock= idLog;
        Test.startTest();
        List<IntegrationLogs__c> CurIntLogLst = CreateIntegrationLogs();
        insert CurIntLogLst;
        Test.setMock(System.HttpCalloutMock.class, new Batch_001_GetBulkLogsMock.GetBulkRestAPIJobInfoSuccessFailedMock());
        Batch_001_GetBulkLogs  batch = new Batch_001_GetBulkLogs();
        Database.executeBatch(batch);
        Test.stopTest();
    }
    @isTest
    static void GetJobInfoFailedTest() {
          Id idLog =getFakeId(ContentWorkspace.SObjectType);
        Batch_001_GetBulkLogs.idLogLibraryMock= idLog;
        Test.startTest();
        List<IntegrationLogs__c> CurIntLogLst = CreateIntegrationLogs();
        insert CurIntLogLst;
         Test.setMock(System.HttpCalloutMock.class, new Batch_001_GetBulkLogsMock.GetBulkRestAPIJobInfoSuccessFailedMock());
        Batch_001_GetBulkLogs  batch = new Batch_001_GetBulkLogs();
        Database.executeBatch(batch);
        Test.stopTest();
        
    }
    @isTest
    static void GetJobInfoSuccessTest() {
          Id idLog = getFakeId(ContentWorkspace.SObjectType);
        Batch_001_GetBulkLogs.idLogLibraryMock= idLog;
        Test.startTest();
        List<IntegrationLogs__c> CurIntLogLst = CreateIntegrationLogs();
        insert CurIntLogLst;
        Test.setMock(System.HttpCalloutMock.class, new Batch_001_GetBulkLogsMock.GetBulkRestAPIJobInfoSuccessOnlyMock());
        Batch_001_GetBulkLogs  batch = new Batch_001_GetBulkLogs();
        Database.executeBatch(batch);
        Test.stopTest();
    }
    static private List<IntegrationLogs__c> CreateIntegrationLogs() {
        List<IntegrationLogs__c> IntLogLst = New List<IntegrationLogs__c>();
        IntLogLst.add(new IntegrationLogs__c(Statut__c= system.label.Tech_Batch001_StatusScope,JobID__c='75026000008i18aAAA',NombreLigneSoumise__c=2));
        return IntLogLst;
    }
     private static String getFakeId(Schema.SObjectType sot){
        Integer s_num = 1;
         String result = String.valueOf(s_num++);
         return sot.getDescribe().getKeyPrefix() + '0'.repeat(12-result.length()) + result;
    }
}