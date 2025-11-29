/**
* @description       : 
* @author            : Amal Jridi
* @group             : 
* @last modified on  : 13-08-2025
* @last modified by  : Amal Jridi
* @AJR -362315- Portail
**/
// ========================================================================================================
// * Organisation   :     Portail Pro
// * File Name      :     PPRO_HandleConsommationTest.cls
// * Description    :     Requête pour LWC consommation
// * Source         :     appelé depuis LWC 
// * Date           :     13/08/2025
// * Author         :     Amal Jridi
// ========================================================================================================

@isTest
public class PPRO_HandleConsommation_Test {
    
    @isTest
    static void testGetRecordData() {
        // Création des données de test
        Account acc = PPRO_TestDataFactory.createTestAccount();
        Site__c site = PPRO_TestDataFactory.createTestSite();
        EntiteFacturation__c ef = PPRO_TestDataFactory.createEntiteFacturation(acc.Id);
        
        // Création d’un PDS avec ModeRelevePDS__c = '3' 
        pds__c pds = new pds__c(
            Name = 'Test PDS',
            ModeRelevePDS__c = '3',
            ODYPDSID__c = '123456',
            Site__c = site.Id
        );
        insert pds;
        
        // Création d’un Asset actif lié au site
        Asset asset = new Asset(
            Name = 'Test Asset',
            EntiteFacturation__c = ef.Id,
            Site__c = site.Id,
            StatutService__c = 'Actif',
            ODYCompteID__c = 'ODY123',
            AccountId = acc.Id
        );
        insert asset;
        
        DateTime createdDate = DateTime.newInstance(2025, 8, 15, 12, 0, 0);
        System.Test.setCreatedDate(asset.Id, createdDate);
        Test.startTest();
        Map<String, String> result = PPRO_HandleConsommation.getRecordData(pds.Id);
        Test.stopTest();
        
        System.assertEquals('98123456', result.get('servicePoint'), 'Le servicePoint doit être correctement formaté');
        System.assertEquals('2025-08-15', result.get('contractDate'), 'La date de contrat doit correspondre à la date de création de l’asset');
    }
    @isTest
    static void testGetRecordData_ModeReleveNot3() {
        Account acc = PPRO_TestDataFactory.createTestAccount();
        Site__c site = PPRO_TestDataFactory.createTestSite();
        EntiteFacturation__c ef = PPRO_TestDataFactory.createEntiteFacturation(acc.Id);
        
        pds__c pds = new pds__c(
            Name = 'PDS Mode 2',
            ModeRelevePDS__c = '2',
            ODYPDSID__c = '654321',
            Site__c = site.Id
        );
        insert pds;
        
        Map<String, String> result = PPRO_HandleConsommation.getRecordData(pds.Id);
        System.assertEquals(0, result.size(), 'La map doit être vide si ModeReleve ≠ 3');
    }
    @isTest
    static void testGetRecordData_NoActiveAsset() {
        Account acc = PPRO_TestDataFactory.createTestAccount();
        Site__c site = PPRO_TestDataFactory.createTestSite();
        EntiteFacturation__c ef = PPRO_TestDataFactory.createEntiteFacturation(acc.Id);
        
        pds__c pds = new pds__c(
            Name = 'PDS sans asset actif',
            ModeRelevePDS__c = '3',
            ODYPDSID__c = '111222',
            Site__c = site.Id
        );
        insert pds;
        
        // Asset inactif
        Asset asset = new Asset(
            Name = 'Asset Inactif',
            EntiteFacturation__c = ef.Id,
            Site__c = site.Id,
            StatutService__c = 'Inactif', 
            ODYCompteID__c = 'ODY000',
            AccountId = acc.Id
        );
        insert asset;
        
        Map<String, String> result = PPRO_HandleConsommation.getRecordData(pds.Id);
        System.assertEquals(0, result.size(), 'La map doit être vide si aucun asset actif n’est trouvé');
    }
    
    @isTest
    static void testGetSiteDetails() {
        Test.startTest();
        Site__c site = PPRO_TestDataFactory.createTestSite();
        PDS__c pds = PPRO_TestDataFactory.createTestPds(site.id);
        //PDS__c  idPds = [Select id from PDS__c Limit 1];
        Map<String, String> result = PPRO_HandleConsommation.getSiteDetails(pds.id);
        Test.stopTest();
        
        System.assertEquals('Test Site', result.get('siteName'));
    }
    
    @isTest
    static void testGetJwtToken() {
        String servicePoint = '98123456';
        Date contractDate = Date.today().addDays(-30);
        
        Test.setMock(HttpCalloutMock.class, new PPRO_MockHttpResponseGenerator());
        
        Test.startTest();
        String token = PPRO_HandleConsommation.getJwtToken(servicePoint, contractDate);
        Test.stopTest();
        
        System.assertNotEquals(null, token);
    }
    
    @isTest
    static void testGenerateFile() {
        String jsonPds = '[{"horodateReleve":"2025-08-08","typeReleve":"Manual","sourceReleve":"Source1","index":"100","consommation":"50"}]';
        String headers = 'Date;Mode;Index;Consommation';
        
        String base64Content = PPRO_HandleConsommation.generateFile(jsonPds, headers);
        System.assertNotEquals(null, base64Content);
    }

    @isTest
static void testGetJwtToken_WithMock() {
    String servicePoint = '98123456';
    Date contractDate = Date.today().addDays(-30);

    Test.setMock(HttpCalloutMock.class, new PPRO_MockHttpResponseGenerator());

    Test.startTest();
    String token = PPRO_HandleConsommation.getJwtToken(servicePoint, contractDate);
    Test.stopTest();

    System.assertEquals('mocked-jwt-token', token, 'Le token JWT doit correspondre à la valeur mockée');
}

}