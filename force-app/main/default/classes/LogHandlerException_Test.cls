/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 10-30-2024
 * @last modified by  : David mignane DIOP 
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   10-25-2024   david.diop.ext@suez.com   Initial Version
**/
@isTest
public with sharing class LogHandlerException_Test {
    @IsTest
    static void LogExceptionTest(){
        Test.startTest();
            try {
                throw new LogHandlerException();
            } catch (Exception e) {
                LogHandlerException.LogException(e,'');
            }
            System.assert([SELECT ClassName__c,ErrorMessage__c,ExecutionGovernorLimit__c FROM ErrorLog__c].size() > 0);
        Test.stopTest();
    }

    @IsTest
    static void wsLogTest(){
        Test.startTest();
            LogHandlerException.logCallouts('test', 'resBody', '400', 'reqBody', 'url', 'name','');
            System.assert([SELECT Id FROM WebServiceLogs__c].size() > 0);
        Test.stopTest();
        
    }
}