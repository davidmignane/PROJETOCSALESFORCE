/**
 * @description       : 
 * @author            : Amara DIABATE
 * @group             : 
 * @last modified on  : 07-26-2024
 * @last modified by  : Amara DIABATE
**/
@isTest
public with sharing class ParcoursDepart24_7_Test {

     @testSetup static void setup(){
        Account a = TestDataFactory.createAccount();
        insert a;
        
        Case c = TestDataFactory.createCase(a);
        c.Origin = 'Phone';
        c.TECH_SynchroStatus__c = 'A synchroniser';
        insert c;
        System.debug(c.Id);
        
        String parcours = 'Arrivee';
        String etape = 'WS016';

        String donneesParcours =  '{"CodePostalEF":"75000","idCompte":"236598741","Input_idSP1":"2356",\n'+
        '"toto EF":"toto EF","NumVoieEF":"23","PaysEF":"FR",\n'+
        '"VilleEF":"PARIS","Input_MatriculeVoieHexavia":"123234","Input_idDemande":"12345673",\n'+
        '"Input_editionFacturePapier":"test facture","Input_demande":"",\n'+
        '"input_Adressecomplement3":"test","callFromBatch":"false",\n'+
        '"WS011_Input_CoherenceIndex":"test","WS011_Input_idDemande":"12345678",\n'+
        '"WS011_Input_Releve_Sp1":"test","Input_origine":"CRM","input_AdresseEfModifie":"test",\n'+
        '"WS011_Input_editionFacturePapier":"test","WS011_Input_type_parcours":"DEPART",\n'+
        '"WS011_Input_type_releve_sp1":"test","WS011_Input_idSP":"test"}';
        DonneeParcours__c dp = TestDataFactory.createDonneeParcours(etape,parcours,donneesParcours);
        insert dp;
    }
    @isTest static void ParcoursDepart24_7_Test() {
        ParcoursDepart24_7.FlowVariables inputs  = new ParcoursDepart24_7.FlowVariables();
        inputs.isGet = False;
        inputs.etape = 'WS011';
        inputs.statut = 'KO';
        inputs.parcours = 'Depart';

        inputs.CodePostalEF = '75000';
        inputs.idCompte = '236598741';
        inputs.Input_idSP1 = '2356';       
        inputs.NomEF = 'toto EF';
        inputs.NumVoieEF = '23';
        inputs.PaysEF = 'FRA';
        inputs.VilleEF = 'PARIS';
        inputs.Input_MatriculeVoieHexavia = '123456';
        inputs.Input_idDemande = '23654789';
        inputs.Input_editionFacturePapier = 'test facture';
        inputs.Input_demande = '';
        inputs.input_Adressecomplement3 = 'test';
        inputs.input_Adressecomplement2 = 'test';
        inputs.input_Adressecomplement = 'test complement';
        inputs.Input_origine='CRM';
        inputs.input_AdresseEfModifie='test';

        
        // WS011
        inputs.callFromBatch = 'FALSE';
        inputs.WS011_Input_CoherenceIndex = 'test';
        inputs.WS011_Input_idDemande = '23654789';
        inputs.WS011_Input_dateDepart = DateTime.newInstance(2024, 3, 16, 12, 6, 13);
        inputs.WS011_Input_editionFacturePapier = 'test facture';
        inputs.WS011_Input_Releve_Sp1 = 'test';
        inputs.WS011_Input_Source_Releve_Sp1 = '';
        inputs.WS011_Input_type_parcours = 'DEPART';
        inputs.WS011_Input_type_releve_sp1 ='test';
        inputs.WS011_Input_idSP1 = 'test';

        List<ParcoursDepart24_7.FlowVariables> inputList = new List<ParcoursDepart24_7.FlowVariables>();
        inputList.add(inputs);
        ParcoursDepart24_7.ParcoursDepart24_7(inputList);
    }

    @isTest static void ParcoursDepart24_7_GetTest() {
          DonneeParcours__c dp = [SELECT Id FROM DonneeParcours__c limit 1];
        ParcoursDepart24_7.FlowVariables inputs  = new ParcoursDepart24_7.FlowVariables();
        inputs.isGet = TRUE;
        inputs.donneesParcoursId = dp.Id;
       
        List<ParcoursDepart24_7.FlowVariables> inputList = new List<ParcoursDepart24_7.FlowVariables>();
        inputList.add(inputs);
        ParcoursDepart24_7.ParcoursDepart24_7(inputList);
    }
}