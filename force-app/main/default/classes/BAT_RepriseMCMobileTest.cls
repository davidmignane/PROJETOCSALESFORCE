/**
 * @description       : BAT_RepriseMCMobile test class
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public class BAT_RepriseMCMobileTest {
    
    @isTest 
    public static void BAT_RepriseMCMobileTest() { 
        
        // Create an account
        Account a = TestDataFactory.createAccount();
        a.RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'Foyer' LIMIT 1].id;
        insert a;
        
        // Create a contact
        Contact c = TestDataFactory.createContact(a);
        c.MobilePhone = '0659587459';
        c.MC_MobilePhone__c = 'NULL';
        insert c;
        
        Test.startTest();
        BAT_RepriseMCMobile b = new BAT_RepriseMCMobile();
        Database.executeBatch(b);
        Test.stopTest();
        
        c = [SELECT id, MC_MobilePhone__c FROM Contact WHERE MobilePhone = '0659587459'];
        system.assertEquals('33659587459', c.MC_MobilePhone__c, 
                           'The MC_MobilePhone__c shouldve been updated - This is wrong');
    } 
}