/**
 * @description       : SCH_DesactivationLicences test class
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public class SCH_DesactivationLicencesTest {
    
    @isTest 
    public static void SCH_DesactivationLicencesTest() { 
        
        String cronExpression = '0 1 2 * * ? *'; 
        Test.startTest();
        system.schedule('test schedule', cronExpression, new SCH_DesactivationLicences());
        Test.stopTest();
    } 
    
    @isTest 
    public static void sendEmailTest() { 
        
        User u = TestDataFactory.createUser();
        u.ProfileId = [SELECT id FROM Profile WHERE Name = 'Agent' LIMIT 1].id;
        insert u;
        
        String userJSON = '{"attributes":{"type":"User",' + 
            '"url":"/services/data/v25.0/sobjects/User/' + u.id + '"},' + 
            '"Id":"' + u.id + '",' + 
            '"LastLoginDate":"2012-10-04T17:54:26.000+0000"}'; 
        u = (User)JSON.deserialize(userJSON, user.Class);
        
        Test.startTest();
        Messaging.SingleEmailMessage e = BAT_DesactivationLicences.sendEmail(u);
        Test.stopTest();
    } 
}