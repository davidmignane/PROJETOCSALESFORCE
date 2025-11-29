@IsTest public with sharing class ContactSelector_Test {
    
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
    static void methodName(){
        
        Test.startTest();
            String email = 'test2@suez.com';
            List<Contact> contacts = ContactSelector.findContactByEmail(email);
            Assert.areEqual(0, contacts.size(), '');
        Test.stopTest();
        
    }
}