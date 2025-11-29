/**
 * @description       : 
 * @author            : David DIOP
 * @group             : 
 * @last modified on  : 03-25-2024
 * @last modified by  : David DIOP
**/
@isTest
public with sharing class FetchDataAndCreateFilesTest {
    @testSetup static void setup(){
        List<Account> accs = TestDataFactory.createAccount(1);
        insert accs;
        
        Case demandeRecord = new Case();
        demandeRecord.Web_ID_GED__c = '73b562bf-3c02-475d-899c-181e08d65fdb';
        demandeRecord.Origin = 'TSME';
        insert demandeRecord;
    }
    @isTest 
    static void getDataOK() {
        Case caseRecord = [SELECT Id FROM Case LIMIT 1];
        FetchDataAndCreateFiles.InputVariable inputs  = new FetchDataAndCreateFiles.InputVariable();
        inputs.recordId = caseRecord.Id;
        List<FetchDataAndCreateFiles.InputVariable> inputList  = new List<FetchDataAndCreateFiles.InputVariable>();
        inputList.add(inputs);
        String body = 'shdfkjshkfhskfhskfshdfshfshkhksd';
        System.Test.startTest();
        SendFilesMock mck = new SendFilesMock(200, 'OK', body);
            System.Test.setMock(HttpCalloutMock.class, mck);  
            FetchDataAndCreateFiles.getData(inputList);
        System.Test.stopTest();

    }
}