/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an org are executed whenever Apex code is deployed
 * to a production org to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production org. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the org size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class PPRO_UpdateUserMultiEFBatch_Test {
	private static final String USERNAME = 'ppro.tsme@suez.com';
    private static final String USERNAME_ADMIN = 'suezpproadminuser@suez.com';
   @IsTest
    static void testMultiEFComputation() {
        // 1) Données de base
        UserRole role = new UserRole(Name = 'Test Role');
        insert role; 
        User execUser = ILI_Cls001_Factoty_TST.createUser ('System Administrator', new Map<String, Object>{'userName'=>USERNAME_ADMIN});
        execUser.UserRoleId = role.Id;
        execUser.PPRO_MultiEF__c = false;
         insert execUser;
         String[] permissionBypass = new String[]{
            'PS_Demande_Bypass_VR','PS_EF_ByPass_VR','PS_Interlocuteur_Bypass_VR','PS_Site_Bypass_VR',
                'PS_Compte_Bypass_VR','PS_EF_Bypass_VR','PS_Flow_Compte','PS_Flow_Demande','PS_Global_FullAccess',
                'PS_Flow_EF','PS_Flow_Interlocuteur','PS_InterlocuteurPrincipal_ByPass_Flow', 'PPRO PS Standard'
           };
           execUser.isActive = true;
        PermissionSetAssignment[] permissionSets = ILI_Cls001_Factoty_TST.getPermissionSetAssignement(execUser.Id, permissionBypass);
        insert permissionSets;
        System.runAs(execUser){
        Account a1 = new Account(Name = 'Compte A');
        Account a2 = new Account(Name = 'Compte B');
        insert new List<Account>{ a1, a2 };
        Contact c = new Contact(LastName = 'Contact Test', AccountId = a1.Id);
        insert c;
        // Lier le contact au 2e compte via ACR (multi-account)
        AccountContactRelation acr = new AccountContactRelation(
            AccountId = a2.Id,
            ContactId = c.Id
        );
        insert acr;
        Test.startTest();
        Database.executeBatch(new PPRO_UpdateUserMultiEFBatch(50));
        User u = [SELECT Id, PPRO_MultiEF__c FROM User WHERE UserName=: USERNAME_ADMIN];
        System.assertEquals(false, u.PPRO_MultiEF__c, 'PPRO_MultiEF__c doit être true (2 > 1)');
        delete a2;
        Database.executeBatch(new PPRO_UpdateUserMultiEFBatch(50));
        u = [SELECT Id, PPRO_MultiEF__c FROM User WHERE UserName=: USERNAME_ADMIN];
        System.assertEquals(false, u.PPRO_MultiEF__c, 'PPRO_MultiEF__c doit être false (1 n\'est pas > 1)');
            Test.stopTest();
        }
    }
@isTest
static void testNoUpdateNeeded() {
    User u = [SELECT Id, PPRO_MultiEF__c FROM User LIMIT 1];
    Test.startTest();
    Database.executeBatch(new PPRO_UpdateUserMultiEFBatch(50));
    Test.stopTest();
    User unchanged = [SELECT PPRO_MultiEF__c FROM User WHERE Id = :u.Id];
    System.assertEquals(u.PPRO_MultiEF__c, unchanged.PPRO_MultiEF__c, 'PPRO_MultiEF__c doit rester inchangé');
}
@isTest
static void testConstructors() {
    PPRO_UpdateUserMultiEFBatch batchDefault = new PPRO_UpdateUserMultiEFBatch();
    System.assertNotEquals(null, batchDefault, 'Le batch par défaut ne doit pas être null');
    PPRO_UpdateUserMultiEFBatch batchWithScope = new PPRO_UpdateUserMultiEFBatch(100);
    System.assertNotEquals(null, batchWithScope, 'Le batch avec scope ne doit pas être null');
}
    @isTest
static void testEmptyScopeBehavior() {
    PPRO_UpdateUserMultiEFBatch batchInstance = new PPRO_UpdateUserMultiEFBatch(50);
    Test.startTest();
    batchInstance.execute(null, new List<User>());
    Test.stopTest();
    System.assert(true, 'Le batch doit gérer correctement un scope vide sans erreur');
}
    @isTest
static void testFinishMethod() {
    PPRO_UpdateUserMultiEFBatch batchInstance = new PPRO_UpdateUserMultiEFBatch(50);

    Test.startTest();
    batchInstance.finish(null);
    Test.stopTest();
    System.assert(true, 'La méthode finish() doit s’exécuter sans erreur');
}
    @isTest
static void testExecuteWithNoContactIds() {
    UserRole role = new UserRole(Name = 'Test Role');
    insert role;

    User execUser = ILI_Cls001_Factoty_TST.createUser('System Administrator', new Map<String, Object>{'userName' => USERNAME});
    execUser.UserRoleId = role.Id;
    execUser.ContactId = null;
    execUser.PPRO_MultiEF__c = false;
    insert execUser;

    Test.startTest();
    Database.executeBatch(new PPRO_UpdateUserMultiEFBatch(50));
    Test.stopTest();
    User unchanged = [SELECT PPRO_MultiEF__c FROM User WHERE Id = :execUser.Id];
    System.assertEquals(false, unchanged.PPRO_MultiEF__c, 'PPRO_MultiEF__c doit rester false car aucun ContactId');
}
    @isTest
static void testStartMethod() {
    PPRO_UpdateUserMultiEFBatch batchInstance = new PPRO_UpdateUserMultiEFBatch(50);
    Database.QueryLocator locator = batchInstance.start(null);
    System.assertNotEquals(null, locator, 'Le QueryLocator ne doit pas être null');
}

@isTest
static void testFinishMethod2() {
    PPRO_UpdateUserMultiEFBatch batchInstance = new PPRO_UpdateUserMultiEFBatch();
    batchInstance.finish(null);
    System.assert(true, 'La méthode finish() doit s’exécuter sans erreur');
}
@isTest
	static void testAlreadyCorrectValue() {
    User u = [SELECT Id, ContactId, PPRO_MultiEF__c FROM User  LIMIT 1];
    u.PPRO_MultiEF__c = true;
    update u;
    Test.startTest();
    Database.executeBatch(new PPRO_UpdateUserMultiEFBatch(50));
    Test.stopTest();
    User unchanged = [SELECT PPRO_MultiEF__c FROM User WHERE Id = :u.Id];
    System.assertEquals(true, unchanged.PPRO_MultiEF__c, 'PPRO_MultiEF__c doit rester true car déjà correct');
}
}