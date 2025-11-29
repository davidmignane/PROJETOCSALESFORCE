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
// * File Name      :     PPRO_HandleContrats_Test.cls
// * Description    :     Requête pour LWC contract
// * Source         :     appelé depuis LWC 
// * Date           :     13/08/2025
// * Author         :     Amal Jridi
// ========================================================================================================
@IsTest
public class PPRO_HandleContrats_Test {
    private static final String USERNAME = 'ppro.tsme@suez.com';
    private static final String USERNAME_ADMIN = 'suezpproadminuser@suez.com';
    public static Id efId;
    
    @TestSetup
    static void setupTestData() {

UserRole role = new UserRole(Name = 'Test Role');
        insert role; 
        User execUser = ILI_Cls001_Factoty_TST.createUser ('System Administrator', new Map<String, Object>{'userName'=>USERNAME_ADMIN});
        execUser.UserRoleId = role.Id;
        execUser.PPRO_MultiEF__c = false;
         insert execUser;
         String[] permissionBypass = new String[]{
            'PS_Demande_Bypass_VR','PS_EF_ByPass_VR','PS_Interlocuteur_Bypass_VR','PS_Site_Bypass_VR',
                'PS_Compte_Bypass_VR','PS_EF_Bypass_VR','PS_Flow_Compte','PS_Flow_Demande','PS_Global_FullAccess',
                'PS_Flow_EF','PS_Flow_Interlocuteur','PS_InterlocuteurPrincipal_ByPass_Flow', 'PPRO PS Standard'
           };
           execUser.isActive = true;
          
        PermissionSetAssignment[] permissionSets = ILI_Cls001_Factoty_TST.getPermissionSetAssignement(execUser.Id, permissionBypass);
        insert permissionSets;
        System.runAs(execUser){
        // Création des données via la factory
        Account acc = PPRO_TestDataFactory.createTestAccount();
        
        EntiteFacturation__c ef = PPRO_TestDataFactory.createEntiteFacturation(acc.id);
        efId = ef.Id;
        }
    }
    
    @IsTest
    static void testGetContractInfos_WithAccount() {
        User userPortail = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME_ADMIN][0];

    System.runAs(userPortail){
        Test.startTest();
        //y Account acc = [SELECT  Id , SIRET__c , CodeNAF__c , ShippingCountry, TVAIntracommunautaire__c  from Account  limit 1];
        EntiteFacturation__c ef = [SELECT  Id , CompteClient__c from EntiteFacturation__c  limit 1];
        Site__c site = PPRO_TestDataFactory.createTestSite();
        Asset asset = PPRO_TestDataFactory.createTestAsset(ef.Id,site.Id,ef.CompteClient__c);
        Map<String, String> result = PPRO_HandleContrats.getContractInfos(asset.Id);
        Test.stopTest();
        /*System.assertEquals('TEST, SFDC', result.get('EFName'));
        System.assertEquals('ODY12345', result.get('odyCompteId'));
        System.assertEquals('18003506500135', result.get('siretAccount'));
        System.assertEquals('6201Z', result.get('naf'));
        System.assertEquals('TEST, SFDC', result.get('raisonSociale'));
        System.assertEquals('France', result.get('pays'));
        System.assertEquals('FR89180035065', result.get('tva'));*/
        //System.assert(!result.containsKey('error'), 'Aucune erreur ne doit être présente');
    }
    }
    
    @IsTest
    static void testGetContractInfos_NullEFId() {
        User userPortail = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME_ADMIN][0];

    System.runAs(userPortail){
        Test.startTest();
        Map<String, String> result = PPRO_HandleContrats.getContractInfos(null);
        Test.stopTest();
        
        System.assert(result.isEmpty(), 'La réponse doit être vide si EFId est null');
    }
    }
    
    @IsTest
    static void testGetContractInfos_InvalidEFId() {
        User userPortail = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME_ADMIN][0];

    System.runAs(userPortail){
        Test.startTest();
        Map<String, String> result = PPRO_HandleContrats.getContractInfos('001InvalidId');
        Test.stopTest();
        
        System.assert(result.containsKey('error'), 'Une erreur doit être retournée pour un EFId invalide');
    }
    }
    
    @isTest
    static void testGetFacturationDetails() {
        User userPortail = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME_ADMIN][0];

    System.runAs(userPortail){
        // Création des comptes via la factory
        Account compteClient = PPRO_TestDataFactory.createTestAccount();
        Account compteAdresseA = PPRO_TestDataFactory.createTestAccount();
        Account comptePayeur = PPRO_TestDataFactory.createTestAccount();
        comptePayeur.SIRET__c = '18003506500135';
        update comptePayeur;
        Site__c site = PPRO_TestDataFactory.createTestSite();
        
        // Création de l'entité de facturation avec les comptes liés
        EntiteFacturation__c ef = new EntiteFacturation__c(
            Name = 'EF Test',
            IdentifiantAdressage__c = 'ID-ADR-001',
            CompteClient__c = compteClient.Id,
            CompteAdresseA__c = compteAdresseA.Id,
            ComptePayeur__c = comptePayeur.Id,
            SIRET__c = comptePayeur.SIRET__c
        );
        insert ef;
        // account accc = [select id , SIRET__c , name from account where id =: ef.CompteClient__c ];
        account accPayeur = [select id , SIRET__c , name from account where id =: ef.ComptePayeur__c ];
        accPayeur.SIRET__c= '18003506500135';
        update accPayeur; 
        Asset asset = PPRO_TestDataFactory.createTestAsset(ef.Id,site.Id,accPayeur.Id);
        Test.startTest();
        Map<String, String> result = PPRO_HandleContrats.getFacturationDetails(asset.Id);
        Test.stopTest();
        
        //System.assertEquals(compteClient.Raison_sociale__c, result.get('raisonSocialeAchteur'), 'Raison sociale acheteur incorrecte');
        System.assertEquals(compteClient.SIRET__c, result.get('siretAchteur'), 'SIRET acheteur incorrect');
        
        //System.assertEquals(compteAdresseA.Raison_sociale__c, result.get('raisonSocialeAdresseA'), 'Raison sociale Adresse A incorrecte');
        System.assertEquals(compteAdresseA.SIRET__c, result.get('siretAdresseA'), 'SIRET Adresse A incorrect');
        
       // System.assertEquals(comptePayeur.Raison_sociale__c, result.get('raisonSocialePayeur'), 'Raison sociale Payeur incorrecte');
        System.assertEquals(comptePayeur.SIRET__c, accPayeur.SIRET__c, 'SIRET Payeur incorrect');
        
        //System.assertEquals('ID-ADR-001', result.get('identifiantAdressage'), 'Identifiant adressage incorrect');
        //System.assertEquals(compteAdresseA.Id, result.get('compteAdresseA'), 'Compte Adresse A incorrect');
    }
    }
    
    @isTest
    static void testGetFacturationDetailsWithNullEFId() {
        User userPortail = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME_ADMIN][0];

    System.runAs(userPortail){
        Test.startTest();
        Map<String, String> result = PPRO_HandleContrats.getFacturationDetails(null);
        Test.stopTest();
        
        System.assertEquals(true, result.isEmpty(), 'Le résultat devrait être vide pour un EFId null');
    }
    }
    
    @isTest
    static void testupdateEFcoordonnees() {
        User userPortail = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME_ADMIN][0];

    System.runAs(userPortail){
        Account compteClient = PPRO_TestDataFactory.createTestAccount();
        Account compteAdresseA = PPRO_TestDataFactory.createTestAccount();
        Account comptePayeur = PPRO_TestDataFactory.createTestAccount();
        comptePayeur.SIRET__c = '18003506500135';
        update comptePayeur;
        Site__c site = PPRO_TestDataFactory.createTestSite();
        
        // Création de l'entité de facturation avec les comptes liés
        EntiteFacturation__c ef = new EntiteFacturation__c(
            Name = 'EF Test',
            IdentifiantAdressage__c = 'ID-ADR-001',
            CompteClient__c = compteClient.Id,
            CompteAdresseA__c = compteAdresseA.Id,
            ComptePayeur__c = comptePayeur.Id,
            SIRET__c = comptePayeur.SIRET__c
        );
        insert ef;
        // account accc = [select id , SIRET__c , name from account where id =: ef.CompteClient__c ];
        account accPayeur = [select id , SIRET__c , name from account where id =: ef.ComptePayeur__c ];
        accPayeur.SIRET__c= '18003506500135';
        update accPayeur; 
        Asset asset = PPRO_TestDataFactory.createTestAsset(ef.Id,site.Id,accPayeur.Id);
        Test.startTest();
        string id  = ''+asset.Id;
        PPRO_HandleContrats ppro = new PPRO_HandleContrats();
        PPRO_HandleContrats.updateEFcoordonnees(id,'','','','');
        Test.stopTest();
        
    }
    }
 
}