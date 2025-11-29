@isTest
private class Bat_UpdateHardbounce_MobilePhone_TST {
    
private static final String USERNAME = 'suezrcdadminuser@suez.com.env';
    @testSetup
    static void setupData() {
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
        Contact c1 = new Contact(
            LastName = 'ContactHardbounce',
            FirstName = 'ContactHardbounce1',
            Email = 'dupont@example.com',
            MobilePhone = '0600000001',
            MC_hardbounce__c = true,
          
            StatutNumeroTelephone__c = '🟢'
        );
        Contact c2 = new Contact(
            LastName = 'ContactSameEmail',
            Email = 'dupont@example.com',
            FirstName = 'ContactHardbounce1',
            MobilePhone = '0600000002',
            MC_hardbounce__c = false,
           
            StatutNumeroTelephone__c = '🟢'
        );
        Contact c3 = new Contact(
            LastName = 'ContactSMSCode',
            Email = 'durand@example.com',
            FirstName = 'ContactHardbounce1',
            MobilePhone = '0600000003',
            MC_Code_erreur_SMS__c = '2502',
            MC_hardbounce__c = false,
            StatutNumeroTelephone__c = '🟢'
        );
        Contact c4 = new Contact(
            LastName = 'ContactSamePhone',
            FirstName = 'ContactHardbounce1',
            Email = 'autre@example.com',
            MobilePhone = '0600000003',
            MC_hardbounce__c = false,
            StatutNumeroTelephone__c = '🟢'
        );

        Contact c5 = new Contact(
            LastName = 'ContactNormal',
            FirstName = 'ContactHardbounce1',
            Email = 'random@example.com',
            MobilePhone = '0600000005',
            StatutNumeroTelephone__c = '🟢'
        );

        insert new List<Contact>{ c1, c2, c3, c4, c5 };
            }
    }

    @isTest
    static void testBatch_Hardbounce_And_SMSCode() {
        Test.startTest();
		User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
         System.runAs(userTest){
        Bat_UpdateHardbounce_MobilePhone batch = new Bat_UpdateHardbounce_MobilePhone();
        Database.executeBatch(batch, 50);
         }
        Test.stopTest();

     
    }
}