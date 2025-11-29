@isTest
public class BAT_SynchroEFParticulierTest {

    @testSetup static void setup(){
        
        // Create an admin user
        User u = new User(
            alias = 'admBatEF',
            CommunityNickName = 'AdminTest',
            email = 'admin.test@suez.com',
            emailencodingkey = 'UTF-8',
            firstname = 'Admin',
            lastname = 'TEST',
            languagelocalekey = 'fr',
            localesidkey = 'fr_FR',
            profileid = [SELECT id 
                         FROM Profile 
                         WHERE Name = 'System Administrator' 
                         OR Name = 'Administrateur système'].id,
            timezonesidkey = 'Europe/Paris',
            username = 'admin.test@suez.com'
        );
        insert u;
        
        // Add bypass PS
        List<String> psStringList = new List<String>{'PS_FLOW_AFTERSAVE_CUST_TRIG013_AU_EntiteFacturation', 'PS_Flow_EF', 'PS_Bypass_Flow_Interface'};
        List<PermissionSetAssignment> psToInsert = new List<PermissionSetAssignment>();
        for(String s : psStringList){
            id psId = [SELECT id FROM PermissionSet WHERE Name =: s].id;
            psToInsert.add(new PermissionSetAssignment(PermissionSetId = psId, 
                                                       AssigneeId = u.id));
        }
        insert psToInsert;
    }
    
    @isTest static void BAT_SynchroEFParticulierTest() {
        
        // Create an account
        Account a = TestDataFactory.createAccount();
        a.RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'Foyer' LIMIT 1].id;
        insert a;
        
        // Add some history
        a.RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'EntrepriseCollectivite' LIMIT 1].id;
        a.IdFiscal__c = '12345';
        a.TVAIntracommunautaire__c = 'FRA12345';
        update a;
        
        User u = [SELECT id FROM User WHERE alias = 'admBatEF']; // id =: UserInfo.getUserId()
        system.runAs(u){
            
            // Create an Entite de facturation
            List<EntiteFacturation__c> efList = TestDataFactory.entiteFacts(3);
            Integer i = 0;
            for(EntiteFacturation__c e : efList){
                e.Name = 'EF SynchroEF ' + i;
                e.CompteClient__c = a.id;
                e.TECH_SynchroStatus__c = 'OK';
                //e.TECH_Bypass__c = TRUE;
            }
            insert efList;
            
            // Insert the file
            ContentVersion cv = new ContentVersion(VersionData = Blob.valueOf(efList[0].id + '\r\n' + efList[1].id + '\r\n' + efList[2].id), 
                                                   PathOnClient = 'EFIdList.csv');
            insert cv;
            
            System.Test.startTest();
            BAT_SynchroEFParticulier b = new BAT_SynchroEFParticulier();   
            database.executebatch(b);
            System.Test.stopTest();
        }
        
        List<EntiteFacturation__c> efList = [SELECT id, TECH_SynchroStatus__c 
                                             FROM EntiteFacturation__c
                                             LIMIT 1];
        for(EntiteFacturation__c e : efList){
            system.assertEquals('A synchroniser', e.TECH_SynchroStatus__c);
        }
    }
}