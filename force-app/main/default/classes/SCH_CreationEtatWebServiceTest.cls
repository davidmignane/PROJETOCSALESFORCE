/**
 * @description       : 
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public with sharing class SCH_CreationEtatWebServiceTest {
    
    @isTest 
    static void executeTest() {
        
        EtatWebService__c e = new EtatWebService__c(Name = 'ESW the 1st');
        insert e;
        
        String cronExpression = '0 0 0 1 1 ? *'; 
        Test.startTest();
        system.schedule('test schedule', cronExpression, new SCH_CreationEtatWebService());
        Test.stopTest();
        
        system.assertEquals(2, [SELECT id FROM EtatWebService__c].size(), 
                           'There should now be two EWS - This is wrong');
    }
}