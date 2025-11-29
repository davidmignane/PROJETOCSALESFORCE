/**
 * @description       : BAT_RepriseDemandeMarque test class
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public class BAT_RepriseDemandeMarqueTest {
    
    @isTest 
    public static void BAT_RepriseDonneesDemandeTest() { 
        
        // Create an account
        Account a = TestDataFactory.createAccount();
        a.RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'Foyer' LIMIT 1].id;
        insert a;
        
        // Create a case
        Case c1 = TestDataFactory.createCase(a);
        c1.Subject = 'DemandeMarque';
        c1.Marque__c = 'Suez';
        insert c1;
        
        Test.startTest();
        BAT_RepriseDemandeMarque b = new BAT_RepriseDemandeMarque();
        Database.executeBatch(b);
        Test.stopTest();
        
        c1 = [SELECT id, Marque__c FROM Case WHERE Subject = 'DemandeMarque'];
        system.assertEquals('SUEZ', c1.Marque__c, 
                           'The Marque__c shouldve been updated - This is wrong');
    } 
}