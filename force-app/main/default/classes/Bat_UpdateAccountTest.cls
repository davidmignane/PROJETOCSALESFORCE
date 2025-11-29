/**
 * @description       : 
 * @author            : Imen JAOUADI
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public  with sharing class Bat_UpdateAccountTest {
    @testSetup
    static void setupTestData() {

        List<Account> accounts = new List<Account>();
        accounts.add(new Account(
            Name = 'Account 11',
            RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'EntrepriseCollectivite'].id,
            VerificationSiretisation__c = 'oui',
            ClasseClient__c = 'AGRIC', //AGRIC PRESTA PRO
            Copropriete__c = false
        ));//Siretisé

        accounts.add(new Account(
            Name = 'Account 3',
            RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'EntrepriseCollectivite'].id,
            VerificationSiretisation__c = 'non',
            ClasseClient__c = 'CLIPAS',
            Copropriete__c = false
        ));//empty
        accounts.add(new Account(
            Name = 'Account 4',
            RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'EntrepriseCollectivite'].id,
            VerificationSiretisation__c = 'non',
            ClasseClient__c = 'COLLEC',
            Copropriete__c = false,
            Statut_SIRET__c= ''
        ));//A siretisé
        accounts.add(new Account(
            Name = 'Account 5',
            RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'EntrepriseCollectivite'].id,
            VerificationSiretisation__c = 'oui',
            ClasseClient__c = 'PART',
            Copropriete__c = false
        ));// empty
        insert accounts;
    }

    @isTest
    static void testBatchExecution() {
        Test.startTest();
        Bat_UpdateAccount batch = new Bat_UpdateAccount();
        Database.executeBatch(batch);
        Test.stopTest();

        List<Account> updatedAccounts = [SELECT Id,Name, Statut_SIRET__c FROM Account];

        for (Account acc : updatedAccounts) {
            if (acc.Name == 'Account 1') {
                System.assertEquals('Siretisé', acc.Statut_SIRET__c, 'Account 1 should be Siretisé');
            }
        }

        // Validate the ContentVersion creation
        ContentVersion csvFile = [SELECT Title FROM ContentVersion LIMIT 1];
        System.assertNotEquals(null, csvFile, 'The CSV file should have been created');
        System.assert(csvFile.Title.startsWith('UpdatedAccounts_Status_Siret'), 'CSV file title should start with "UpdatedAccounts_Status_Siret"');
    }
}