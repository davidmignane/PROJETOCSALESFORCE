@isTest
public class BAT_AnalyseWSLProdTest {
private static final String USERNAME = 'suezrcdadminuser@suez.com.env';
    @testSetup static void setup(){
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
        insert a;
        
        EntiteFacturation__c e = new EntiteFacturation__c();
        e.Name = 'ENTITE FACT';
        e.Statut_de_l_occupant__c = 'Ne se prononce pas';
        e.CodePostal__c = '31100';
        e.Mail__c = 'test@test.com';
        e.Titulaire1Nom__c = 'TITULAIRE';
        e.TelBureau__c = '+33 (0)6 20 45 44 00'; 
        e.CompteClient__c = a.Id;
        e.NumeroVoie__c = '12';
        e.NomVoie__c = 'voie';
        e.FirstSyncDate__c = System.today() + 1; 
        insert e;
        
        WebServiceLogs__c wsl = new WebServiceLogs__c(RecordId__c = e.id, 
                                                      ResquestBody__c = 'actEnt=B',
                                                      Name = 'Maj client ModPerson');
        insert wsl;
        }
    }
    
    @isTest static void BAT_AnalyseWSLProdTest() {
		User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        System.Test.startTest();
        BAT_AnalyseWSLProd b = new BAT_AnalyseWSLProd();   
        database.executebatch(b);
        System.Test.stopTest();
        }
    }
}