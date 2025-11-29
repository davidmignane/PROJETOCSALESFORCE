/**
 * @description       : 
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public with sharing class BAT_SiteWebTSMETest {
    
    @isTest
    static void executeTest(){
        
        // Create on account
        Account a = TestDataFactory.createAccount();
        insert a;
        
        // Create one case
        Case c = TestDataFactory.createCase(a);
        c.Site_Web_TSME_texte__c = 'www.toutsurmoneau.fr';
        insert c;
        
        test.startTest();
        BAT_SiteWebTSME b = new BAT_SiteWebTSME();
        Database.executeBatch(b);
        test.stopTest();
        
        // Get the case's new field
        c = [SELECT id, Site_Web_TSME__c, Site_Web_TSME_texte__c
             FROM Case 
             WHERE id =: c.id];
        system.assertEquals(c.Site_Web_TSME__c, c.Site_Web_TSME_texte__c, 
                           'The two values should be equal - This is wrong');
    }
}