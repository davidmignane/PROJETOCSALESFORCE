@isTest
public class Test_Bat_UpdateMensualiseEF {

    @testSetup
    static void setupData() {
        // Création d'entités de facturation
        Account a = TestDataFactory.createAccount();
        a.RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'EntrepriseCollectivite' LIMIT 1].id;
        a.ODY_Acteur_ID__c = null;
        insert a;
        
        List<EntiteFacturation__c> efList = new List<EntiteFacturation__c>();
        for (Integer i = 0; i < 5; i++) {
            efList.add(new EntiteFacturation__c(Name = 'EF ' + i, CompteClient__c = a.id));
        }
        insert efList;

        // Création d'Assets liés avec différents CompteMensualise__c
        List<Asset> assets = new List<Asset>();
        for (EntiteFacturation__c ef : efList) {
            assets.add(new Asset(
                Name = 'Asset Oui',
                EntiteFacturation__c = ef.Id,
                CompteMensualise__c = 'Oui'
            ));
            assets.add(new Asset(
                Name = 'Asset Non',
                EntiteFacturation__c = ef.Id,
                CompteMensualise__c = 'Non'
            ));
        }
        insert assets;
    }

    @isTest
    static void testBatchExecution() {
        Test.startTest();
        Bat_UpdateMensualiseEF batch = new Bat_UpdateMensualiseEF();
        Database.executeBatch(batch, 2);
        Test.stopTest();

       
        List<EntiteFacturation__c> updatedEFs = [
            SELECT Id, Mensualise__c FROM EntiteFacturation__c
        ];
        System.assert(updatedEFs.size() > 0, 'Des entités doivent être mises à jour');

        for (EntiteFacturation__c ef : updatedEFs) {
            System.assert(ef.Mensualise__c == 'O' || ef.Mensualise__c == 'N',
                'Mensualise__c doit être mis à jour à O ou N');
        }
    }
}