@isTest
public class Bat_SynchroMarketingCloud_TST {
  @testSetup
    static void setupData() {
        
        Account a = TestDataFactory.createAccount();
        insert a;     
        
         Contact c1 = new Contact(
            LastName = 'CONTACT',
            FirstName = 'TEST',
            Email = 'random@example.com',
            Salutation = 'M'
        );
        insert c1;
        
        et4ae5__IndividualEmailResult__c E1 = new et4ae5__IndividualEmailResult__c(
          et4ae5__JobId__c = '122720',
          et4ae5__Contact__c = c1.Id,
          ILI_Tech_MC_GetDataExtention__c = false
        );
        insert E1;
        
        Case d1 = TestDataFactory.createCase(a);
        insert d1;
        
        
            }
    
   @isTest
    static void testBat_SynchroMarketingCloud() {
        Test.startTest();
        contact c1 = [Select id from contact limit 1];
        Case D1 = [Select id from Case limit 1];
        Test.setMock(HttpCalloutMock.class, new MarketingCloudMock(c1.id,D1.id));
        Bat_SynchroMarketingCloud batch = new Bat_SynchroMarketingCloud();
        Database.executeBatch(batch, 50);
        Test.stopTest();


}
}