@isTest
private class PPRO_InterlocuteurService_Test {
    private static final String USERNAME = 'ppro.tsme@suez.com';
    private static final String USERNAME_ADMIN = 'suezpproadminuser@suez.com';
    @testSetup
    static void setupData(){
        User portailUser = ILI_Cls001_Factoty_TST.createUser ('PPRO_User', new Map<String, Object>{'userName'=>USERNAME});
        UserRole role = new UserRole(Name = 'Test Role');
        insert role; 
        User execUser = ILI_Cls001_Factoty_TST.createUser ('System Administrator', new Map<String, Object>{'userName'=>USERNAME_ADMIN});
        execUser.UserRoleId = role.Id;
         insert execUser;
    
         Account[] comptes;
          //permission pour bypasser les flows
          String[] permissionBypass = new String[]{
            'PS_Demande_Bypass_VR','PS_EF_ByPass_VR','PS_Interlocuteur_Bypass_VR','PS_Site_Bypass_VR',
                'PS_Compte_Bypass_VR','PS_EF_Bypass_VR','PS_Flow_Compte','PS_Flow_Demande','PS_Global_FullAccess',
                'PS_Flow_EF','PS_Flow_Interlocuteur','PS_InterlocuteurPrincipal_ByPass_Flow', 'PPRO PS Standard'
           };
           execUser.isActive = true;
          
        PermissionSetAssignment[] permissionSets = ILI_Cls001_Factoty_TST.getPermissionSetAssignement(execUser.Id, permissionBypass);
        insert permissionSets;
        System.runAs(execUser){
            comptes = TestDataFactory.createAccount(1);
            comptes[0].OwnerId = execUser.Id;
            insert comptes[0];
            //ajout interlocuteur
             Contact interlocuteur = TestDataFactory.createContact(comptes[0]);
            insert interlocuteur;
       
            //relier contact et User
            portailUser.ContactId = interlocuteur.Id;
            portailUser.CommunityNickName='pproUser';
            insert portailUser;
        }
    
    }


@IsTest
static void test_getInfosInterlocuteur() {
    User userportail = [SELECT LastName FROM User WHERE UserName=:USERNAME][0];

    Test.startTest();
    User portailUser = PPRO_InterlocuteurService.getInfosInterlocuteur(userportail.Id);
    Test.stopTest();
  
    System.assertNotEquals(null, portailUser, 'Expected a User to be returned');
    System.assertEquals(userportail.Id, portailUser.Id, 'Returned User id should match input id');
    // Validate some of the selected fields
    System.assertNotEquals(null, portailUser.Contact, 'Expected related Contact to be loaded');
    System.assertEquals('WALDO', portailUser.Contact.LastName, 'Contact last name should match the created record');
}

@IsTest
static void test_updateInfosInterlocuteur_success() {
    Contact interlocuteur = [SELECT LastName, FirstName, Email FROM Contact Limit 1];
    User userPortail = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];

    System.runAs(userPortail){
        // Build a JSON string that updates some Contact fields (e.g., Phone)
        Contact updatePayload = new Contact(
            Id = interlocuteur.Id,
            Phone = '0705985765'
        );
        String payload = JSON.serialize(updatePayload);
        Test.startTest();
          Map<String, Object> res = PPRO_InterlocuteurService.updateInfosInterlocuteur(payload);
           System.assertEquals(false, (Boolean)res.get('error'), 'Expected no error for valid update payload');

            // Verify the contact actually updated
            Contact reloaded = [SELECT Id, Phone FROM Contact WHERE Id = :interlocuteur.Id];
            System.assertEquals('0705985765', reloaded.Phone, 'Contact phone should be updated by the service');
        Test.stopTest();
    }
   
}

@IsTest
static void test_updateInfosInterlocuteur_handlesException() {
    // Provide malformed JSON to trigger exception path
    String badPayload = '{ "Id": "notAnId", "Phone": "000"'; // missing closing brace to force JSON error

    Test.startTest();
    Map<String, Object> res = PPRO_InterlocuteurService.updateInfosInterlocuteur(badPayload);
    Test.stopTest();

    System.assertEquals(true, (Boolean)res.get('error'), 'Expected error flagged for malformed payload');
    System.assertNotEquals(null, res.get('msg'), 'Expected error message to be populated');
}
}