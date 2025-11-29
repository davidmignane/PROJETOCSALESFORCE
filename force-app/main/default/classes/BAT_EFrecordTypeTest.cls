@isTest
public with sharing class BAT_EFrecordTypeTest {
private static final String USERNAME = 'suezrcdadminuser@suez.com.env';
    @testSetup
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
        RecordType rtPM = [SELECT Id FROM RecordType WHERE DeveloperName = 'EntiteFacturationPM' LIMIT 1];
        RecordType rtPP = [SELECT Id FROM RecordType WHERE DeveloperName = 'EntiteFacturationPP' LIMIT 1];

        Account acc= new Account(Name = 'Account 1',RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'EntrepriseCollectivite'].id);
        insert acc;

        List<EntiteFacturation__c> testEntities = new List<EntiteFacturation__c>();
        testEntities.add(new EntiteFacturation__c(ActeurEntreprise__c = 'B', CompteClient__c = acc.id));
        testEntities.add(new EntiteFacturation__c(ActeurEntreprise__c = 'P', CompteClient__c = acc.id));
        insert testEntities;
        }
    }

    @isTest
    static void testBatchExecution() {
		User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Test.startTest();
        BAT_EFrecordType batch = new BAT_EFrecordType();
        Database.executeBatch(batch);
        Test.stopTest();
        List<EntiteFacturation__c> updatedEntities = [
            SELECT Id, ActeurEntreprise__c, RecordTypeId 
            FROM EntiteFacturation__c
        ];

        RecordType rtPM = [SELECT Id FROM RecordType WHERE DeveloperName = 'EntiteFacturationPM' LIMIT 1];
        RecordType rtPP = [SELECT Id FROM RecordType WHERE DeveloperName = 'EntiteFacturationPP' LIMIT 1];

        for (EntiteFacturation__c ef : updatedEntities) {
            if (ef.ActeurEntreprise__c == 'B') {
                System.assertEquals(rtPM.Id, ef.RecordTypeId, 'B should map to PM RecordType');
            } else if (ef.ActeurEntreprise__c == 'P') {
                System.assertEquals(rtPP.Id, ef.RecordTypeId, 'P should map to PP RecordType');
            } 
        }
    }
    }
}