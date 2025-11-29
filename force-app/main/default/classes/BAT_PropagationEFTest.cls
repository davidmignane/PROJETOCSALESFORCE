/**
 * @description       : 
 * @author            : David DIOP
 * @group             : 
 * @last modified on  : 10-06-2025
 * @last modified by  : Ariane TANGUY
 * DD -  03/10/2025 - 383490 - Eviter la perte de classe de recouvrement lors des modifications ILIADE vers Odyssée
**/
@isTest
public with sharing class BAT_PropagationEFTest {
    private static final String USERNAME = 'suezrcdadminuser@suez.com.env';
    @testSetup static void setup(){
        User execUser = ILI_Cls001_Factoty_TST.createUser ('System Administrator', new Map<String, Object>{'userName'=>USERNAME});
      
        insert execUser;
        PermissionSet ps = new PermissionSet();
        String[] permissionBypass = new String[]{
            'PS_Demande_Bypass_VR','PS_EF_ByPass_VR','PS_Interlocuteur_Bypass_VR',
            'PS_Compte_Bypass_VR','PS_Flow_Compte','PS_Flow_Demande','PS_Global_FullAccess',
            'PS_Flow_EF','PS_Flow_Interlocuteur','PS_InterlocuteurPrincipal_ByPass_Flow'};
        PermissionSetAssignment[] permissionSets = ILI_Cls001_Factoty_TST.getPermissionSetAssignement(execUser.Id,permissionBypass);
        insert permissionSets;
    }
    
    @isTest static void testBAT_PropagationEFOK() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        // Insert an account
            Account a = TestDataFactory.createAccount();
            insert a;
            
            List<EntiteFacturation__c> EFList = TestDataFactory.entiteFacts(2);
            for(EntiteFacturation__c e : EFList){
                e.CompteClient__c = a.Id;
                e.NumeroVoie__c = '12';
                e.NomVoie__c = 'voie';
            }
            
            EFList[0].TECH_SynchroStatus__c = 'A synchroniser';
            EFList[0].ClasseClient__c = 'PRO';
            EFList[0].FirstSyncDate__c = System.today() + 1; 
            EFList[1].TECH_SynchroStatus__c = 'KO';
            EFList[1].FirstSyncDate__c = System.today() - 2;
            
            insert EFList;
            
            System.Test.startTest();
            EntiteFacturation__c EF = [SELECT Id,TECH_SynchroStatus__c FROM EntiteFacturation__c limit 1];
            System.debug('EntiteFacturation__c'+EF);
            BAT_PropagationEF b = new BAT_PropagationEF();   
            database.executebatch(b);
            System.Test.stopTest();
        }
    }
}