/**
 * @description       : BAT_RepriseDonneesDemande test class
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public class BAT_RepriseDonneesDemandeTest {
    private static final String USERNAME = 'suezrcdadminuser@suez.com.env';
	@testSetup 
    static void setup(){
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
        // Create an account
        Account a = TestDataFactory.createAccount();
        a.RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'EntrepriseCollectivite' LIMIT 1].id;
        insert a;
        
        // Create an EF
        EntiteFacturation__c e = TestDataFactory.createEntiteFacturation(a);
        e.TECH_Bypass__c = TRUE;
        insert e;
        
        // Create a site
        Site__c s = TestDataFactory.createSite('SiteName');
        insert s;
        
        // Create an active asset
        Asset ssA = TestDataFactory.createServiceSouscrit(a, e, s);
        ssA.CodeBancoPrioritaire__c = '35471';
        ssA.PointBalance__c = '30';
        ssA.StatutService__c = 'Actif';
        insert ssA;
        
        // Create an inactive asset 
        Asset ssI = TestDataFactory.createServiceSouscrit(a, e, s);
        ssI.CodeBancoPrioritaire__c = '35491';
        ssI.PointBalance__c = '30';
        ssI.StatutService__c = 'Inactif';
        insert ssI;
        
        // Create a case
        Case c = TestDataFactory.createCase(a);
        c.Subject = 'DemandeBanco';
        c.EntiteDeFacturationDemande__c = e.id;
        c.Site__c = s.id;
        insert c;
        }
    }    
    
    @isTest 
    public static void BAT_RepriseDonneesDemandeTest() { 
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Test.startTest();
        BAT_RepriseDonneesDemande b = new BAT_RepriseDonneesDemande();
        Database.executeBatch(b);
        Test.stopTest();
        
        Case c = [SELECT id, CodeBancoPrioritaire__c FROM Case WHERE Subject = 'DemandeBanco'];
        system.assertEquals('35471', c.CodeBancoPrioritaire__c, 
                           'The CodeBancoPrioritaire__c shouldve been updated - This is wrong');
        }
    } 
}