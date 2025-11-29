/**
 * @description       : 
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public with sharing class SYNC_PropagationSitePatrimoineTest {
    
    @isTest 
    static void executeTest() {
        
        String cronExpression = '0 0 0 1 1 ? *'; 
        Test.startTest();
        system.schedule('test schedule', cronExpression, new SYNC_PropagationSitePatrimoine());
        Test.stopTest();
    }
}