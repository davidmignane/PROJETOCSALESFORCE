@isTest
private class PPRO_AssetsListController_Test {
    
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
            // 3) Création des comptes avec OwnerId = execUser.Id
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
            
            // 	PermissionSetAssignment[] permissionSets3 = ILI_Cls001_Factoty_TST.getPermissionSetAssignement(portalU.Id, permissionBypass);
            //insert permissionSets3;
            
        }
    }
    
    // -----------------------
    // TESTS
    // -----------------------
    @isTest
    static void testGetAccountsForUser() {
        User execUser = [SELECT id from user  where isActive = true  and FirstName = 'TestDavid' limit 1];
        system.debug('AJR testGetAccountsForUser '+ execUser);
        System.runAs(execUser) {
            Test.startTest();
            Set<Id> result = PPRO_AssetsListController.getAccountsForUser();
            Test.stopTest();
            System.assertEquals(2, result.size(), 'Le user doit être lié à 2 comptes via ACR.');
        }
    }
    
    @isTest
    static void testGetAssetsByAccounts() {
        User execUser = [SELECT id from user  where isActive = true  and FirstName = 'TestDavid' limit 1];
        account acc1 = [SELECT id from account limit 1];
        system.debug('AJR testGetAccountsForUser '+ execUser);
        System.runAs(execUser) {
            Test.startTest();
            List<Asset> result = PPRO_AssetsListController.getAssetsByAccounts(new Set<Id>{acc1.Id});
            Test.stopTest();
            System.assertEquals(1, result.size(), 'Le compte doit retourner 1 asset actif.');
        }
    }
    
    @isTest
    static void testIsUserMultiEF() {
        User execUser = [SELECT id from user  where isActive = true  and FirstName = 'TestDavid' limit 1];
        system.debug('AJR testGetAccountsForUser '+ execUser);
        System.runAs(execUser) {
            Test.startTest();
            Boolean result = PPRO_AssetsListController.isUserMultiEF();
            Test.stopTest();
            System.assertEquals(false, result, 'Initialement MultiEF = false avant update.');
        }
    }
    
    @isTest
    static void testGetEFDataForUser() {
        User execUser = [SELECT id from user  where isActive = true  and FirstName = 'TestDavid' limit 1];
        system.debug('AJR testGetAccountsForUser '+ execUser);
        System.runAs(execUser) {
            Test.startTest();
            List<Asset> result = PPRO_AssetsListController.getEFDataForUser();
            Test.stopTest();
            System.assertEquals(1, result.size(), 'Doit retourner les assets car totalEF >= 1.');
        }
    }
    
    @isTest
    static void testUpdateUserEFStatus() {
        User execUser = [SELECT id from user  where isActive = true  and FirstName = 'TestDavid' limit 1];
        System.runAs(execUser) {
            Test.startTest();
            PPRO_AssetsListController.updateUserEFStatus();
            Test.stopTest();
            
            User updated = [SELECT PPRO_MultiEF__c FROM User WHERE Id = :execUser.Id];
            System.assertEquals(true, updated.PPRO_MultiEF__c, 'Doit passer à TRUE car totalEF > 1.');
        }
    }
    
    @isTest
    static void testHasCustomPermission() {
        User execUser = [SELECT id from user  where isActive = true  and FirstName = 'TestDavid' limit 1];
        system.debug('AJR testGetAccountsForUser '+ execUser);
        System.runAs(execUser) {
            Test.startTest();
            Boolean result = PPRO_AssetsListController.hasCustomPermission();
            Test.stopTest();
            System.assertNotEquals(null, result, 'La méthode ne doit jamais retourner null.');
        }
    }
}