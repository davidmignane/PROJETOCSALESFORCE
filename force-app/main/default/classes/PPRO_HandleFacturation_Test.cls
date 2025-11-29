@isTest
public class PPRO_HandleFacturation_Test {

    @testSetup
    static void setup() {
        Account acc = PPRO_TestDataFactory.createTestAccount();
        Site__c site = PPRO_TestDataFactory.createTestSite();
        EntiteFacturation__c ef = PPRO_TestDataFactory.createEntiteFacturation(acc.Id);
        Asset asset = PPRO_TestDataFactory.createTestAsset(ef.Id, site.Id, acc.Id);
        pds__c pds = PPRO_TestDataFactory.createTestPds(site.Id);
    }

    @isTest
    static void testGetSiteListT() {
        Asset testAsset = [SELECT Id, EntiteFacturation__c FROM Asset WHERE Name = 'Test Asset' LIMIT 1];

        Test.startTest();
        Map<String, String> result = PPRO_HandleFacturation.getSiteListT(testAsset.EntiteFacturation__c, testAsset.Id);
        Test.stopTest();

        System.assertEquals('Test Site', result.get('siteName'));
        System.assertEquals('TEST, SFDC', result.get('accountName'));
        System.assertEquals('MAT123', result.get('matricule'));
        System.assertEquals('Actif', result.get('status'));
        System.assertEquals('ODY123', result.get('refContrat'));
    }

    @isTest
    static void testGetPdsDetails() {
        pds__c testPds = [SELECT Id FROM pds__c WHERE Name = 'Test PDS' LIMIT 1];

        Test.startTest();
        Map<String, String> result = PPRO_HandleFacturation.getPdsDetails(testPds.Id);
        Test.stopTest();

        System.assertEquals('Fluide1', result.get('Fluide')); // Si getPicklistLabel renvoie la valeur API
        System.assertEquals('Radio-relevé', result.get('ModeReleve'));
        System.assertEquals('Supprimé', result.get('Etat'));
        System.assertEquals('Emplacement1', result.get('Emplacement'));
        System.assertEquals('100 m³', result.get('Conso'));
        System.assertEquals('Test PDS', result.get('Pdsname'));
        System.assertEquals('Test Site', result.get('SiteName'));
        System.assertEquals('MAT123', result.get('Matricule'));
    }

    @isTest
    static void testGenerateFile() {
        PPRO_HandleFacturation.Facture testFacture = new PPRO_HandleFacturation.Facture();
        testFacture.idDocument = '12345';
        testFacture.dateFinalisation = '2025-04-22';
        testFacture.montantTtcRestantDu = 100.00;
        testFacture.montantTtcFacture = 200.00;
        testFacture.statut = 'Payée';
        testFacture.dateEcheance = '2025-04-22';

        List<PPRO_HandleFacturation.Facture> factures = new List<PPRO_HandleFacturation.Facture>{ testFacture };
        String jsonFactures = JSON.serialize(factures);
        String headers = 'N° de facture;Date de facture;Montant TTC;Montant restant;Statut;Date d\'échéance';

        Test.startTest();
        String result = PPRO_HandleFacturation.generateFile(jsonFactures, headers);
        Test.stopTest();

        System.assertNotEquals(null, result);
        String decodedContent = EncodingUtil.base64Decode(result).toString();
        System.assert(decodedContent.contains(headers));
        System.assert(decodedContent.contains('12345;2025-04-22;200.00;100.00;Payée;2025-04-22'));
    }
}