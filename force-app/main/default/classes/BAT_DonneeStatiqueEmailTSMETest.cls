/**
 * @description       : 
 * @author            : Siwar ben hamida
 * @group             : 
 * @last modified on  : 10-22-2025
 * @last modified by  : 
**/

@isTest
public class BAT_DonneeStatiqueEmailTSMETest {
    private static final String USERNAME = 'suezrcdadminuser@suez.com.env';
    @testSetup
    static void setupTestData() {
        User execUser = ILI_Cls001_Factoty_TST.createUser ('System Administrator', new Map<String, Object>{'userName'=>USERNAME});
        insert execUser;
        PermissionSet ps = new PermissionSet();
        String[] permissionBypass = new String[]{
            'PS_Demande_Bypass_VR','PS_EF_ByPass_VR','PS_Interlocuteur_Bypass_VR',
            'PS_Compte_Bypass_VR','PS_Flow_Compte','PS_Flow_Demande','PS_Global_FullAccess',
            'PS_Flow_EF','PS_Flow_Interlocuteur','PS_InterlocuteurPrincipal_ByPass_Flow','PS_Site_Bypass_VR'};
        PermissionSetAssignment[] permissionSets = ILI_Cls001_Factoty_TST.getPermissionSetAssignement(execUser.Id,permissionBypass);
        insert permissionSets;
        System.runAs(execUser){
        Account a = TestDataFactory.createAccount();
        a.RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'Foyer' LIMIT 1].id;
        insert a;
        
        EntiteFacturation__c e = TestDataFactory.createEntiteFacturation(a);
        e.AdresseComplement__c = 'BAT B';
        insert e;
        
        List<Asset> assets = new List<Asset>();
        for (Integer i = 0; i < 2; i++) {
            assets.add(new Asset(
                Name = 'Asset ' + i + ' - ' + a.Id,
                AccountId = a.Id,
                Marque__c = 'Marque ' + i,
                Site_web__c = 'www.site' + i + '.com',
                Region__c = 'Ile-de-France',
                EntiteFacturation__c = e.Id,
                ContratActif__c = true
                
               
            ));
        }
        insert assets;
        
        List<Site__c> sites = new List<Site__c>();
        for (Integer i = 0; i < 2; i++) {
            sites.add(new Site__c(
                CompteClient__c = a.Id,
                AdresseComplement__c = 'Site Adresse ' + i,
                AdresseComplement2__c = 'Site Adresse2 ' + i,
                AdresseComplement3__c = 'Site Adresse3 ' + i,
                CodePostal__c = '75001',
                MatriculeCompteurActif__c = '123456' + i,
                Ville__c = 'Paris'
            ));
        }
        insert sites;
        }
    }
    
    @isTest
    static void testBatchExecution() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];
         System.runAs(userTest){
        Test.startTest();
        Bat_DonneeStatiqueEmailTSME batch = new Bat_DonneeStatiqueEmailTSME();
        Database.executeBatch(batch, 10);
        Test.stopTest();
        
        Account a = [SELECT id, Site_AdresseComplement1__c, SS_Site_web__c, EF_AdresseFacturation1__c
                     FROM Account LIMIT 1];
        System.assertNotEquals(null, a.Id, 'L\'ID du compte ne doit pas être nul');
         }
    }
}