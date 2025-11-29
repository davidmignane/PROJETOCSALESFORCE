/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 18-11-2024
 * @last modified by  : Ariane TANGUY
**/
@isTest
public with sharing class creationDemandeTST {
    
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
        
        Transcodification__c transcodification = new Transcodification__c();
        transcodification.input1__c = 'ss';
        transcodification.input2__c = 'sqs';
        transcodification.input3__c = 'ttt';
        transcodification.Type__c = 'creationDossier';
        transcodification.output4__c = 'true';
        insert transcodification;
    }
    
    @isTest static void creationDossierOKRetour1() {
        
        creactionDemande.InputVariables inputs  = new creactionDemande.InputVariables();
        inputs.CodeSysteme = '98';
        inputs.Niveau1 = 'ss';
        inputs.Niveau2 = 'sqs';
        inputs.Niveau3 = 'ttt';
        List<creactionDemande.InputVariables> inputList  = new List<creactionDemande.InputVariables>();
        inputList.add(inputs);
        
        String body = '{"CM-RCLI-CDOS":{"output": { "idDossier": "string","codeRetour": "1","messageRetour": "string"},"input": ' + 
            '{"idActeur": "string","idCompte": "string","utilisateur": "string",\n'+
            '"idActeuraContacter": "string","idSite": "string","typeDossier": "string","origine": "string","codeSysteme": "string","etat": "string",\n'+
            '"methodeContact": "string","commentaire": "string","caracteristique": [{"valeurCaracteristique": "string","typeCaracteristique": "string"}]}}}';
        
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(200, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);  
        //Test.setMock(HttpCalloutMock.class, new SendStatutAckMock());
        creactionDemande.getinputsValue(inputList);
        System.Test.stopTest();
    }
    
    @isTest static void creationDossierOKGdNbDossier() {
        
        creactionDemande.InputVariables inputs  = new creactionDemande.InputVariables();
        inputs.CodeSysteme = '98';
        inputs.Niveau1 = 'ss';
        inputs.Niveau2 = 'sqs';
        inputs.Niveau3 = 'ttt';
        List<creactionDemande.InputVariables> inputList  = new List<creactionDemande.InputVariables>();
        for(Integer i = 0; i<15; i++){
            inputList.add(inputs);
        }
        
        String body = '{"CM-RCLI-CDOS":{"output": { "idDossier": "string","codeRetour": "1","messageRetour": "string"},"input": ' + 
            '{"idActeur": "string","idCompte": "string","utilisateur": "string",\n'+
            '"idActeuraContacter": "string","idSite": "string","typeDossier": "string","origine": "string","codeSysteme": "string","etat": "string",\n'+
            '"methodeContact": "string","commentaire": "string","caracteristique": [{"valeurCaracteristique": "string","typeCaracteristique": "string"}]}}}';
        
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(200, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);  
        //Test.setMock(HttpCalloutMock.class, new SendStatutAckMock());
        creactionDemande.getinputsValue(inputList);
        System.Test.stopTest();
    }
    
    @isTest static void creationDossierOKRetour0() {
        
        creactionDemande.InputVariables inputs  = new creactionDemande.InputVariables();
        inputs.CodeSysteme = '98';
        inputs.Niveau1 = 'ss';
        inputs.Niveau2 = 'sqs';
        inputs.Niveau3 = 'ttt';
        List<creactionDemande.InputVariables> inputList  = new List<creactionDemande.InputVariables>();
        inputList.add(inputs);
        
        String body = '{"CM-RCLI-CDOS":{"output": { "idDossier": "string","codeRetour": "0","messageRetour": "string"},"input": ' + 
            '{"idActeur": "string","idCompte": "string","utilisateur": "string",\n'+
            '"idActeuraContacter": "string","idSite": "string","typeDossier": "string","origine": "string","codeSysteme": "string","etat": "string",\n'+
            '"methodeContact": "string","commentaire": "string","caracteristique": [{"valeurCaracteristique": "string","typeCaracteristique": "string"}]}}}';
        
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(200, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);  
        //Test.setMock(HttpCalloutMock.class, new SendStatutAckMock());
        creactionDemande.getinputsValue(inputList);
        System.Test.stopTest();
    }
    
    @isTest static void creationDossierKO() {
        
        creactionDemande.InputVariables inputs  = new creactionDemande.InputVariables();
        inputs.CodeSysteme = '98';
        inputs.Niveau1 = 'ss';
        inputs.Niveau2 = 'sqs';
        inputs.Niveau3 = 'ttt';
        List<creactionDemande.InputVariables> inputList  = new List<creactionDemande.InputVariables>();
        inputList.add(inputs);
        
        String body = '{"problemDetailDocument": {"httpStatus": 0,"problemInstance": "string","serverMessage": {"longDescription": "string",\n'+
            '"messageText": "string","messageCategory": 0,\n'+
            '"programName": "string","messageNbr": 0,"callSequence": "string"},"stackTrace": "string",\n'+
            '"detail": "string","title": "string","problemType": "string"}}';
        
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(400, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);  
        //Test.setMock(HttpCalloutMock.class, new SendStatutAckMock());
        creactionDemande.getinputsValue(inputList);
        System.Test.stopTest();
    }
    
    @isTest static void creationDossierKOAutre() {
        
        creactionDemande.InputVariables inputs  = new creactionDemande.InputVariables();
        inputs.CodeSysteme = '98';
        inputs.Niveau1 = 'ss';
        inputs.Niveau2 = 'sqs';
        inputs.Niveau3 = 'ttt';
        List<creactionDemande.InputVariables> inputList  = new List<creactionDemande.InputVariables>();
        inputList.add(inputs);
        
        String body = '{"problemDetailDocument": {"httpStatus": 0,"problemInstance": "string","serverMessage": {"longDescription": "string",\n'+
            '"messageText": "string","messageCategory": 0,\n'+
            '"programName": "string","messageNbr": 0,"callSequence": "string"},"stackTrace": "string",\n'+
            '"detail": "string","title": "string","problemType": "string"}}';
        
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(505, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);  
        //Test.setMock(HttpCalloutMock.class, new SendStatutAckMock());
        creactionDemande.getinputsValue(inputList);
        System.Test.stopTest();
    }
    
    @isTest static void creationDossierOK2() { 
        
        List<Case> caseRecord = [SELECT Id,CommunicationsSortantesCourrier__c, CommunicationsSortantesMail__c, CommunicationsSortantesSMS__c,  
            Date_ASI_DSI__c, Description, CommentaireInterne__c,Status,CaseNumber,
            EntiteDeFacturationDemande__r.Client_Prospect__c, EntiteDeFacturationDemande__r.ODYCompteID__c,
            FactureSurconsommation__c, Nature__c, OdyPDSId__c, ODYActeurID__c, ODYSiteID__c,ODYDossierID__c, 
            Soustype__c, ssType__c, TECH_Source__c, Type,Origin,Tech_LastModifiedCommentByUserId__c,CreatedBy.Alias,  
            TypologieDemande__r.Demande_Client__c,TypologieDemande__r.Type__c,TypologieDemande__r.SousType__c FROM case limit 1];
        System.Test.startTest();
        creactionDemande.propagationCase(caseRecord,true);
        System.Test.stopTest();
    }
}