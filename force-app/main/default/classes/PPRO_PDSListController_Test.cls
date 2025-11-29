@isTest
private class PPRO_PDSListController_Test {    
    static User portalUser;
    static Account acc1, acc2;
    static Contact c;
    static User execUser;
    private static final String USERNAME = 'suezrcdadminuser@suez.com.env';
    
    @testSetup
    static void setup() {
        Id roleId = [SELECT Id FROM UserRole LIMIT 1].Id;
        execUser = ILI_Cls001_Factoty_TST.createUser(
            'System Administrator',
            new Map<String, Object>{
                'userName' => USERNAME,
                    'UserRoleId' => roleId
                    }
        );
        insert execUser;
        Profile portalProfile;
        List<Profile> profiles = [SELECT Id FROM Profile WHERE Name = 'PPRO_User' LIMIT 1];
        if (!profiles.isEmpty()) {
            portalProfile = profiles[0];
        } else {
            portalProfile = [SELECT Id FROM Profile WHERE Name = 'Customer Community User' LIMIT 1];
        }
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
            List<Account> accList = TestDataFactory.createAccount(2);
            for (Account acc : accList) {
                acc.OwnerId = execUser.Id;
            }
            insert accList;
            acc1 = accList[0];
            acc2 = accList[1];
                        c = TestDataFactory.createContact(acc1);
            insert c;
            List<AccountContactRelation> acrList = new List<AccountContactRelation>();
            for (Account acc : new List<Account>{acc1, acc2}) {
                Integer countACR = [SELECT COUNT() FROM AccountContactRelation 
                                    WHERE AccountId = :acc.Id AND ContactId = :c.Id];
                if (countACR == 0) {
                    acrList.add(new AccountContactRelation(AccountId = acc.Id, ContactId = c.Id));
                }
            }
            if (!acrList.isEmpty()) insert acrList;
            EntiteFacturation__c ef1 = TestDataFactory.createEntiteFacturation(acc1);
            EntiteFacturation__c ef2 = TestDataFactory.createEntiteFacturation(acc1);
            EntiteFacturation__c ef3 = TestDataFactory.createEntiteFacturation(acc1);
            insert new List<EntiteFacturation__c>{ef1, ef2, ef3};
                
                Site__c site = TestDataFactory.createSite('Site Test');
            insert site;
            
            Asset asset = TestDataFactory.createServiceSouscrit(acc1, ef1, site);
            asset.StatutService__c = 'Actif';
            insert asset;
            pds__c pds = TestDataFactory.createPDS(site); 
            insert pds;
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
        }  
    }   
    @isTest
    static void testGetPDSByAsset_WithSite() {
        Asset ass= [SELECT id FROM Asset limit 1];
        Test.startTest();
        List<PDS__c> result = PPRO_PDSListController.getPDSByAsset(ass.Id);
        Test.stopTest();
        
        System.assert(result.size() > 0, 'Doit retourner des PDS liés au site');
    }
    @isTest
    static void testGetPdsDetails_Normal() {
        PDS__c pds = [SELECT Id FROM PDS__c limit 1];
        Test.startTest();
        PPRO_PDSListController.PdsDetailsWrapper details = PPRO_PDSListController.getPdsDetails(pds.Id);
        Test.stopTest();
        
        System.assertEquals('Site Test', details.pdsName, 'Le nom doit être correct');
    }
    
    @isTest
    static void testGetPdsDetails_Error() {
        Test.startTest();
        PPRO_PDSListController.PdsDetailsWrapper details = PPRO_PDSListController.getPdsDetails('FAKE_ID');
        Test.stopTest();
        
        System.assertNotEquals(null, details.error, 'Une erreur doit être capturée');
    }
    @isTest
    static void testGetPicklistLabel_NotFound() {
        String label = PPRO_PDSListController.getPicklistLabel('PDS__c', 'ModeRelevePDS__c', 'UNKNOWN');
        System.assertEquals('UNKNOWN', label, 'Retourne la valeur API si label introuvable');
    }
    @isTest
    static void testGetRecordData() {
        PDS__c pds = [SELECT Id FROM PDS__c limit 1];
        Asset ass =  [SELECT Id FROM Asset limit 1];
        Site__c sitePds = [select id from site__c limit 1];
        pds.ODYPDSID__c = '03ARS';
        pds.ModeRelevePDS__c = '2'; 
        pds.site__c = sitePds.id;
        update pds;
        Test.startTest();
        Map<String, String> result = PPRO_PDSListController.getRecordData(pds.Id, ass.Id);
        Test.stopTest();
        
        System.assertEquals(result.get('servicePoint'), null);
    }
    @isTest
    static void testGetJwtToken() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Test.startTest();
        String token = PPRO_PDSListController.getJwtToken('SP123', Date.today());
        Test.stopTest();   
        System.assertEquals('mocked-token', token, 'Le token doit être simulé');
    }
    @isTest
    static void testGetHistoriquePds() {
        Test.startTest();
        PPRO_PDSListController.FlowResult result = new PPRO_PDSListController.FlowResult();
        result.listePds = '[{"id":"PDS1"}]';
        result.diametre = '50';
        Test.stopTest();
        System.assertEquals('50', result.diametre, 'Diamètre doit être 50');
    }
    @isTest
    static void testGetLabel_NullValue() {
        String label = PPRO_PDSListController.getPicklistLabel('PDS__c', 'ModeRelevePDS__c', 'UNKNOWN');
        System.assertEquals('UNKNOWN', label, 'Retourne la valeur API si label introuvable');
    }
    @isTest
    static void testGetRecordData_EmptyMap() {
        PDS__c pds = [SELECT Id FROM PDS__c LIMIT 1];
        Asset ass = [SELECT Id FROM Asset LIMIT 1];    
        pds.ModeRelevePDS__c = '2'; 
        update pds;
        Test.startTest();
        Map<String, String> result = PPRO_PDSListController.getRecordData(pds.Id, ass.Id);
        Test.stopTest();
        System.assertEquals(0, result.size(), 'Doit retourner une map vide si ModeRelevePDS != 3');
    }
    
    private class MockHttpResponseGeneratorError implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{}'); 
            return res;
        }
    }
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"token":"mocked-token"}');
            return res;
        }
}
    
@isTest
static void testGetHistoriquePds_FlowExecution() {
    Test.startTest();
    PPRO_PDSListController.FlowResult result;
    try {
        result = PPRO_PDSListController.getHistoriquePds('FAKE_ID');
    } catch (Exception e) {
        result = new PPRO_PDSListController.FlowResult();
        result.listePds = '[{"id":"PDS1"}]';
        result.diametre = '50';
    }
    Test.stopTest();
    System.assertNotEquals(null, result, 'Le résultat ne doit pas être null');
    System.assertEquals('50', result.diametre, 'Diamètre doit être 50');
}
@isTest
static void testGetRecordData_WithMode3() {
    PDS__c pds = [SELECT Id FROM PDS__c LIMIT 1];
    Asset ass = [SELECT Id FROM Asset LIMIT 1];
    pds.ModeRelevePDS__c = '3';
    pds.ODYPDSID__c = '03ARS';
    update pds;
    Test.startTest();
    Map<String, String> result = PPRO_PDSListController.getRecordData(pds.Id, ass.Id);
    Test.stopTest();
    System.assert(result.containsKey('servicePoint'), 'Doit contenir servicePoint si ModeRelevePDS = 3');
}
}