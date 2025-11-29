/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 08-27-2024
 * @last modified by  : David mignane DIOP
**/
@isTest
public with sharing class BAT_RattrapageMajComDemande247_Test {
    private static final String USERNAME = 'suezrcdadminuser@suez.com.env';
    @testSetup
    static void setup(){
        /*TypeDemande__c  typeDemande = new TypeDemande__c();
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
        typeDemande.Synchro_ODY__c = true;
        insert typeDemande;
        
        Case caseRecord =  new Case(TypologieDemande__c = typeDemande.Id, Origin = 'Phone');
        insert caseRecord;*/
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
        c.ODYDossierID__c = '8379885450';
        c.TECH_SynchroStatus__c = 'A synchroniser';
        c.EntiteDeFacturationDemande__c = e.Id; 
        insert c;
        }
    }
    
    @isTest static void majCommentaireDossierOK() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Map<Id,Map<String,String>> inputMaps = getInputMap();
        
        String body = '{"cmRcliMajDos": {"output": {"codeRetour": "1"},"input": {"idDossier": "string","utilisateur": "string","origine": "string","codeSysteme": "string","commentaire": "string"}}}';
        
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(200, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
        BAT_RattrapageMajCommentaireDemande247 bPro = new BAT_RattrapageMajCommentaireDemande247();
        bPro.majCommentaireDemandeCallout(inputMaps, new Map<Id,String>());
        System.Test.stopTest();
        }
    }

    @isTest static void majCommentaireDossierKo() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Map<Id,Map<String,String>> inputMaps = getInputMap();
        
        String body = '{"cmRcliMajDos": {"output": {"codeRetour": "0"},"input": {"idDossier": "string","utilisateur": "string","origine": "string","codeSysteme": "string","commentaire": "string"}}}';
        
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(200, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
        BAT_RattrapageMajCommentaireDemande247 bPro = new BAT_RattrapageMajCommentaireDemande247();
        bPro.majCommentaireDemandeCallout(inputMaps, new Map<Id,String>());
        System.Test.stopTest();
        }
    }

    @isTest static void majCommentaireDossierKo400() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Map<Id,Map<String,String>> inputMaps = getInputMap();
        
        String body = '{"problemDetailDocument": {"httpStatus": 0,"problemInstance": "string","serverMessage": {"longDescription": "string","messageText": "string","messageCategory": 0,\n'+
        '"programName": "string","messageNbr": 0,"callSequence": "string"},\n'+
        '"detail": "string","stackTrace": "string","title": "string","problemType": "string"}}';
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(400, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
        BAT_RattrapageMajCommentaireDemande247 bPro = new BAT_RattrapageMajCommentaireDemande247();
        bPro.majCommentaireDemandeCallout(inputMaps, new Map<Id,String>());
        System.Test.stopTest();
        }
    }

    @isTest static void majCommentaireDossierKo500() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Map<Id,Map<String,String>> inputMaps = getInputMap();
        
        String body = '{"problemDetailDocument": {"httpStatus": 0,"problemInstance": "string","serverMessage": {"longDescription": "string","messageText": "string","messageCategory": 0,\n'+
        '"programName": "string","messageNbr": 0,"callSequence": "string"},\n'+
        '"detail": "string","stackTrace": "string","title": "string","problemType": "string"}}';
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(500, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
        BAT_RattrapageMajCommentaireDemande247 bPro = new BAT_RattrapageMajCommentaireDemande247();
        bPro.majCommentaireDemandeCallout(inputMaps, new Map<Id,String>());
        System.Test.stopTest();
        }
    }

    @isTest static void majCommentaireDossierKoOTHER() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Map<Id,Map<String,String>> inputMaps = getInputMap();
        
        String body = '{"problemDetailDocument": {"httpStatus": 0,"problemInstance": "string","serverMessage": {"longDescription": "string","messageText": "string","messageCategory": 0,\n'+
        '"programName": "string","messageNbr": 0,"callSequence": "string"},\n'+
        '"detail": "string","stackTrace": "string","title": "string","problemType": "string"}}';
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(502, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
        BAT_RattrapageMajCommentaireDemande247 bPro = new BAT_RattrapageMajCommentaireDemande247();
        bPro.majCommentaireDemandeCallout(inputMaps, new Map<Id,String>());
        System.Test.stopTest();
        }
    }

    @isTest static void BAT_RattrapageMajDemandeTest() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        System.Test.startTest();
        BAT_RattrapageMajCommentaireDemande247 bPro = new BAT_RattrapageMajCommentaireDemande247();
        database.executebatch(bPro);
        System.Test.stopTest();
        }
    }
    
    static Map<Id,Map<String,String>> getInputMap() {
        Map<Id,Map<String,String>> inputMaps = new Map<Id,Map<String,String>>();
        Map<String,String> inputMap = new Map<String,String>();
        
        Case demande = [SELECT Id FROM Case WHERE TECH_SynchroStatus__c = 'A synchroniser' limit 1];
        inputMap.put('CodeSysteme','98');
        inputMap.put('Commentaire','Commentaire');
        inputMap.put('IdDossier','998465374');
        inputMap.put('origine','CRM');
        inputMap.put('Utilisateur','USER');
        inputMap.put('IdRecordCase',demande.Id);
        inputMap.put('callFromApexClass','Batch');
        inputMaps.put(demande.Id,inputMap);
        
        return inputMaps;
    }
    
}