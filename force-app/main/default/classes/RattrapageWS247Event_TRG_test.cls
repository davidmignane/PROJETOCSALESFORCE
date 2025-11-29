/**
* @description       : 
* @author            : siwar ben hamida
* @group             : 
* @last modified on  : 12-05-2024
* @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@isTest
public class RattrapageWS247Event_TRG_test {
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
        Account a = TestDataFactory.createAccount();
        insert a;
        
        EntiteFacturation__c ef = TestDataFactory.createEntiteFacturation(a);
        insert ef;
        
        Case c = TestDataFactory.createCase(a);
        c.Origin = 'Phone';
        c.TECH_SynchroStatus__c = 'A synchroniser';
        c.EntiteDeFacturationDemande__c = ef.id;
        insert c;
        
        // Create an admin user
        User u = TestDataFactory.createAdminUser();
        insert u;
        
        
        String parcours = 'DeposeIndex';
        String etape = 'WS004';
        String donneesParcours = '{"input_WS009_TypeReleve":"50","input_WS009_SourceReleve":"TEL","input_WS009_Origine":"CRM",\n'+
            '"input_WS009_Index":100,"input_WS009_IdPds":"0419244685","input_WS009_HorodateReleve":"26-07-2024 00:00:00",\n'+
            '"input_WS009_CodeSysteme":"98","input_WS004_Utilisateur":"IEM","input_WS004_Origine":"CRM","input_WS004_Niveau1":"IND","input_WS004_MethodeContact":"EM",\n'+
            '"input_WS004_IdSite":"0419244638","input_WS004_IdCompte":"2748114239","input_WS004_IdActeur":"0649401526",\n'+
            '"input_WS004_Commentaire":"TEST","input_WS004_CodeSysteme":"98","input_TypologieDemande":"a0MG5000000SROoMAO",\n'+
            '"input_TypeDemande":"IND","input_SubjectDemande":"IND - Dépose d\'Index (valide) ",\n'+
            '"input_StatusDemande":"Clôturée Traitée sans contact sortant","input_SousTypeDemande":"Dépose d\'Index (valide)",\n'+
            '"input_PriorityDemande":"Medium","input_NatureDemande":"Demande","input_IdRecordCase":"'+c.Id+'",\n'+
            '"input_AutomationDate_HeureDemande":"2024-07-26T12:39:07.296Z","input_DescriptionDemande":"david diop"}';
        DonneeParcours__c dp = TestDataFactory.createDonneeParcours(etape,parcours,donneesParcours);
        insert dp;
        }
        
    }
    @isTest static void test1() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        BatchRattrapageWS247Event__e event = new BatchRattrapageWS247Event__e(
            parcours__c = 'DeposeIndex');
        Test.startTest();
        EventBus.publish(event);
        Test.stopTest();
        }
        
    }
}