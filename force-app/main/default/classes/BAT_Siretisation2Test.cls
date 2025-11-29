/**
 * @description       : 
 * @author            : siwar ben hamida
 * @group             : 
 * @last modified on  : 11-20-2024
 * @last modified by  : siwar ben hamida
**/
@isTest
public class BAT_Siretisation2Test {
 private static final String USERNAME = 'suezrcdadminuser@suez.com.env';
    @testSetup
    static void setupTestData() {
       User execUser = ILI_Cls001_Factoty_TST.createUser ('System Administrator', new Map<String, Object>{'userName'=>USERNAME});
      
        insert execUser;
        PermissionSet ps = new PermissionSet();
        String[] permissionBypass = new String[]{
            'PS_Demande_Bypass_VR','PS_EF_ByPass_VR','PS_Interlocuteur_Bypass_VR',
            'PS_Compte_Bypass_VR','PS_Flow_Compte','PS_Flow_Demande','PS_Global_FullAccess',
            'PS_Flow_EF','PS_Flow_Interlocuteur','PS_InterlocuteurPrincipal_ByPass_Flow'};
        PermissionSetAssignment[] permissionSets = ILI_Cls001_Factoty_TST.getPermissionSetAssignement(execUser.Id,permissionBypass);
        insert permissionSets;
        System.runAs(execUser){
        List<Transcodification__c> transcoList = new List<Transcodification__c>{
            new Transcodification__c(Type__c = 'SegmentationCodeNaf', input1__c = '8411Z', output1__c = 'outputSegmentation1', output2__c = 'outputNAF1'),
            new Transcodification__c(Type__c = 'CatJuridiquePublicPrive', input1__c = '7210', output1__c = 'outputJuridique1', output2__c = 'Public - Administration'),
            new Transcodification__c(Type__c = 'NafPmSegmentationGc', input1__c = '8411Z', input2__c = 'Public - Administration', output1__c = 'outputSegGC1')
        };
        insert transcoList;

       
        List<Account> accList = TestDataFactory.createAccount(6);
        accList[0].Siret__c = '21920036700015';
        accList[1].Siret__c = '21920036700015';
        accList[2].Siret__c = null;
        accList[3].Siret__c = '1234567';
        insert accList;

        
        List<EntiteFacturation__c> entiteList = new List<EntiteFacturation__c>{
            new EntiteFacturation__c(CompteClient__c = accList[0].Id, ODYCompteID__c = '1260612222', Siret__c = '21920036700015'),
                new EntiteFacturation__c(CompteClient__c = accList[1].Id, ODYCompteID__c = '9428710567', Siret__c = '58214281600294'),
                new EntiteFacturation__c(CompteClient__c = accList[2].Id, ODYCompteID__c = '6642120000', Siret__c = '51147030400011'),
                new EntiteFacturation__c(CompteClient__c = accList[3].Id, ODYCompteID__c = '9839220000', Siret__c = '21920036700015')
                
            
        };
        insert entiteList;

        
        }
    }

    @isTest
    static void testBatchExecution() {
       
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Test.startTest();
        
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('ListeComptesOdysseeSENEO');  
        mock.setStatusCode(200);
        mock.setHeader('Content-Type', 'text/csv');
        
        String csvContent = '1260612222,21920036700015\nODY456,Value2';
        
        
        Test.setMock(HttpCalloutMock.class, mock);
        
        BAT_Siretisation2 batchJob = new BAT_Siretisation2();
        Database.executeBatch(batchJob, 10);

        Test.stopTest();
        List<Account> updatedAccounts = [SELECT Siret__c, CodeNAF__c, ActiviteJuridiqueNAF__c, Segmentation__c,
                                         Code_categorie_juridique__c, Categorie_juridique__c, Public_prive__c,
                                         Segmentation_GC__c, VerificationSiretisation__c
                                         FROM Account
                                         WHERE Id IN (SELECT CompteClient__c FROM EntiteFacturation__c)];
        }
        
    }
    @isTest
    static void testErrorHandling() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        List<EntiteFacturation__c> faultyEntites = [SELECT Id, CompteClient__c FROM EntiteFacturation__c limit 1];
        for (EntiteFacturation__c ef : faultyEntites) {
            ef.Siret__c = 'FAULTY_SIRET';  
        }
        update faultyEntites;

        Test.startTest();
        
        
        BAT_Siretisation2 batchJob = new BAT_Siretisation2();
        Database.executeBatch(batchJob, 10);

      
        Test.stopTest();
        }

    }

   
}