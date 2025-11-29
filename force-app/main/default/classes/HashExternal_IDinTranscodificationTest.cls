@isTest
public class HashExternal_IDinTranscodificationTest {
    
    @Testsetup static void makeData(){
        // Test data setup
        Transcodification__c t = new Transcodification__c(Type__c='EntiteFacturationCivilite',input1__c='ssssss');
        insert t;   
    }
    
    @isTest static void TestUpdate() {
 
        //System.assert(result.getErrors().size() > 0);
        Transcodification__c transcos = [select ID,input1__c,External_ID__c from Transcodification__c limit 1];
        transcos.input1__c='test';
        Test.startTest();
        update transcos;
        //System.debug('External id '+transcos.External_ID__c);
        Test.stopTest();
     }
}