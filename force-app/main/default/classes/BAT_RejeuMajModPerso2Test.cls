/**
 * @description       : 
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public with sharing class BAT_RejeuMajModPerso2Test {
    private static final String USERNAME = 'suezrcdadminuser@suez.com.env';
    @isTest
    static void executeTest(){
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
        // Create on account
        Account a = TestDataFactory.createAccount();
        insert a;
        
        // Create an EF
        EntiteFacturation__c e = TestDataFactory.createEntiteFacturation(a);
        e.NumeroVoie__c = '12';
        e.NomVoie__c = 'RUE DE LA PENTE';
        e.AdresseComplement__c = 'RIEN';
        e.TECH_SynchroStatus__c = 'En attente';
        insert e;
        
        test.startTest();
        BAT_RejeuMajModPerso2 b = new BAT_RejeuMajModPerso2();
        Database.executeBatch(b);
        test.stopTest();
        
        // Check whether the EF is ready to be updated
        e = [SELECT id, TECH_SynchroStatus__c FROM EntiteFacturation__c WHERE AdresseComplement__c = 'RIEN'];
        system.assertEquals('En attente', e.TECH_SynchroStatus__c, 
                           'The EF should be marked to synchro - This is wrong');
        }
    }
}