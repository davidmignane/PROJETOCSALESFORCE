/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 10-06-2025
 * @last modified by  : Ariane TANGUY
 * DD -  03/10/2025 - 383490 - Eviter la perte de classe de recouvrement lors des modifications ILIADE vers Odyssée
**/
@isTest
public with sharing class MajClientModPersonTST {
    private static final String USERNAME = 'suezrcdadminuser@suez.com.env';
    @testSetup static void setup(){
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
            // Create an account
            Account a = TestDataFactory.createAccount();
            insert a;
            
            // Create an EF
            EntiteFacturation__c e = TestDataFactory.createEntiteFacturation(a);
            insert e;
        }
    }
    
    @isTest 
    static void creationDossierOKRetour0() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        MajClientModPerson.InputVariables inputs  = new MajClientModPerson.InputVariables();
        inputs.Input_ActEnt = '98';
        inputs.Input_Civilite = 'ss';
        inputs.Input_client_GrandCompte = 'f';
        inputs.Input_cmu = '';
        inputs.Input_ClasseClient = 'PRO'; 
        List<MajClientModPerson.InputVariables> inputList  = new List<MajClientModPerson.InputVariables>();
        inputList.add(inputs);
        
        String body = '{"cmRcliMod2": {"client": [{"supTel2": "string","supTel1": "string","supTel3": "string","majAdresse": "string",' + 
            '"typeResidence": "string","typeSite": "string",\n'+
            '"telFixe": "string","cpltNom": "string","codePays": "string","id": "string","nomTitulaire4": "string","nomTitulaire3": "string",\n'+
            '"nomTitulaire2": "string","civilite": "string","nomTitulaire1": "string","voieSeul": "string","voie": "string","emailDupli1": "string",\n'+
            '"emailDupli2": "string","origine": "string","emailDupli3": "string","eFacture": "string","dateNaissanceTitulaire4": "string","dateNaissanceTitulaire3": "string",\n'+
            '"dateNaissanceTitulaire2": "string","numSeul": "string","critereEnvoiCompte": "string", "codeSiret": "string","codeInsee": "string",\n'+
            '"dateNaissanceTitulaire1": "string","modeContact": "string","codeHexavia": "string","codeNaf": "string","clientGrandCompte": "string","codeRetour": "0",\n'+
            '"telBureau": "string","cmu": "string","codeApe": "string","nom": "string","statutOccupant": "string","cpltVoie": "string","telMob": "string",' + 
            '"actEnt": "string","emailDupliO": "string",\n'+
            '"prenom": "string","email": "string","ville": "string","inscritEnligne": "string","cpltVille": "string","typeInscription": "string",\n'+
            '"message": {"codeMessage": "string","typeMessage": "string"},"cp": "string","idRap": "string","lieuNaissanceTitulaire2": "string",' + 
            '"lieuNaissanceTitulaire1": "string","lieuNaissanceTitulaire4": "string",\n'+
            '"lieuNaissanceTitulaire3": "string","descrNec": "string","nonEligibleCoupure": "string","typePortail": "string"}]}}';
        System.runAs(userTest){
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(200, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);  
        MajClientModPerson.getinputsValue(inputList);
        System.Test.stopTest();
        }
    }
    
    @isTest 
    static void creationDossierOKRetour1() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        MajClientModPerson.InputVariables inputs  = new MajClientModPerson.InputVariables();
        inputs.Input_ActEnt = '98';
        inputs.Input_Civilite = 'ss';
        inputs.Input_client_GrandCompte = 'f';
        inputs.Input_cmu = '';        
        inputs.Input_ClasseClient = 'PRO'; 
        List<MajClientModPerson.InputVariables> inputList  = new List<MajClientModPerson.InputVariables>();
        inputList.add(inputs);
        
        String body = '{"cmRcliMod2": {"client": [{"supTel2": "string","supTel1": "string","supTel3": "string","majAdresse": "string","typeResidence": "string",' + 
            '"typeSite": "string",\n'+
            '"telFixe": "string","cpltNom": "string","codePays": "string","id": "string","nomTitulaire4": "string","nomTitulaire3": "string",\n'+
            '"nomTitulaire2": "string","civilite": "string","nomTitulaire1": "string","voieSeul": "string","voie": "string","emailDupli1": "string",\n'+
            '"emailDupli2": "string","origine": "string","emailDupli3": "string","eFacture": "string","dateNaissanceTitulaire4": "string","dateNaissanceTitulaire3": "string",\n'+
            '"dateNaissanceTitulaire2": "string","numSeul": "string","critereEnvoiCompte": "string", "codeSiret": "string","codeInsee": "string",\n'+
            '"dateNaissanceTitulaire1": "string","modeContact": "string","codeHexavia": "string","codeNaf": "string","clientGrandCompte": "string","codeRetour": "1",\n'+
            '"telBureau": "string","cmu": "string","codeApe": "string","nom": "string","statutOccupant": "string","cpltVoie": "string","telMob": "string",' + 
            '"actEnt": "string","emailDupliO": "string",\n'+
            '"prenom": "string","email": "string","ville": "string","inscritEnligne": "string","cpltVille": "string","typeInscription": "string",\n'+
            '"message": {"codeMessage": "string","typeMessage": "string"},"cp": "string","idRap": "string","lieuNaissanceTitulaire2": "string",' + 
            '"lieuNaissanceTitulaire1": "string","lieuNaissanceTitulaire4": "string",\n'+
            '"lieuNaissanceTitulaire3": "string","descrNec": "string","nonEligibleCoupure": "string","typePortail": "string"}]}}';
       System.runAs(userTest){
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(200, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);  
        MajClientModPerson.getinputsValue(inputList);
        System.Test.stopTest();
       }
    }
    
    @isTest 
    static void creationDossierOKGdNbEF() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        MajClientModPerson.InputVariables inputs  = new MajClientModPerson.InputVariables();
        inputs.Input_ActEnt = '98';
        inputs.Input_Civilite = 'ss';
        inputs.Input_client_GrandCompte = 'f';
        inputs.Input_cmu = '';        
        inputs.Input_ClasseClient = 'PRO'; 
        List<MajClientModPerson.InputVariables> inputList  = new List<MajClientModPerson.InputVariables>();
        for(Integer i = 0; i<10; i++){
            inputList.add(inputs);
        }
        
        String body = '{"cmRcliMod2": {"client": [{"supTel2": "string","supTel1": "string","supTel3": "string","majAdresse": "string","typeResidence": "string",' + 
            '"typeSite": "string",\n'+
            '"telFixe": "string","cpltNom": "string","codePays": "string","id": "string","nomTitulaire4": "string","nomTitulaire3": "string",\n'+
            '"nomTitulaire2": "string","civilite": "string","nomTitulaire1": "string","voieSeul": "string","voie": "string","emailDupli1": "string",\n'+
            '"emailDupli2": "string","origine": "string","emailDupli3": "string","eFacture": "string","dateNaissanceTitulaire4": "string","dateNaissanceTitulaire3": "string",\n'+
            '"dateNaissanceTitulaire2": "string","numSeul": "string","critereEnvoiCompte": "string", "codeSiret": "string","codeInsee": "string",\n'+
            '"dateNaissanceTitulaire1": "string","modeContact": "string","codeHexavia": "string","codeNaf": "string","clientGrandCompte": "string","codeRetour": "1",\n'+
            '"telBureau": "string","cmu": "string","codeApe": "string","nom": "string","statutOccupant": "string","cpltVoie": "string","telMob": "string",' + 
            '"actEnt": "string","emailDupliO": "string",\n'+
            '"prenom": "string","email": "string","ville": "string","inscritEnligne": "string","cpltVille": "string","typeInscription": "string",\n'+
            '"message": {"codeMessage": "string","typeMessage": "string"},"cp": "string","idRap": "string","lieuNaissanceTitulaire2": "string",' + 
            '"lieuNaissanceTitulaire1": "string","lieuNaissanceTitulaire4": "string",\n'+
            '"lieuNaissanceTitulaire3": "string","descrNec": "string","nonEligibleCoupure": "string","typePortail": "string"}]}}';
        System.runAs(userTest){
            System.Test.startTest();
            SendAckMock mck = new SendAckMock(200, 'OK', body);
            System.Test.setMock(HttpCalloutMock.class, mck);  
            MajClientModPerson.getinputsValue(inputList);
            System.Test.stopTest();
        }
    }
    
    @isTest 
    static void creationDossierKO400() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        MajClientModPerson.InputVariables inputs  = new MajClientModPerson.InputVariables();
        inputs.Input_ActEnt = '98';
        inputs.Input_Civilite = 'ss';
        inputs.Input_client_GrandCompte = 'f';
        inputs.Input_cmu = '';
        List<MajClientModPerson.InputVariables> inputList  = new List<MajClientModPerson.InputVariables>();
        inputList.add(inputs);
        
        String body = '{"problemDetailDocument": {"httpStatus": 0,"problemInstance": "string","serverMessage": {"longDescription": "string",' + 
            '"messageText": "string","messageCategory": 0,\n'+
            '"programName": "string","messageNbr": 0,"callSequence": "string"},\n'+
            '"detail": "string","stackTrace": "string","title": "string","problemType": "string"}}';
        System.runAs(userTest){
            System.Test.startTest();
            SendAckMock mck = new SendAckMock(400, 'KO', body);
            System.Test.setMock(HttpCalloutMock.class, mck);  
            MajClientModPerson.getinputsValue(inputList);
            System.Test.stopTest();
        }
    }
    
    @isTest 
    static void creationDossierKO500() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        MajClientModPerson.InputVariables inputs  = new MajClientModPerson.InputVariables();
        inputs.Input_ActEnt = '98';
        inputs.Input_Civilite = 'ss';
        inputs.Input_client_GrandCompte = 'f';
        inputs.Input_cmu = '';
        List<MajClientModPerson.InputVariables> inputList  = new List<MajClientModPerson.InputVariables>();
        inputList.add(inputs);
        
        String body = '{"problemDetailDocument": {"httpStatus": 0,"problemInstance": "string","serverMessage": {"longDescription": "string",' + 
            '"messageText": "string","messageCategory": 0,\n'+
            '"programName": "string","messageNbr": 0,"callSequence": "string"},\n'+
            '"detail": "string","stackTrace": "string","title": "string","problemType": "string"}}';
        System.runAs(userTest){
            System.Test.startTest();
            SendAckMock mck = new SendAckMock(500, 'KO', body);
            System.Test.setMock(HttpCalloutMock.class, mck);  
            MajClientModPerson.getinputsValue(inputList);
            System.Test.stopTest();
        }
    }
    
    @isTest 
    static void creationDossierKOExcep() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        MajClientModPerson.InputVariables inputs = new MajClientModPerson.InputVariables();
        inputs.Input_ActEnt = '98';
        inputs.Input_Civilite = 'ss';
        inputs.Input_client_GrandCompte = 'f';
        inputs.Input_cmu = '';
        List<MajClientModPerson.InputVariables> inputList  = new List<MajClientModPerson.InputVariables>();
        inputList.add(inputs);
        
        String body = '{"problemDetailDocument": {"httpStatus": 0,"problemInstance": "string","serverMessage": {"longDescription": "string",' + 
            '"messageText": "string","messageCategory": 0,\n'+
            '"programName": "string","messageNbr": 0,"callSequence": "string"},\n'+
            '"detail": "string","stackTrace": "string","title": "string","problemType": "string"}}';
        System.runAs(userTest){
            System.Test.startTest();
            SendAckMock mck = new SendAckMock(100, 'KO', body);
            System.Test.setMock(HttpCalloutMock.class, mck);  
            MajClientModPerson.getinputsValue(inputList);
            System.Test.stopTest();
        }    
    }
}