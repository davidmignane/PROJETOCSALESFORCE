/**
 * @description       : SCH_MajNbInterlocuteur test class
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public class SCH_MajNbInterlocuteurTest {
    
    @testSetup 
    static void setup(){
        
        // Create an account
        Account a = TestDataFactory.createAccount();
        a.Name = 'ABC';
        insert a;
        
        // Create a contact
        Contact c = TestDataFactory.createContact(a);
        insert c;
        
        a.NBInterlocuteur__c = 0;
        update a;
    }
    
    @isTest 
    public static void SCH_MajNbInterlocuteurTest() { 
        
        String cronExpression = '0 1 2 * * ? *'; 
        Test.startTest();
        system.schedule('test schedule', cronExpression, new SCH_MajNbInterlocuteur());
        Test.stopTest();
    }
    
    @isTest 
    public static void BAT_MajNbInterlocuteurTest() { 
        
        Test.startTest();
        Database.executeBatch(new BAT_MajNbInterlocuteur(false));
        Test.stopTest();

        Account a = [SELECT NBInterlocuteur__c FROM Account WHERE Name = 'ABC'];
        system.assertEquals(1, a.NBInterlocuteur__c, 
                           'NBInterlocuteur__c shouldve been updated - This is wrong');
    } 
}