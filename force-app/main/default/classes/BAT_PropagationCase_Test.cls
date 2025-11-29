/**
* @description       : Batch creation de dossier
* @author            : AMARA DIABATE
* @group             : 
* @last modified on  : 02-12-2025
* @last modified by  : Siwar BEN HAMIDA
**/
@isTest
public with sharing class BAT_PropagationCase_Test {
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
        insert c;
        }
    }
    
    @isTest static void BAT_PropagationCaseTest() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        System.Test.startTest();
        BAT_PropagationCase bPro = new BAT_PropagationCase();   
        database.executebatch(bPro);
        System.Test.stopTest();
        }
    }
    
    @isTest 
    static void createDossierCallout200Test() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Map<String,Map<String,String>> inputMaps = new Map<String,Map<String,String>>();
        for (Id key : getInputMap().keySet()) {
            inputMaps.put(String.valueOf(key), getInputMap().get(key));
        }
        
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(200, 'OK', '...');
        System.Test.setMock(HttpCalloutMock.class, mck);  
        BAT_PropagationCase bPro = new BAT_PropagationCase();   
        bPro.createDossierCallout(inputMaps, new Map<String,String>());
        System.Test.stopTest();
        }
    }
    
    @isTest 
    static void createDossierCallout400Test() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Map<String,Map<String,String>> inputMaps = new Map<String,Map<String,String>>();
        for (Id key : getInputMap().keySet()) {
            inputMaps.put(String.valueOf(key), getInputMap().get(key));
        }

        System.Test.startTest();
        SendAckMock mck = new SendAckMock(400, 'KO', '...');
        System.Test.setMock(HttpCalloutMock.class, mck);  
        BAT_PropagationCase bPro = new BAT_PropagationCase();   
        bPro.createDossierCallout(inputMaps, new Map<String,String>());
        System.Test.stopTest();
        }
    }
    
    @isTest 
    static void createDossierCallout500Test() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Map<String,Map<String,String>> inputMaps = new Map<String,Map<String,String>>();
        for (Id key : getInputMap().keySet()) {
            inputMaps.put(String.valueOf(key), getInputMap().get(key));
        }

        System.Test.startTest();
        SendAckMock mck = new SendAckMock(500, 'KO', '...');
        System.Test.setMock(HttpCalloutMock.class, mck);  
        BAT_PropagationCase bPro = new BAT_PropagationCase();   
        bPro.createDossierCallout(inputMaps, new Map<String,String>());
        System.Test.stopTest();
        }
    }
    
    @isTest 
    static void createDossierCalloutOutput4Test() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Map<String,Map<String,String>> inputMaps = new Map<String,Map<String,String>>();
        Map<Id, Map<String, String>> originalInput = getInputMap();
        for (Id key : originalInput.keySet()) {
            inputMaps.put(String.valueOf(key), originalInput.get(key));
        }

        Id caseId = [SELECT Id FROM Case WHERE TECH_SynchroStatus__c = 'A synchroniser' LIMIT 1].Id;
        Map<String, String> inputMap = inputMaps.get(String.valueOf(caseId));
        inputMap.put('Niveau2', 'sss');
        inputMaps.put(String.valueOf(caseId), inputMap);
                
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(400, 'KO', '...');
        System.Test.setMock(HttpCalloutMock.class, mck);  
        BAT_PropagationCase bPro = new BAT_PropagationCase();   
        bPro.createDossierCallout(inputMaps, new Map<String,String>());
        System.Test.stopTest();
        }
    }
    
    static Map<Id,Map<String,String>> getInputMap() {
        Map<Id,Map<String,String>> inputMaps = new Map<Id,Map<String,String>>();
        Map<String,String> inputMap = new Map<String,String>();
        
        Case demande = [SELECT Id FROM Case WHERE TECH_SynchroStatus__c = 'A synchroniser' limit 1];
        
        Transcodification__c t = [SELECT id, input1__c, input2__c, input3__c
                                  FROM Transcodification__c 
                                  WHERE Type__c = 'creationDossier'
                                  LIMIT 1];
        
        inputMap.put('CodeSysteme','98');
        inputMap.put('Com1','');
        inputMap.put('Com2','');
        inputMap.put('com3','');
        inputMap.put('Commentaire',' ');
        inputMap.put('DateDemEmm','');
        inputMap.put('IdActeur','');
        inputMap.put('IdCompte','');
        inputMap.put('IdActeuraContacter','');
        inputMap.put('Input_IdSite','');
        inputMap.put('MethodeContact','EM');
        inputMap.put('Nature','DEMANDE');
        inputMap.put('Niveau1', t.input1__c);
        inputMap.put('Niveau2', t.input2__c);
        inputMap.put('Niveau3', t.input3__c);
        inputMap.put('origine','CRM');
        inputMap.put('SujetMAJ','origine');
        inputMap.put('Utilisateur','UVC264');
        inputMap.put('callFromApexClass','Batch');
        
        inputMaps.put(demande.Id,inputMap);
        
        return inputMaps;
    }
}