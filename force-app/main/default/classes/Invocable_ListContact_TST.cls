@isTest
public class Invocable_ListContact_TST {
private static Id getRecordTypeId(String developerName) {
        return [SELECT Id FROM RecordType WHERE DeveloperName = :developerName LIMIT 1].Id;
    } 
    @isTest
    static void testGetContacts() {
        
        
        
               Account acc =new Account(Name = 'Test Account', Siret__c = '31468642900098', RecordTypeId = getRecordTypeId('EntrepriseCollectivite'));
        insert acc;
    Account acc2 =new Account(Name = 'Test Account2', Siret__c = '3146864290002', RecordTypeId = getRecordTypeId('EntrepriseCollectivite'));
        insert acc2;
       Contact c1 = new Contact(
            FirstName='JOE',
            LastName='SMIRF',
            Salutation = 'Mr',
            Phone = '0655443373',
            AccountId=acc.Id);
         Contact c2 = new Contact(
            FirstName='SSS',
            LastName='SMITH',
            Salutation = 'Mr',
            Phone = '0655443343',
            AccountId=acc2.Id);
        insert new List<Contact>{c1, c2};

       
        List<AccountContactRelation> acrs = new List<AccountContactRelation>{
            new AccountContactRelation(AccountId = acc.Id, ContactId = c2.Id),
            new AccountContactRelation(AccountId = acc2.Id, ContactId = c1.Id)
        };
        insert acrs;

       
      Invocable_ListContact.InputWrapper input = new Invocable_ListContact.InputWrapper();
        input.accountId = acc.Id;

        List<Invocable_ListContact.InputWrapper> inputs = new List<Invocable_ListContact.InputWrapper>{ input };

      
        Test.startTest();
        List<Invocable_ListContact.OutputWrapper> outputs = Invocable_ListContact.getContacts(inputs);
        Test.stopTest();

       
    }
}