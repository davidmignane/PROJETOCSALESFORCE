/**
 * @description       : 
 * @author            : Maissa Seck
 * @group             : 
 * @last modified on  : 11-07-2023
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@isTest public with sharing class CaseDomain_Test {

    @TestSetup
    static void makeData(){
        List<Contact> contacts = TestDataFactory.createContact(1);
        contacts[0].Email = 'test@suez.com';
        contacts[0].FirstName = 'TESSUEZ';
        contacts[0].LastName = 'TESTSUEZ';
        contacts[0].Salutation = 'M';
        insert contacts;
        
        
       

    }
    @IsTest
    static void createDimeloTypeCaseTest(){
        String conId = [SELECT Id FROM Contact].Id ;
        Test.startTest();
        List<Case> cases = CaseDomain.createDimeloTypeCase('Some subject', 'SUEZ10','test@suez.com', conId , Date.today(), '');
        Assert.areEqual('Demande', cases[0].Nature__c, '');
        Assert.areEqual(conId, cases[0].ContactId, '');
        Test.stopTest();
        
    }
    @IsTest
    static void createDimeloRoumanieCase(){
        String QUEUEId = [SELECT Id FROM Group WHERE Type = 'Queue' AND DeveloperName ='Roumanie'].Id ;
        String conId = [SELECT Id FROM Contact].Id ;
        Test.startTest();
        List<Case> cases = CaseDomain.createDimeloRoumanieCase('Some subject', 'SUEZ10','test@suez.com', QUEUEId,conId , Date.today(), '');
        Assert.areEqual('Demande', cases[0].Nature__c, '');
        Assert.areEqual(conId, cases[0].ContactId, '');
        Test.stopTest();
        
    }
}