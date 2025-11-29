/**
 * @description       : 
 * @author            : Imen JAOUADI
 * @group             : 
 * @last modified on  : 15/01/2025
 * @last modified by  : 
**/
@IsTest
public with sharing class BAT_HardBounceEmailsTest {

    @TestSetup
    static void setupTestData() {
        // Create Accounts
        Account acc1 = new Account(Name = 'Account, 1', Email__c = 'test1@example.com', RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'EntrepriseCollectivite'].id);
        ACcount acc2 = new Account(Name = 'Account, 2', Email__c = 'test2@example.com', RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'Foyer'].id);
        insert new List<Account>{acc1, acc2};

        // Create Contacts
        Contact con1 = new Contact(LastName = 'CONTACT1',FirstName = 'TEST', Email = 'test1@example.com', AccountId = acc1.Id);
        Contact con2 = new Contact(LastName = 'CONTACT2',FirstName = 'TEST', Email = 'test2@example.com', AccountId = acc2.Id);
        insert new List<Contact>{con1, con2};

        // Create EntiteFacturation__c records
        EntiteFacturation__c ef1 = new EntiteFacturation__c(Mail__c = 'test3@example.com', CompteClient__c = acc1.Id, InscritWeb__c = 'O');
        EntiteFacturation__c ef2 = new EntiteFacturation__c(Mail__c = 'test2@example.com', CompteClient__c = acc2.Id, InscritWeb__c = 'N');
        insert new List<EntiteFacturation__c>{ef1, ef2};
    }

    @IsTest
    static void testBatchExecution() {
        // Mock email data
        Set<String> mockEmails = new Set<String>{'test1@example.com', 'test2@example.com', 'test3@example.com'};

        // Create an instance of the batch class and inject mock emails
        Test.startTest();
        BAT_HardBounceEmails batch = new BAT_HardBounceEmails();
        batch.emails = mockEmails;
        Database.executeBatch(batch, 200);
        Test.stopTest();

        // Verify ContentVersion record creation
        List<ContentVersion> files = [SELECT Title, VersionData FROM ContentVersion WHERE Title LIKE 'HardBounceEmails_Processing_%'];
        System.assertNotEquals(0, files.size(), 'ContentVersion file should be created');
        System.assert(files[0].Title.startsWith('HardBounceEmails_Processing_'), 'File title should include "HardBounceEmails_Processing_"');

        // Verify ContentVersion content
        Blob csvBlob = files[0].VersionData;
        String csvContent = csvBlob.toString();
        System.assert(csvContent.contains('test1@example.com'), 'CSV should contain test1@example.com');
        System.assert(csvContent.contains('Interlocuteur'), 'CSV should include the object type "Interlocuteur"');
        System.assert(csvContent.contains('Entite Facturation'), 'CSV should include the object type "Entite Facturation"');
    }
}