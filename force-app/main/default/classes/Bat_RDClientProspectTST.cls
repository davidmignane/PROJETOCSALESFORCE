/**
* @description       : 
* @author            : Siwar ben hamida
* @group             : 
* @last modified on  : 02-14-2025
* @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
*
**/
@isTest
public with sharing class Bat_RDClientProspectTST {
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
        List<Account> accList = TestDataFactory.createAccount(4);
        insert accList;
        
        List<EntiteFacturation__c> efList = new List<EntiteFacturation__c>{
            new EntiteFacturation__c(CompteClient__c=accList[1].id, Client_Prospect__c=''),
            new EntiteFacturation__c(CompteClient__c=accList[1].id, Client_Prospect__c='Prospect'),
            new EntiteFacturation__c(CompteClient__c=accList[0].id, Client_Prospect__c='Client Actif'),
            new EntiteFacturation__c(CompteClient__c=accList[0].id, Client_Prospect__c='Client Inactif'),
            new EntiteFacturation__c(CompteClient__c=accList[2].id, Client_Prospect__c='Client Inactif'),
            new EntiteFacturation__c(CompteClient__c=accList[2].id, Client_Prospect__c='Client Inactif'),
            new EntiteFacturation__c(CompteClient__c=accList[3].id, Client_Prospect__c=''),
            new EntiteFacturation__c(CompteClient__c=accList[3].id, Client_Prospect__c='')
        };
        insert efList;
        }
         
       
    }
    
    
     @isTest
    static void testBatchExecution() {
       User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        
        Test.startTest();
        Bat_RDClientProspect b = new Bat_RDClientProspect();
        Database.executeBatch(b);
        
        Test.stopTest();
        }
    }

}