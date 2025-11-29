@isTest
public class HashExternal_IDinTypeDemandeTest {
   
    @Testsetup static void makeData() {
        // Test data setup
        TypeDemande__c t = new TypeDemande__c(
            name='test',
            Type__c='MAJ',
            SousType__c='Admin',
            SsType__c='Autres',
            Categorie__c='EAU'
        );
        insert t;   
    }
    
    @isTest static void TestUpdate() {
 
        //System.assert(result.getErrors().size() > 0);
        TypeDemande__c transcos = [SELECT ID,Type__c,SousType__c,SsType__c,External_ID__c FROM TypeDemande__c LIMIT 1];
        transcos.name='test';
        Test.startTest();
        update transcos;
        //System.debug('External id '+transcos.External_ID__c);
        Test.stopTest();
     }
}