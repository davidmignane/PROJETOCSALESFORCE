@isTest
private class PPRO_FactureFlowCaller_Test {
    
   	static User portalUser;
    static Account acc1, acc2;
    static Contact c;
    static User execUser;
    private static final String USERNAME = 'suezrcdadminuser@suez.com.env';

    @testSetup
    static void setup() {
        // 1) Création d’un utilisateur avec rôle
        Id roleId = [SELECT Id FROM UserRole LIMIT 1].Id;
        execUser = ILI_Cls001_Factoty_TST.createUser(
            'System Administrator',
            new Map<String, Object>{
                'userName' => USERNAME,
                    'UserRoleId' => roleId
                    }
        );
        insert execUser;
        // 8) Création d’un profil portail
        Profile portalProfile;
        List<Profile> profiles = [SELECT Id FROM Profile WHERE Name = 'PPRO_User' LIMIT 1];
        if (!profiles.isEmpty()) {
            portalProfile = profiles[0];
        } else {
            // Fallback : utiliser un profil standard
            portalProfile = [SELECT Id FROM Profile WHERE Name = 'Customer Community User' LIMIT 1];
        }
        //System.assert(String.isNotBlank(portalProfile.Id), 'Aucun profil portail trouvé !');
        // 9) Création d’un utilisateur portail lié au contact
        // 2) Attribution des Permission Sets
        String[] permissionBypass = new String[]{
            'PS_Demande_Bypass_VR','PS_EF_ByPass_VR','PS_Interlocuteur_Bypass_VR','PS_Site_Bypass_VR',
                'PS_Compte_Bypass_VR','PS_EF_Bypass_VR','PS_Flow_Compte','PS_Flow_Demande','PS_Global_FullAccess',
                'PS_Flow_EF','PS_Flow_Interlocuteur','PS_InterlocuteurPrincipal_ByPass_Flow', 'PPRO PS Standard'
                };
                    
                    execUser.isActive = true;
        
        
        PermissionSetAssignment[] permissionSets = ILI_Cls001_Factoty_TST.getPermissionSetAssignement(execUser.Id, permissionBypass);
        insert permissionSets;
        
        System.runAs(execUser) {
            // 3) Création fvdes comptes avec OwnerId = execUser.Id
            List<Account> accList = TestDataFactory.createAccount(2);
            for (Account acc : accList) {
                acc.OwnerId = execUser.Id;
            }
            insert accList;
            acc1 = accList[0];
            acc2 = accList[1];
            
            // 4) Création d’un contact lié au compte 1
            c = TestDataFactory.createContact(acc1);
            insert c;
            // 5) Création des relations Account–Contact (ACR)
            List<AccountContactRelation> acrList = new List<AccountContactRelation>();
            for (Account acc : new List<Account>{acc1, acc2}) {
                Integer countACR = [SELECT COUNT() FROM AccountContactRelation 
                                    WHERE AccountId = :acc.Id AND ContactId = :c.Id];
                if (countACR == 0) {
                    acrList.add(new AccountContactRelation(AccountId = acc.Id, ContactId = c.Id));
                }
            }
            if (!acrList.isEmpty()) insert acrList;
            
            // 6) Création des Entités de Facturation liées à acc1
            EntiteFacturation__c ef1 = TestDataFactory.createEntiteFacturation(acc1);
            EntiteFacturation__c ef2 = TestDataFactory.createEntiteFacturation(acc1);
            EntiteFacturation__c ef3 = TestDataFactory.createEntiteFacturation(acc1);
            insert new List<EntiteFacturation__c>{ef1, ef2, ef3};
                
                // 7) Création d’un site et d’un asset actif lié à acc1 + EF
                Site__c site = TestDataFactory.createSite('Site Test');
            insert site;
            
            Asset asset = TestDataFactory.createServiceSouscrit(acc1, ef1, site);
            asset.StatutService__c = 'Actif';
            insert asset;
            
            // Récupérer l'Id du PSG
            Id psgId = [SELECT Id FROM PermissionSetGroup WHERE DeveloperName = 'PPRO_UserPortal' LIMIT 1].Id;
            
            // Insérer l'assignation
            
            User portalU = new User(
                FirstName = 'TestDavid',
                LastName = 'Portal',
                Email = 'portal.user.' + System.currentTimeMillis() + '@suez.com',
                Username = 'portal.user.' + System.currentTimeMillis() + '@suez.com',
                Alias = 'pusr',
                TimeZoneSidKey = 'Europe/Paris',
                LocaleSidKey = 'fr_FR',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'fr',
                ProfileId = portalProfile.Id,
                ContactId = c.Id
                
            );
            insert portalU;
            // Créer l'assignation
            
         
            
        }
    }
    
    // -----------------------
    // TESTS
    // -----

    // ✅ Test 1 : getFactures
   /* @isTest
    static void testGetFactures() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        Test.startTest();
        PPRO_FactureFlowCaller.FlowResult result = PPRO_FactureFlowCaller.getFactures(acc.Id);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Le résultat ne doit pas être null');
        // ⚠ Pas d’assertion sur les champs car Flow ne s’exécute pas en test
    }
*/
    // ✅ Test 2 : getPicklistLabel
    @isTest
    static void testGetPicklistLabel() {
        String label = PPRO_FactureFlowCaller.getPicklistLabel('Account', 'Industry', 'Energy');
        System.assertNotEquals(null, label, 'Le label ne doit pas être null');
    }

    // ✅ Test 3 : generateFile
    @isTest
    static void testGenerateFile() {
        String jsonData = '[{"Name":"Test1","Value":"123"},{"Name":"Test2","Value":"456"}]';
        String headers = 'Name;Value';
        String jsonKeys = 'Name;Value';

        String base64File = PPRO_FactureFlowCaller.generateFile(jsonData, headers, jsonKeys);
        System.assertNotEquals(null, base64File, 'Le fichier encodé ne doit pas être null');
        Blob decoded = EncodingUtil.base64Decode(base64File);
        System.assert(decoded.size() > 0, 'Le contenu décodé ne doit pas être vide');
    }
    
    @isTest
    static void testGetFacturesWithHttpMock() {
        // Activer le mock pour les callouts
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
        // Appeler la méthode qui déclenche le Flow (ou l’action invocable)
        PPRO_FactureFlowCaller.FlowResult result = PPRO_FactureFlowCaller.getFactures('001XXXXXXXXXXXX');
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, result, 'Le résultat ne doit pas être null');
    }
    @isTest
static void testGetAssetDetailsError() {
    Test.startTest();
    PPRO_FactureFlowCaller.AssetDetailsWrapper details = PPRO_FactureFlowCaller.getAssetDetails('FAKE_ID');
    Test.stopTest();
    System.assertNotEquals(null, details.error, 'Une erreur doit être capturée');
}
    
    @isTest
static void testGenerateFileWithMissingKeys() {
    String jsonData = '[{"Name":"Test1"}]'; // Value manquant
    String headers = 'Name;Value';
    String jsonKeys = 'Name;Value';
    String base64File = PPRO_FactureFlowCaller.generateFile(jsonData, headers, jsonKeys);
    Blob decoded = EncodingUtil.base64Decode(base64File);
    System.assert(decoded.toString().contains('Test1;'), 'La ligne doit contenir Test1 et une valeur vide');
}
    @isTest
static void testGetPicklistLabelNotFound() {
    String label = PPRO_FactureFlowCaller.getPicklistLabel('Account', 'Industry', 'UNKNOWN_VALUE');
    System.assertEquals('UNKNOWN_VALUE', label, 'Si le label n’existe pas, on retourne la valeur API');
}
}