/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 11-04-2025
 * @last modified by  : Imen JAOUADI 
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   02-13-2025   david.diop.ext@suez.com   Initial Version
**/
@IsTest
public with sharing class BAT_InjectHardBounceEmailsTest {
    private static final String USERNAME = 'suezrcdadminuser@suez.com.env';

    @TestSetup
    static void setupTestData() {
        User execUser = ILI_Cls001_Factoty_TST.createUser ('System Administrator', new Map<String, Object>{'userName'=>USERNAME});
      
        insert execUser;
        PermissionSet ps = new PermissionSet();
        String[] permissionBypass = new String[]{
            'PS_Demande_Bypass_VR','PS_EF_ByPass_VR','PS_Interlocuteur_Bypass_VR',
            'PS_Compte_Bypass_VR','PS_Flow_Compte','PS_Flow_Demande','PS_Global_FullAccess',
            'PS_Flow_EF','PS_Flow_Interlocuteur','PS_InterlocuteurPrincipal_ByPass_Flow'};
        PermissionSetAssignment[] permissionSets = ILI_Cls001_Factoty_TST.getPermissionSetAssignement(execUser.Id,permissionBypass);
        insert permissionSets;
        System.runAs(execUser){
                // Create Accounts
            Account acc1 = new Account(Name = 'Account 1', Email__c = 'testAccount@example.com', RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'EntrepriseCollectivite'].id);
            Account acc2 = new Account(Name = 'Account 2', RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'EntrepriseCollectivite'].id);
            insert new List<Account>{acc1, acc2};

            // Create Contacts
            Contact con1 = new Contact(LastName = 'CONTACT1',FirstName = 'TEST', Email = 'testContact@example.com', Salutation = 'Mr.',AccountId = acc1.Id);
            Contact con2 = new Contact(LastName = 'CONTACT2',FirstName = 'TEST',Email = 'testContact@example.com',Salutation = 'Mr.',AccountId = acc2.Id);
            insert new List<Contact>{con1, con2};

            // Create EntiteFacturation__c records
            EntiteFacturation__c ef1 = new EntiteFacturation__c(Mail__c = 'testEntite@example.com', CompteClient__c = acc1.Id, InscritWeb__c = 'O',Name='CAMPING BELLEVUE');
            EntiteFacturation__c ef2 = new EntiteFacturation__c(CompteClient__c = acc2.Id, InscritWeb__c = 'N');
            insert new List<EntiteFacturation__c>{ef1, ef2};
        }
    }

    @IsTest
    static void testBatchExecution() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];
         System.runAs(userTest){
        Test.startTest();
        // Mock email data
        Contact contacts = [SELECT Id, Email,Name FROM Contact  LIMIT 1];
        Account accounts = [SELECT Id, Email__c,Name FROM Account WHERE Email__c = 'testAccount@example.com'];
        EntiteFacturation__c efRecords = [SELECT Id, Mail__c FROM EntiteFacturation__c LIMIT 1];
        // Create an instance of the batch class and inject mock emails
        BAT_InjectHardBounceEmails batch = new BAT_InjectHardBounceEmails();
        List<BAT_InjectHardBounceEmails.RecordData> recordList = new List<BAT_InjectHardBounceEmails.RecordData>();
        BAT_InjectHardBounceEmails.RecordData recordob = new BAT_InjectHardBounceEmails.RecordData('Interlocuteur',contacts.Id,contacts.Email);

        BAT_InjectHardBounceEmails.RecordData record2 = new BAT_InjectHardBounceEmails.RecordData('Compte',accounts.Id,accounts.Email__c);

        BAT_InjectHardBounceEmails.RecordData record3 = new BAT_InjectHardBounceEmails.RecordData('Entite Facturation',efRecords.Id,efRecords.Mail__c);

        recordList.add(recordob);
        recordList.add(record2);
        recordList.add(record3);
        batch.records = recordList;
        Database.executeBatch(batch, 200);
        Test.stopTest();
         }
    }

    @IsTest
    static void testBatchExecution2() {
        // Mock email data
        Contact contacts = [SELECT Id, Email,Name FROM Contact LIMIT 1];
        Account accounts = [SELECT Id, Email__c FROM Account WHERE Email__c = '' LIMIT 1];
        EntiteFacturation__c efRecords = [SELECT Id, Mail__c,InscritWeb__c FROM EntiteFacturation__c WHERE InscritWeb__c = 'N' LIMIT 1];
        // Create an instance of the batch class and inject mock emails
        Test.startTest();
        BAT_InjectHardBounceEmails batch = new BAT_InjectHardBounceEmails();
        List<BAT_InjectHardBounceEmails.RecordData> recordList = new List<BAT_InjectHardBounceEmails.RecordData>();
        BAT_InjectHardBounceEmails.RecordData recordob = new BAT_InjectHardBounceEmails.RecordData('Interlocuteur',contacts.Id,contacts.Email);

        BAT_InjectHardBounceEmails.RecordData record2 = new BAT_InjectHardBounceEmails.RecordData('Compte',accounts.Id,accounts.Email__c);

        BAT_InjectHardBounceEmails.RecordData record3 = new BAT_InjectHardBounceEmails.RecordData('Entite Facturation',efRecords.Id,efRecords.Mail__c);

        recordList.add(recordob);
        recordList.add(record2);
        recordList.add(record3);
        batch.records = recordList;
        Database.executeBatch(batch, 200);
        Test.stopTest();
    }
}