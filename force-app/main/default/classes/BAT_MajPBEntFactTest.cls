/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 12-10-2024
 * @last modified by  : David mignane DIOP 
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   12-10-2024   david.diop.ext@suez.com   Initial Version
**/
@isTest
public with sharing class BAT_MajPBEntFactTest {
    @testSetup static void setup(){
        
        // Create an admin user
        User u = TestDataFactory.createAdminUser();
        u.alias = 'admBatEF';
        insert u;
        
        // Add bypass PS
        PermissionSet ps = new PermissionSet();
        String[] permissionBypass = new String[]{
            'PS_Demande_Bypass_VR','PS_EF_ByPass_VR','PS_Interlocuteur_Bypass_VR',
            'PS_Compte_Bypass_VR','PS_Flow_Compte','PS_Flow_Demande','PS_Global_FullAccess',
            'PS_Flow_EF','PS_Flow_Interlocuteur','PS_InterlocuteurPrincipal_ByPass_Flow'};
        PermissionSetAssignment[] permissionSets = ILI_Cls001_Factoty_TST.getPermissionSetAssignement(u.Id,permissionBypass);
        insert permissionSets;
    }
    @isTest static void testBAT_MajPBEntFact() {
        // Insert an account
         User u = [SELECT id FROM User WHERE alias = 'admBatEF']; // id =: UserInfo.getUserId()
        system.runAs(u){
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
            EntiteFacturation__c EF = [SELECT Id,TECH_SynchroStatus__c FROM EntiteFacturation__c limit 1];
            Asset ass = new Asset(Name='test',
                              AccountId = a.Id,
                              EntiteFacturation__c = EF.Id );
            insert ass;
            System.Test.startTest();
            BAT_MajPBEntFact b = new BAT_MajPBEntFact();   
            database.executebatch(b);
            System.Test.stopTest();
        }
    }
}