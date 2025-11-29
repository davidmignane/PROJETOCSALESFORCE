/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 11-15-2025
 * @last modified by  : David mignane DIOP 
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   12-11-2024   david.diop.ext@suez.com   Initial Version
**/
@isTest
public with sharing class BAT_MajCommentaireDemandeTest {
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
        
        TypeDemande__c  typeDemande = new TypeDemande__c();
        typeDemande.DemandeUsager__c = true;
        typeDemande.SousType__c = 'Information';
        typeDemande.SsType__c =  'Abonnement';
        typeDemande.Type__c = 'ARR';
        typeDemande.EntiutFacturationObligatoire__c = false;
        typeDemande.NatureDemande__c = 'Demande';
        typeDemande.PDSObligatoire__c = false;
        typeDemande.ReclamationFPEE__c = false;
        typeDemande.SiteObligatoire__c = false;
        typeDemande.ReferenceExterne__c = 'ABCD';
        typeDemande.Categorie__c = 'Eau';
        typeDemande.Demande_Client__c = true;
        typeDemande.Synchro_ODY__c = true;
        insert typeDemande;
        
        EntiteFacturation__c e = TestDataFactory.createEntiteFacturation(a);
        e.CompteClient__c = a.Id;
        e.NumeroVoie__c = '12';
        e.NomVoie__c = 'voie';
        e.Client_Prospect__c ='Client Actif';
        insert e;
        
        Transcodification__c transcodification = new Transcodification__c();
        transcodification.input1__c = 'ss';
        transcodification.input2__c = 'sqs';
        transcodification.input3__c = 'ttt';
        transcodification.Type__c = 'creationDossier';
        transcodification.output4__c = 'true';
        transcodification.output6__c = 'Demande';
        insert transcodification;
        
        Transcodification__c transcodification2 = new Transcodification__c();
        transcodification2.input1__c = 'ss';
        transcodification2.input2__c = 'sss';
        transcodification2.input3__c = 'ttt';
        transcodification2.Type__c = 'creationDossier';
        transcodification2.output4__c = 'false';
        transcodification.output6__c = 'Demande';
        insert transcodification2;
        
        Case c = TestDataFactory.createCase(a);
        c.TypologieDemande__c = typeDemande.Id;
        c.Origin = 'Phone';
        c.TECH_SynchroStatus__c = 'A synchroniser';
        c.EntiteDeFacturationDemande__c = e.Id; 
        c.Description = 'test';
        insert c;
        }
    }

    @isTest static void BAT_MajCommentaireDemandeTest() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        System.Test.startTest();
        BAT_MajCommentaireDemande b = new BAT_MajCommentaireDemande();   
        database.executebatch(b);
        System.Test.stopTest();
        }
    }
}