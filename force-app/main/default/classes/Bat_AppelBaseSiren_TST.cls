@isTest
public class Bat_AppelBaseSiren_TST {
    
    private static Id getRecordTypeId(String developerName) {
        return [SELECT Id FROM RecordType WHERE DeveloperName = :developerName LIMIT 1].Id;
    } 
    @isTest
    static void testStartMethod() {
        
        Id recordTypeId = getRecordTypeId('EntrepriseCollectivite');
        List<Transcodification__c> transcos = new List<Transcodification__c>();
        transcos.add(new Transcodification__c(Type__c = 'SegmentationCodeNaf', input1__c = 'input1', output1__c = 'output1', output2__c = 'output2'));
        transcos.add(new Transcodification__c(Type__c = 'CatJuridiquePublicPrive', input1__c = 'input2', output1__c = 'output3', output2__c = 'output4'));
        transcos.add(new Transcodification__c(Type__c = 'NafPmSegmentationGc', input1__c = 'input3', input2__c = 'input4', output1__c = 'output5'));
        transcos.add(new Transcodification__c(Type__c = 'ClasseClientNafCatJuridique', input1__c = '6832A', input2__c = 'Public - Administration', output1__c = 'Administrations'));
        insert transcos;
        
        List<Account> accounts = new List<Account>();
        accounts.add(new Account(Name = 'Test Account', Siret__c = '31468642900098', RecordTypeId = getRecordTypeId('EntrepriseCollectivite')));
        accounts.add(new Account(Name = 'Test2 Account',Siret__c = '31468642900098', RecordTypeId = getRecordTypeId('EntrepriseCollectivite')));
        
        insert accounts;
        
        Test.startTest();
        Bat_AppelBaseSiren batch = new Bat_AppelBaseSiren();
        Database.QueryLocator ql = batch.start(null);
        System.assertNotEquals(null, ql);
        Test.stopTest();
    }
    
    
    @isTest
    static void testFinishMethod() {
        Bat_AppelBaseSiren batch = new Bat_AppelBaseSiren();
        batch.s = 'ODY ID; Name; AccountID; Siret; Status\n1; Test Account; 001; 12345678901234; Success\n';
        batch.e = '1234566; Name; AccountID; Siret;Status\n1;Test2 Account;002; erreur 429\n';
        Test.startTest();
        batch.finish(null);
        Test.stopTest();
        ContentVersion cve = [SELECT Id, Title FROM ContentVersion WHERE Title LIKE 'Compte_429%' Limit 1];
        System.assertNotEquals(null, cve);
        ContentVersion cv = [SELECT Id, Title FROM ContentVersion WHERE Title LIKE 'Rapport_Hebdomadaire_Comptes%' Limit 1];
        System.assertNotEquals(null, cv);
    }
    
    
    
    
    @isTest
    static void testFlowWithHttpCallout() {
        List<Transcodification__c> transcos = new List<Transcodification__c>();
        transcos.add(new Transcodification__c(Type__c = 'SegmentationCodeNaf', input1__c = '6832A', output1__c = 'activités immobilières', output2__c = 'L_Administration d\'immeubles et autres biens immobiliers'));
        transcos.add(new Transcodification__c(Type__c = 'CatJuridiquePublicPrive', input1__c = '7210', output1__c = 'Commune et commune nouvelle', output2__c = 'Public - Administration'));
        transcos.add(new Transcodification__c(Type__c = 'NafPmSegmentationGc', input1__c = '6832A', input2__c = 'Public - Administration', output1__c = 'Administration'));
        transcos.add(new Transcodification__c(Type__c = 'ClasseClientNafCatJuridique', input1__c = '6832A', input2__c = 'Public - Administration', output1__c = 'Administrations'));
        insert transcos;
        
        
        List<Account> accounts = new List<Account>();
        accounts.add(new Account(
            Name = 'Test3 Account',
            Siret__c = '31468642900098',
            RecordTypeId = getRecordTypeId('EntrepriseCollectivite'),
            CodeNAF__c = '6832A',
            Code_categorie_juridique__c = '7210',
            Statut_SIRET__c = 'A siretiser',
            Tech_appelSiren__c = false
            
        ));
       
        
        insert accounts;
        
        
        for (Account acc : accounts) {
            acc.VerificationSiretisation__c = ''; 
            acc.Copropriete__c = False;    
            acc.Statut_SIRET__c = 'A siretiser';
        }
        update accounts;
        
        
        
        
        
        Test.setMock(HttpCalloutMock.class, new FlowHttpMock());
        Bat_AppelBaseSiren batch = new Bat_AppelBaseSiren();
        
        Test.startTest();
        Database.executeBatch(batch, 10);
        Test.stopTest();
        
    }
    @isTest
    static void testFlowWithHttpCallout2() {
        List<Transcodification__c> transcos = new List<Transcodification__c>();
        transcos.add(new Transcodification__c(Type__c = 'SegmentationCodeNaf', input1__c = '6832A', output1__c = 'activités immobilières', output2__c = 'L_Administration d\'immeubles et autres biens immobiliers'));
        transcos.add(new Transcodification__c(Type__c = 'CatJuridiquePublicPrive', input1__c = '7210', output1__c = 'Commune et commune nouvelle', output2__c = 'Public - Administration'));
        transcos.add(new Transcodification__c(Type__c = 'NafPmSegmentationGc', input1__c = '6832A', input2__c = 'Public - Administration', output1__c = 'Administration'));
        transcos.add(new Transcodification__c(Type__c = 'ClasseClientNafCatJuridique', input1__c = '6832A', input2__c = 'Public - Administration', output1__c = 'Agriculteur'));
        insert transcos;
        
        
        List<Account> accounts = new List<Account>();
        accounts.add(new Account(
            Name = 'Test3 Account',
            Siret__c = '31468642900098',
            RecordTypeId = getRecordTypeId('EntrepriseCollectivite'),
            CodeNAF__c = '6832A',
            Code_categorie_juridique__c = '7210',
            Statut_SIRET__c = 'A siretiser',
            Tech_appelSiren__c = false
            
        ));
       
        
        insert accounts;
        
        
        for (Account acc : accounts) {
            acc.VerificationSiretisation__c = ''; 
            acc.Copropriete__c = False;    
            acc.Statut_SIRET__c = 'A siretiser';
        }
        update accounts;
        
        
        
        
        
        Test.setMock(HttpCalloutMock.class, new FlowHttpMock());
        Bat_AppelBaseSiren batch = new Bat_AppelBaseSiren();
        
        Test.startTest();
        Database.executeBatch(batch, 10);
        Test.stopTest();
        
    }
    @isTest
    static void testFlowWithHttpCallout3() {
        List<Transcodification__c> transcos = new List<Transcodification__c>();
        transcos.add(new Transcodification__c(Type__c = 'SegmentationCodeNaf', input1__c = '6832A', output1__c = 'activités immobilières', output2__c = 'L_Administration d\'immeubles et autres biens immobiliers'));
        transcos.add(new Transcodification__c(Type__c = 'CatJuridiquePublicPrive', input1__c = '7210', output1__c = 'Commune et commune nouvelle', output2__c = 'Public - Administration'));
        transcos.add(new Transcodification__c(Type__c = 'NafPmSegmentationGc', input1__c = '6832A', input2__c = 'Public - Administration', output1__c = 'Administration'));
        transcos.add(new Transcodification__c(Type__c = 'ClasseClientNafCatJuridique', input1__c = '6832A', input2__c = 'Public - Administration', output1__c = 'Client de passage (forain, navire, ...)'));
        insert transcos;
        
        
        List<Account> accounts = new List<Account>();
        accounts.add(new Account(
            Name = 'Test3 Account',
            Siret__c = '31468642900098',
            RecordTypeId = getRecordTypeId('EntrepriseCollectivite'),
            CodeNAF__c = '6832A',
            Code_categorie_juridique__c = '7210',
            Statut_SIRET__c = 'A siretiser',
            Tech_appelSiren__c = false
            
        ));
       
        
        insert accounts;
        
        
        for (Account acc : accounts) {
            acc.VerificationSiretisation__c = ''; 
            acc.Copropriete__c = False;    
            acc.Statut_SIRET__c = 'A siretiser';
        }
        update accounts;
        
        
        
        
        
        Test.setMock(HttpCalloutMock.class, new FlowHttpMock());
        Bat_AppelBaseSiren batch = new Bat_AppelBaseSiren();
        
        Test.startTest();
        Database.executeBatch(batch, 10);
        Test.stopTest();
        
    }
    @isTest
    static void testFlowWithHttpCallout4() {
        List<Transcodification__c> transcos = new List<Transcodification__c>();
        transcos.add(new Transcodification__c(Type__c = 'SegmentationCodeNaf', input1__c = '6832A', output1__c = 'activités immobilières', output2__c = 'L_Administration d\'immeubles et autres biens immobiliers'));
        transcos.add(new Transcodification__c(Type__c = 'CatJuridiquePublicPrive', input1__c = '7210', output1__c = 'Commune et commune nouvelle', output2__c = 'Public - Administration'));
        transcos.add(new Transcodification__c(Type__c = 'NafPmSegmentationGc', input1__c = '6832A', input2__c = 'Public - Administration', output1__c = 'Administration'));
        transcos.add(new Transcodification__c(Type__c = 'ClasseClientNafCatJuridique', input1__c = '6832A', input2__c = 'Public - Administration', output1__c = 'Particulier'));
        insert transcos;
        
        
        List<Account> accounts = new List<Account>();
        accounts.add(new Account(
            Name = 'Test3 Account',
            Siret__c = '31468642900098',
            RecordTypeId = getRecordTypeId('EntrepriseCollectivite'),
            CodeNAF__c = '6832A',
            Code_categorie_juridique__c = '7210',
            Statut_SIRET__c = 'A siretiser',
            Tech_appelSiren__c = false
            
        ));
       
        
        insert accounts;
        
        
        for (Account acc : accounts) {
            acc.VerificationSiretisation__c = ''; 
            acc.Copropriete__c = False;    
            acc.Statut_SIRET__c = 'A siretiser';
        }
        update accounts;
        
        
        
        
        
        Test.setMock(HttpCalloutMock.class, new FlowHttpMock());
        Bat_AppelBaseSiren batch = new Bat_AppelBaseSiren();
        
        Test.startTest();
        Database.executeBatch(batch, 10);
        Test.stopTest();
        
    } 
    
    @isTest
    static void testFlowWithHttpCallout5() {
        List<Transcodification__c> transcos = new List<Transcodification__c>();
        transcos.add(new Transcodification__c(Type__c = 'SegmentationCodeNaf', input1__c = '6832A', output1__c = 'activités immobilières', output2__c = 'L_Administration d\'immeubles et autres biens immobiliers'));
        transcos.add(new Transcodification__c(Type__c = 'CatJuridiquePublicPrive', input1__c = '7210', output1__c = 'Commune et commune nouvelle', output2__c = 'Public - Administration'));
        transcos.add(new Transcodification__c(Type__c = 'NafPmSegmentationGc', input1__c = '6832A', input2__c = 'Public - Administration', output1__c = 'Administration'));
        transcos.add(new Transcodification__c(Type__c = 'ClasseClientNafCatJuridique', input1__c = '6832A', input2__c = 'Public - Administration', output1__c = 'Collectivité'));
        insert transcos;
        
        
        List<Account> accounts = new List<Account>();
        accounts.add(new Account(
            Name = 'Test3 Account',
            Siret__c = '31468642900098',
            RecordTypeId = getRecordTypeId('EntrepriseCollectivite'),
            CodeNAF__c = '6832A',
            Code_categorie_juridique__c = '7210',
            Statut_SIRET__c = 'A siretiser',
            Tech_appelSiren__c = false
            
        ));
       
        
        insert accounts;
        
        
        for (Account acc : accounts) {
            acc.VerificationSiretisation__c = ''; 
            acc.Copropriete__c = False;    
            acc.Statut_SIRET__c = 'A siretiser';
        }
        update accounts;
        
        
        
        
        
        Test.setMock(HttpCalloutMock.class, new FlowHttpMock());
        Bat_AppelBaseSiren batch = new Bat_AppelBaseSiren();
        
        Test.startTest();
        Database.executeBatch(batch, 10);
        Test.stopTest();
        
    }
    @isTest
    static void testFlowWithHttpCallout6() {
        List<Transcodification__c> transcos = new List<Transcodification__c>();
        transcos.add(new Transcodification__c(Type__c = 'SegmentationCodeNaf', input1__c = '6832A', output1__c = 'activités immobilières', output2__c = 'L_Administration d\'immeubles et autres biens immobiliers'));
        transcos.add(new Transcodification__c(Type__c = 'CatJuridiquePublicPrive', input1__c = '7210', output1__c = 'Commune et commune nouvelle', output2__c = 'Public - Administration'));
        transcos.add(new Transcodification__c(Type__c = 'NafPmSegmentationGc', input1__c = '6832A', input2__c = 'Public - Administration', output1__c = 'Administration'));
        transcos.add(new Transcodification__c(Type__c = 'ClasseClientNafCatJuridique', input1__c = '6832A', input2__c = 'Public - Administration', output1__c = 'Professionnel'));
        insert transcos;
        
        
        List<Account> accounts = new List<Account>();
        accounts.add(new Account(
            Name = 'Test3 Account',
            Siret__c = '31468642900098',
            RecordTypeId = getRecordTypeId('EntrepriseCollectivite'),
            CodeNAF__c = '6832A',
            Code_categorie_juridique__c = '7210',
            Statut_SIRET__c = 'A siretiser',
            Tech_appelSiren__c = false
            
        ));
       
        
        insert accounts;
        
        
        for (Account acc : accounts) {
            acc.VerificationSiretisation__c = ''; 
            acc.Copropriete__c = False;    
            acc.Statut_SIRET__c = 'A siretiser';
        }
        update accounts;
        
        
        
        
        
        Test.setMock(HttpCalloutMock.class, new FlowHttpMock());
        Bat_AppelBaseSiren batch = new Bat_AppelBaseSiren();
        
        Test.startTest();
        Database.executeBatch(batch, 10);
        Test.stopTest();
        
    }
    
    @isTest
    static void testFlowWithHttpCallout7() {
        List<Transcodification__c> transcos = new List<Transcodification__c>();
        transcos.add(new Transcodification__c(Type__c = 'SegmentationCodeNaf', input1__c = '6832A', output1__c = 'activités immobilières', output2__c = 'L_Administration d\'immeubles et autres biens immobiliers'));
        transcos.add(new Transcodification__c(Type__c = 'CatJuridiquePublicPrive', input1__c = '7210', output1__c = 'Commune et commune nouvelle', output2__c = 'Public - Administration'));
        transcos.add(new Transcodification__c(Type__c = 'NafPmSegmentationGc', input1__c = '6832A', input2__c = 'Public - Administration', output1__c = 'Administration'));
        transcos.add(new Transcodification__c(Type__c = 'ClasseClientNafCatJuridique', input1__c = '6832A', input2__c = 'Public - Administration', output1__c = 'Syndic (gestionnaire d\'immeuble)'));
        insert transcos;
        
        
        List<Account> accounts = new List<Account>();
        accounts.add(new Account(
            Name = 'Test3 Account',
            Siret__c = '31468642900098',
            RecordTypeId = getRecordTypeId('EntrepriseCollectivite'),
            CodeNAF__c = '6832A',
            Code_categorie_juridique__c = '7210',
            Statut_SIRET__c = 'A siretiser',
            Tech_appelSiren__c = false
            
        ));
       
        
        insert accounts;
        
        
        for (Account acc : accounts) {
            acc.VerificationSiretisation__c = ''; 
            acc.Copropriete__c = False;    
            acc.Statut_SIRET__c = 'A siretiser';
        }
        update accounts;
        
        
        
        
        
        Test.setMock(HttpCalloutMock.class, new FlowHttpMock());
        Bat_AppelBaseSiren batch = new Bat_AppelBaseSiren();
        
        Test.startTest();
        Database.executeBatch(batch, 10);
        Test.stopTest();
        
    }
        @isTest
    static void testFlowWithHttpCallout8() {
        List<Transcodification__c> transcos = new List<Transcodification__c>();
        transcos.add(new Transcodification__c(Type__c = 'SegmentationCodeNaf', input1__c = '6832A', output1__c = 'activités immobilières', output2__c = 'L_Administration d\'immeubles et autres biens immobiliers'));
        transcos.add(new Transcodification__c(Type__c = 'CatJuridiquePublicPrive', input1__c = '7210', output1__c = 'Commune et commune nouvelle', output2__c = 'Public - Administration'));
        transcos.add(new Transcodification__c(Type__c = 'NafPmSegmentationGc', input1__c = '6832A', input2__c = 'Public - Administration', output1__c = 'Administration'));
        transcos.add(new Transcodification__c(Type__c = 'ClasseClientNafCatJuridique', input1__c = '6832A', input2__c = 'Public - Administration', output1__c = 'Contrat DSP'));
        insert transcos;
        
        
        List<Account> accounts = new List<Account>();
        accounts.add(new Account(
            Name = 'Test3 Account',
            Siret__c = '31468642900098',
            RecordTypeId = getRecordTypeId('EntrepriseCollectivite'),
            CodeNAF__c = '6832A',
            Code_categorie_juridique__c = '7210',
            Statut_SIRET__c = 'A siretiser',
            Tech_appelSiren__c = false
            
        ));
       
        
        insert accounts;
        
        
        for (Account acc : accounts) {
            acc.VerificationSiretisation__c = ''; 
            acc.Copropriete__c = False;    
            acc.Statut_SIRET__c = 'A siretiser';
        }
        update accounts;
        
        
        
        
        
        Test.setMock(HttpCalloutMock.class, new FlowHttpMock());
        Bat_AppelBaseSiren batch = new Bat_AppelBaseSiren();
        
        Test.startTest();
        Database.executeBatch(batch, 10);
        Test.stopTest();
        
    }
}