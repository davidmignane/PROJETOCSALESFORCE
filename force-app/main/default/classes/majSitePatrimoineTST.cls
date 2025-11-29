/**
 * @description       :
 * @author            : David DIOP
 * @group             :
 * @last modified on  : 08-23-2024
 * @last modified by  : David DIOP
 **/
@isTest
public with sharing class majSitePatrimoineTST {

    @testSetup static void setup(){
        List<Site__c> siteList = new List<Site__c>();
        Site__c siteRecord = new Site__c();
        siteRecord.NomProprietaire__c= 'proprietaire';
        siteRecord.Name = 'BAMAKO';
        siteRecord.TypeSite__c = 'MAISON';
        siteList.add(siteRecord);
        insert siteList;
    }
    @isTest static void majSiteOK() {
        Site__c siteRecord = [SELECT id FROM Site__c WHERE Name = 'BAMAKO' LIMIT 1];
        majSitePatrimoine.InputVariables inputs  = new majSitePatrimoine.InputVariables();
        inputs.codeSysteme = '98';
        inputs.applicationSource = 'Y';
        inputs.origine = 'CRM';
        inputs.idPds = '3677200917';
        inputs.detailsEmplacement = 'AF';
        inputs.emplacementCompteur = 'EMPLACEMENT COMPTEUR';
        inputs.idSite = '3677200953';
        inputs.propietaire = 'ttt';
        inputs.typeResidence = 'ttt';
        inputs.typeSite = 'MAISON';
        inputs.codeApe = '8790A';
        inputs.recordId = siteRecord.Id;
        
        List<majSitePatrimoine.InputVariables> inputList  = new List<majSitePatrimoine.InputVariables>();
        inputList.add(inputs);
        String body = '{"cmRcliMajPat": {"input": {"origine": "string","applicationSource": "string","codeSysteme": "string",\n'+
            '"site": {"idSite": "string","proprietaire": "string","typeSite": "string","typeResidence": "string","codeApe": "string"},\n'+
            '"pds": {"idPds": "string","emplacementCompteur": "string","detailsEmplacement": "string"}}},"output": {"output_CodeRetour": "1"}}';
        
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(200, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
        majSitePatrimoine.getinputsValue(inputList);
        System.Test.stopTest();
    }
    
    @isTest static void majSiteKo() {
        Site__c siteRecord = [SELECT id FROM Site__c WHERE Name = 'BAMAKO' LIMIT 1];
        majSitePatrimoine.InputVariables inputs  = new majSitePatrimoine.InputVariables();
        inputs.codeSysteme = '98';
        inputs.applicationSource = 'Y';
        inputs.origine = 'CRM';
        inputs.idPds = '3677200917';
        inputs.detailsEmplacement = 'AF';
        inputs.emplacementCompteur = 'EMPLACEMENT COMPTEUR';
        inputs.idSite = '3677200953';
        inputs.propietaire = 'ttt';
        inputs.typeResidence = 'ttt';
        inputs.typeSite = 'MAISON';
        inputs.codeApe = '8790A';
        inputs.recordId = siteRecord.Id;
        
        List<majSitePatrimoine.InputVariables> inputList  = new List<majSitePatrimoine.InputVariables>();
        inputList.add(inputs);
        String body = '{"cmRcliMajPat": {"input": {"origine": "string","applicationSource": "string","codeSysteme": "string",\n'+
            '"site": {"idSite": "string","proprietaire": "string","typeSite": "string","typeResidence": "string","codeApe": "string"},\n'+
            '"pds": {"idPds": "string","emplacementCompteur": "string","detailsEmplacement": "string"}}},"output": {"codeRetour": "0"}}';
        
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(200, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
        majSitePatrimoine.getinputsValue(inputList);
        System.Test.stopTest();
    }
    
    
    @isTest static void majSiteKo400() {
        Site__c siteRecord = [SELECT id FROM Site__c WHERE Name = 'BAMAKO' LIMIT 1];
        majSitePatrimoine.InputVariables inputs  = new majSitePatrimoine.InputVariables();
        inputs.codeSysteme = '98';
        inputs.applicationSource = 'Y';
        inputs.origine = 'CRM';
        inputs.idPds = '3677200917';
        inputs.detailsEmplacement = 'AF';
        inputs.emplacementCompteur = 'EMPLACEMENT COMPTEUR';
        inputs.idSite = '3677200953';
        inputs.propietaire = 'ttt';
        inputs.typeResidence = 'ttt';
        inputs.typeSite = 'MAISON';
        inputs.codeApe = '8790A';
        inputs.recordId = siteRecord.Id;
        
        List<majSitePatrimoine.InputVariables> inputList  = new List<majSitePatrimoine.InputVariables>();
        inputList.add(inputs);
        String body = '{"problemDetailDocument": {"httpStatus": 0,"problemInstance": "string","serverMessage": \n'+
            '{"longDescription": "string","messageText": "string","messageCategory": 0,\n'+
            '"programName": "string","messageNbr": 0,"callSequence": "string"},\n'+
            '"detail": "string","stackTrace": "string","title": "string","problemType": "string"}}';
        
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(400, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
        majSitePatrimoine.getinputsValue(inputList);
        System.Test.stopTest();
    }
    
    @isTest static void majSiteKo500() {
        Site__c siteRecord = [SELECT id FROM Site__c WHERE Name = 'BAMAKO' LIMIT 1];
        majSitePatrimoine.InputVariables inputs  = new majSitePatrimoine.InputVariables();
        inputs.codeSysteme = '98';
        inputs.applicationSource = 'Y';
        inputs.origine = 'CRM';
        inputs.idPds = '3677200917';
        inputs.detailsEmplacement = 'AF';
        inputs.emplacementCompteur = 'EMPLACEMENT COMPTEUR';
        inputs.idSite = '3677200953';
        inputs.propietaire = 'ttt';
        inputs.typeResidence = 'ttt';
        inputs.typeSite = 'MAISON';
        inputs.codeApe = '8790A';
        inputs.recordId = siteRecord.Id;
        
        List<majSitePatrimoine.InputVariables> inputList  = new List<majSitePatrimoine.InputVariables>();
        inputList.add(inputs);
        String body = '{"problemDetailDocument": {"httpStatus": 0,"problemInstance": "string","serverMessage":\n'+
            '{"longDescription": "string","messageText": "string","messageCategory": 0,\n'+
            '"programName": "string","messageNbr": 0,"callSequence": "string"},\n'+
            '"detail": "string","stackTrace": "string","title": "string","problemType": "string"}}';
        
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(500, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
        majSitePatrimoine.getinputsValue(inputList);
        System.Test.stopTest();
    }
    
    @isTest static void majSiteKoDefault() {
        Site__c siteRecord = [SELECT id FROM Site__c WHERE Name = 'BAMAKO' LIMIT 1];
        majSitePatrimoine.InputVariables inputs  = new majSitePatrimoine.InputVariables();
        inputs.codeSysteme = '98';
        inputs.applicationSource = 'Y';
        inputs.origine = 'CRM';
        inputs.idPds = '3677200917';
        inputs.detailsEmplacement = 'AF';
        inputs.emplacementCompteur = 'EMPLACEMENT COMPTEUR';
        inputs.idSite = '3677200953';
        inputs.propietaire = 'ttt';
        inputs.typeResidence = 'ttt';
        inputs.typeSite = 'MAISON';
        inputs.codeApe = '8790A';
        inputs.recordId = siteRecord.Id;
        
        List<majSitePatrimoine.InputVariables> inputList  = new List<majSitePatrimoine.InputVariables>();
        inputList.add(inputs);
        String body = '{"problemDetailDocument": {"httpStatus": 0,"problemInstance": "string","serverMessage": \n'+
            '{"longDescription": "string","messageText": "string","messageCategory": 0,\n'+
            '"programName": "string","messageNbr": 0,"callSequence": "string"},\n'+
            '"detail": "string","stackTrace": "string","title": "string","problemType": "string"}}';
        
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(300, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
        majSitePatrimoine.getinputsValue(inputList);
        System.Test.stopTest();
    }
}