/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 12-04-2024
 * @last modified by  : David mignane DIOP 
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   12-03-2024   david.diop.ext@suez.com   Initial Version
**/
@isTest
public with sharing class BAT_MajModPerso2Test {
    private static final String USERNAME = 'suezrcdadminuser@suez.com.env';
    @isTest static void testCreateProspectCalloutOK() {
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
        Map<String, String>  tvaList = new Map<String, String>();
        Map<String, Map<String, Object>> mapMapMap = MajClientModPerson.propagationEF(EFList,tvaList,true);
        Map<String, Map<String, String>> inputMap = (Map<String, Map<String, String>>)mapMapMap.get('input');
        Map<String, String> errorMap = (Map<String, String>)mapMapMap.get('error');
        
        BAT_MajModPerso2 b = new BAT_MajModPerso2(inputMap, errorMap);
        database.executebatch(b);
        //BAT_MajModPerso2.createProspectCallout(inputMap, errorMap);
        System.Test.stopTest();
        }
    }
}