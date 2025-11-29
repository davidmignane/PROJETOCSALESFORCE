@isTest
public class BAT_AnalyseEFProTest {

    @testSetup static void setup(){
        
        // Create an account
        Account a = TestDataFactory.createAccount();
        a.RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'Foyer' LIMIT 1].id;
        insert a;
        
        // Add some history
        a.RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'EntrepriseCollectivite' LIMIT 1].id;
        update a;
        
        // Create an Entite de facturation
        List<EntiteFacturation__c> efList = TestDataFactory.entiteFacts(3);
        for(EntiteFacturation__c e : efList){
            e.CompteClient__c = a.id;
        }
        insert efList;
        
        // Insert the file
        ContentVersion cv = new ContentVersion(VersionData = Blob.valueOf(efList[0].id + '\r\n' + efList[1].id + '\r\n' + efList[2].id), 
                                               PathOnClient = 'EFIdList_B.csv');
        insert cv;
    }
    
    @isTest static void Bat_AnalyseEFProTest() {
        System.Test.startTest();
        Bat_AnalyseEFPro b = new Bat_AnalyseEFPro();   
        database.executebatch(b);
        System.Test.stopTest();
    }
}