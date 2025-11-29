/**
 * @description       :
 * @author            : David DIOP
 * @group             :
 * @last modified on  : 07-15-2024
 * @last modified by  : David DIOP
 **/
@isTest
public with sharing class BAT_PropagationSitePatrimoineTST {
    @testSetup static void setup(){
        List<Site__c> siteList = new List<Site__c>();
        Site__c siteRecord = new Site__c();
        siteRecord.NomProprietaire__c= 'proprietaire';
        siteRecord.Name = 'BAMAKO';
        siteRecord.TypeSite__c = 'MAISON';
        siteRecord.TECH_SynchroStatus__c = 'KO';
        siteList.add(siteRecord);
        Site__c siteRecord2 = new Site__c();
        siteRecord2.NomProprietaire__c= 'proprietaire';
        siteRecord2.Name = 'BAMAKO2';
        siteRecord2.TypeSite__c = 'MAISON';
        siteRecord2.TECH_SynchroStatus__c = 'KO';
        siteList.add(siteRecord2);
        insert siteList;
    }
    
    @isTest static void testBAT_PropagationSiteOK() {
        System.Test.startTest();
        BAT_PropagationSitePatrimoine b = new BAT_PropagationSitePatrimoine();
        database.executebatch(b);
        System.Test.stopTest();
    }
    
    @isTest
    static void callMajSiteCalloutOkValid() {
        Map<Id,Map<String,String>> inputMaps = new Map<Id,Map<String,String>>();
        Map<Id,String> inputMapError = new Map<Id,String>();
        Map<String,String> inputMap = new Map<String,String>();
        Site__c recordSite = [SELECT Id FROM Site__c WHERE  Name = 'BAMAKO'];
        inputMap.put('input_applicationSource','Y');
        inputMap.put('input_codeSystem','98');
        inputMap.put('input_origine','CRM');
        inputMap.put('input_idSite','23455254');
        inputMap.put('input_proprietaire','propri');
        inputMap.put('input_typeResidence','Residence');
        inputMap.put('input_typeSite','typeSite');
        inputMap.put('input_codeApe','ADRS');
        inputMap.put('input_IdRecordSite',recordSite.Id);
        inputMap.put('callFromApexClass','Batch');
        inputMaps.put(recordSite.Id,inputMap);
        Site__c recordSite2 = [SELECT Id,Name FROM Site__c WHERE Name = 'BAMAKO2'  ];
        inputMapError.put(recordSite2.Id,'errorMessage');
        
        String body = '{"cmRcliMajPat": {"input": {"origine": "string","applicationSource": "string","codeSysteme": "string",\n'+
            '"site": {"idSite": "string","proprietaire": "string","typeSite": "string","typeResidence": "string","codeApe": "string"},\n'+
            '"pds": {"idPds": "string","emplacementCompteur": "string","detailsEmplacement": "string"}}},"output": {"output_CodeRetour": "1"}}';
        
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(200, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
        BAT_PropagationSitePatrimoine bPro = new BAT_PropagationSitePatrimoine();
        database.executebatch(bPro);
        bPro.CallMajSiteCallout(inputMaps,inputMapError);
        System.Test.stopTest();
    }
    
    @isTest
    static void callMajSiteCalloutko() {
        Map<Id,Map<String,String>> inputMaps = new Map<Id,Map<String,String>>();
        Map<Id,String> inputMapError = new Map<Id,String>();
        Map<String,String> inputMap = new Map<String,String>();
        Site__c recordSite = [SELECT Id FROM Site__c limit 1];
        inputMap.put('input_applicationSource','Y');
        inputMap.put('input_codeSystem','98');
        inputMap.put('input_origine','CRM');
        inputMap.put('input_idSite','23455254');
        inputMap.put('input_proprietaire','propri');
        inputMap.put('input_typeResidence','Residence');
        inputMap.put('input_typeSite','typeSite');
        inputMap.put('input_codeApe','ADRS');
        inputMap.put('input_IdRecordSite',recordSite.Id);
        inputMap.put('callFromApexClass','Batch');
        inputMaps.put(recordSite.Id,inputMap);
        
        String body = '{"cmRcliMajPat": {"input": {"origine": "string","applicationSource": "string","codeSysteme": "string",\n'+
            '"site": {"idSite": "string","proprietaire": "string","typeSite": "string","typeResidence": "string","codeApe": "string"},\n'+
            '"pds": {"idPds": "string","emplacementCompteur": "string","detailsEmplacement": "string"}}},"output": {"output_CodeRetour": "0"}}';
        
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(200, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
        BAT_PropagationSitePatrimoine bPro = new BAT_PropagationSitePatrimoine();
        database.executebatch(bPro);
        bPro.CallMajSiteCallout(inputMaps,inputMapError);
        System.Test.stopTest();
    }
    
    @isTest
    static void callMajSiteCalloutko400() {
        Map<Id,Map<String,String>> inputMaps = new Map<Id,Map<String,String>>();
        Map<Id,String> inputMapError = new Map<Id,String>();
        Map<String,String> inputMap = new Map<String,String>();
        Site__c recordSite = [SELECT Id FROM Site__c limit 1];
        inputMap.put('input_applicationSource','Y');
        inputMap.put('input_codeSystem','98');
        inputMap.put('input_origine','CRM');
        inputMap.put('input_idSite','23455254');
        inputMap.put('input_proprietaire','propri');
        inputMap.put('input_typeResidence','Residence');
        inputMap.put('input_typeSite','typeSite');
        inputMap.put('input_codeApe','ADRS');
        inputMap.put('input_IdRecordSite',recordSite.Id);
        inputMap.put('callFromApexClass','Batch');
        inputMaps.put(recordSite.Id,inputMap);
        
        String body = '{"problemDetailDocument": {"httpStatus": 0,"problemInstance": "string","serverMessage":\n'+
            '{"longDescription": "string","messageText": "string","messageCategory": 0,\n'+
            '"programName": "string","messageNbr": 0,"callSequence": "string"},\n'+
            '"detail": "string","stackTrace": "string","title": "string","problemType": "string"}}';
        
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(400, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
        BAT_PropagationSitePatrimoine bPro = new BAT_PropagationSitePatrimoine();
        database.executebatch(bPro);
        bPro.CallMajSiteCallout(inputMaps,inputMapError);
        System.Test.stopTest();
    }
    
    @isTest
    static void callMajSiteCalloutko500() {
        Map<Id,Map<String,String>> inputMaps = new Map<Id,Map<String,String>>();
        Map<Id,String> inputMapError = new Map<Id,String>();
        Map<String,String> inputMap = new Map<String,String>();
        Site__c recordSite = [SELECT Id FROM Site__c limit 1];
        inputMap.put('input_applicationSource','Y');
        inputMap.put('input_codeSystem','98');
        inputMap.put('input_origine','CRM');
        inputMap.put('input_idSite','23455254');
        inputMap.put('input_proprietaire','propri');
        inputMap.put('input_typeResidence','Residence');
        inputMap.put('input_typeSite','typeSite');
        inputMap.put('input_codeApe','ADRS');
        inputMap.put('input_IdRecordSite',recordSite.Id);
        inputMap.put('callFromApexClass','Batch');
        inputMaps.put(recordSite.Id,inputMap);
        
        String body = '{"problemDetailDocument": {"httpStatus": 0,"problemInstance": "string","serverMessage":\n'+
            '{"longDescription": "string","messageText": "string","messageCategory": 0,\n'+
            '"programName": "string","messageNbr": 0,"callSequence": "string"},\n'+
            '"detail": "string","stackTrace": "string","title": "string","problemType": "string"}}';
        
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(500, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
        BAT_PropagationSitePatrimoine bPro = new BAT_PropagationSitePatrimoine();
        database.executebatch(bPro);
        bPro.CallMajSiteCallout(inputMaps,inputMapError);
        System.Test.stopTest();
    }
    @isTest
    static void callMajSiteCalloutkoDefault() {
        Map<Id,Map<String,String>> inputMaps = new Map<Id,Map<String,String>>();
        Map<Id,String> inputMapError = new Map<Id,String>();
        Map<String,String> inputMap = new Map<String,String>();
        Site__c recordSite = [SELECT Id FROM Site__c limit 1];
        inputMap.put('input_applicationSource','Y');
        inputMap.put('input_codeSystem','98');
        inputMap.put('input_origine','CRM');
        inputMap.put('input_idSite','23455254');
        inputMap.put('input_proprietaire','propri');
        inputMap.put('input_typeResidence','Residence');
        inputMap.put('input_typeSite','typeSite');
        inputMap.put('input_codeApe','ADRS');
        inputMap.put('input_IdRecordSite',recordSite.Id);
        inputMap.put('callFromApexClass','Batch');
        inputMaps.put(recordSite.Id,inputMap);
        
        String body = '{"problemDetailDocument": {"httpStatus": 0,"problemInstance": "string","serverMessage":\n'+
            '{"longDescription": "string","messageText": "string","messageCategory": 0,\n'+
            '"programName": "string","messageNbr": 0,"callSequence": "string"},\n'+
            '"detail": "string","stackTrace": "string","title": "string","problemType": "string"}}';
        
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(300, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
        BAT_PropagationSitePatrimoine bPro = new BAT_PropagationSitePatrimoine();
        database.executebatch(bPro);
        bPro.CallMajSiteCallout(inputMaps,inputMapError);
        System.Test.stopTest();
    }
}