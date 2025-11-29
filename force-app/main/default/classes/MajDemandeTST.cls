/**
 * @description       :
 * @author            : David DIOP
 * @group             :
 * @last modified on  : 08-29-2024
 * @last modified by  : David DIOP
 * DD 363501 Synchronisation des commentaires de Demande Iliade > Ody
 **/
@isTest
public with sharing class MajDemandeTST {
    
    @testSetup static void setup(){
        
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
        typeDemande.Synchro_ODY__c = true;
        insert typeDemande;
        
        Case caseRecord =  new Case(TypologieDemande__c = typeDemande.Id, Origin = 'Phone');
        insert caseRecord;
    }
    
    @isTest static void majCommentaireDossierOK() {
        
        majDemande.InputVariables inputs  = new majDemande.InputVariables();
        inputs.CodeSysteme = '98';
        inputs.Commentaire = 'Commentaire';
        inputs.IdDossier = '998465374';
        inputs.origine = 'CRM';
        inputs.Utilisateur = 'USER';
        inputs.RecordId = [SELECT id FROM Case WHERE Origin = 'Phone'].id;
        List<majDemande.InputVariables> inputList  = new List<majDemande.InputVariables>();
        inputList.add(inputs);
        String body = '{"cmRcliMajDos": {"output": {"codeRetour": "1"},"input": {"idDossier": "string","utilisateur": "string","origine": "string","codeSysteme": "string","commentaire": "string"}}}';
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(200, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
        majDemande.getinputsValue(inputList);
        System.Test.stopTest();
    }
    
    @isTest static void majCommentaireDossierKO() {
        
        majDemande.InputVariables inputs  = new majDemande.InputVariables();
        inputs.CodeSysteme = '98';
        inputs.Commentaire = 'Commentaire';
        inputs.IdDossier = '998465374';
        inputs.origine = 'CRM';
        inputs.Utilisateur = 'USER';
        inputs.RecordId = [SELECT id FROM Case WHERE Origin = 'Phone'].id;
        List<majDemande.InputVariables> inputList  = new List<majDemande.InputVariables>();
        inputList.add(inputs);
        String body = '{"cmRcliMajDos": {"output": {"codeRetour": "0"},"input": {"idDossier": "string","utilisateur": "string","origine": "string","codeSysteme": "string","commentaire": "string"}}}';
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(200, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
        majDemande.getinputsValue(inputList);
        System.Test.stopTest();
    }
    
    @isTest static void majCommentaireDossierKO400() {
        
        majDemande.InputVariables inputs  = new majDemande.InputVariables();
        inputs.CodeSysteme = '98';
        inputs.Commentaire = 'Commentaire';
        inputs.IdDossier = '998465374';
        inputs.origine = 'CRM';
        inputs.Utilisateur = 'USER';
        inputs.RecordId = [SELECT id FROM Case WHERE Origin = 'Phone'].id;
        List<majDemande.InputVariables> inputList  = new List<majDemande.InputVariables>();
        inputList.add(inputs);
        String body = '{"problemDetailDocument": {"httpStatus": 0,"problemInstance": "string","serverMessage": {"longDescription": "string","messageText": "string","messageCategory": 0,\n'+
            '"programName": "string","messageNbr": 0,"callSequence": "string"},\n'+
            '"detail": "string","stackTrace": "string","title": "string","problemType": "string"}}';
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(400, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
        majDemande.getinputsValue(inputList);
        System.Test.stopTest();
    }
    
    @isTest static void majCommentaireDossierKO500() {
        
        majDemande.InputVariables inputs  = new majDemande.InputVariables();
        inputs.CodeSysteme = '98';
        inputs.Commentaire = 'Commentaire';
        inputs.IdDossier = '998465374';
        inputs.origine = 'CRM';
        inputs.Utilisateur = 'USER';
        inputs.RecordId = [SELECT id FROM Case WHERE Origin = 'Phone'].id;
        List<majDemande.InputVariables> inputList  = new List<majDemande.InputVariables>();
        inputList.add(inputs);
        String body = '{"problemDetailDocument": {"httpStatus": 0,"problemInstance": "string","serverMessage": {"longDescription": "string","messageText": "string","messageCategory": 0,\n'+
            '"programName": "string","messageNbr": 0,"callSequence": "string"},\n'+
            '"detail": "string","stackTrace": "string","title": "string","problemType": "string"}}';
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(500, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
        majDemande.getinputsValue(inputList);
        System.Test.stopTest();
    }
    
    @isTest static void majCommentaireDossierKOOTHER() {
        
        majDemande.InputVariables inputs  = new majDemande.InputVariables();
        inputs.CodeSysteme = '98';
        inputs.Commentaire = 'Commentaire';
        inputs.IdDossier = '998465374';
        inputs.origine = 'CRM';
        inputs.Utilisateur = 'USER';
        inputs.RecordId = [SELECT id FROM Case WHERE Origin = 'Phone'].id;
        List<majDemande.InputVariables> inputList  = new List<majDemande.InputVariables>();
        inputList.add(inputs);
        String body = '{"problemDetailDocument": {"httpStatus": 0,"problemInstance": "string","serverMessage": {"longDescription": "string","messageText": "string","messageCategory": 0,\n'+
            '"programName": "string","messageNbr": 0,"callSequence": "string"},\n'+
            '"detail": "string","stackTrace": "string","title": "string","problemType": "string"}}';
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(300, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
        majDemande.getinputsValue(inputList);
        System.Test.stopTest();
    }
}