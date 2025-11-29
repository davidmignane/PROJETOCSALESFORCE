/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 05-03-2023
 * @last modified by  : David Mignane Diop
**/
@isTest
public with sharing class creationLogEvt_TRG_Test {
    @isTest static void test1() {
        // ajout d'un evenement creationDossierEvent__e
        creationlogEvent__e log = new creationlogEvent__e(
            ResponseCode__c = 'responseCode',
            ResquestBody__c = 'requestBody',
            Name__c = 'name',
            ResponseBody__c = 'responseBody',
            RecordId__c = 'recordId',
            ErrorMsg__c = 'errorMsg'
        );
        
        Test.startTest();
        // publication :
        Database.SaveResult sr = EventBus.publish(log);
        Test.stopTest();
        System.assertEquals(true, sr.isSuccess());
    }
}