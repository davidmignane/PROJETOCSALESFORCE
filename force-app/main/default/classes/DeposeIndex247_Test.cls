/**
 * @description       :
 * @author            : David DIOP
 * @group             :
 * @last modified on  : 08-01-2024
 * @last modified by  : David DIOP
 **/
@isTest
public with sharing class DeposeIndex247_Test {
    @testSetup static void setup(){
        Account a = TestDataFactory.createAccount();
        insert a;
        
        Case c = TestDataFactory.createCase(a);
        c.Origin = 'Phone';
        c.TECH_SynchroStatus__c = 'A synchroniser';
        insert c;
        System.debug(c.Id);
        
        String parcours = 'DeposeIndex';
        String etape = 'WS004';
        String donneesParcours = '{"input_WS009_TypeReleve":"50","input_WS009_SourceReleve":"TEL","input_WS009_Origine":"CRM",\n'+
            '"input_WS009_Index":100,"input_WS009_IdPds":"0419244685","input_WS009_HorodateReleve":"26-07-2024 00:00:00",\n'+
            '"input_WS009_CodeSysteme":"98","input_WS004_Utilisateur":"IEM","input_WS004_Origine":"CRM","input_WS004_Niveau1":"IND","input_WS004_MethodeContact":"EM",\n'+
            '"input_WS004_IdSite":"0419244638","input_WS004_IdCompte":"2748114239","input_WS004_IdActeur":"0649401526",\n'+
            '"input_WS004_Commentaire":"TEST","input_WS004_CodeSysteme":"98","input_TypologieDemande":"a0MG5000000SROoMAO",\n'+
            '"input_TypeDemande":"IND","input_SubjectDemande":"IND - Dépose d\'Index (valide) ",\n'+
            '"input_StatusDemande":"Clôturée Traitée sans contact sortant","input_SousTypeDemande":"Dépose d\'Index (valide)",\n'+
            '"input_NatureDemande":"Demande","input_IdRecordCase":"'+c.Id+'","input_PriorityDemande":"Medium",\n'+
            '"input_AutomationDate_HeureDemande":"2024-07-26T12:39:07.296Z","input_DescriptionDemande":"david diop"}';
        DonneeParcours__c dp = TestDataFactory.createDonneeParcours(etape,parcours,donneesParcours);
        insert dp;
    }
    @isTest
    static void DeposeIndex247Set() {
        DonneeParcours__c dp = [SELECT Id FROM DonneeParcours__c limit 1];
        DeposeIndex247.FlowVariables inputs  = new DeposeIndex247.FlowVariables();
        inputs.isGet = True;
        inputs.donneesParcoursId = dp.Id;
        
        List<DeposeIndex247.FlowVariables> inputList = new List<DeposeIndex247.FlowVariables>();
        inputList.add(inputs);
        DeposeIndex247.DeposeIndex247(inputList);
    }
    @isTest static void DeposeIndex247Get() {
        DeposeIndex247.FlowVariables inputs  = new DeposeIndex247.FlowVariables();
        inputs.isGet = False;
        inputs.etape = 'WS009';
        inputs.statut = 'KO';
        inputs.parcours = 'DeposeIndex';
        inputs.input_DescriptionDemande = '';
        //inputs.input_AutomationDate_HeureDemande = DateTime()
        inputs.input_IdRecordCase = '2342355335';
        inputs.input_NatureDemande = 'Demande';
        inputs.input_PriorityDemande = 'Medium';
        inputs.input_SousTypeDemande = 'SousType';
        inputs.input_StatusDemande = 'Clôturée Traitée sans contact sortant';
        inputs.input_SubjectDemande = '';
        inputs.input_TypeDemande = 'IND';
        inputs.input_TypologieDemande = 'fsfsdgsdgsg';
        inputs.input_WS004_CodeSysteme = '98';
        inputs.input_WS004_Com1 = '';
        inputs.input_WS004_Com2 = '';
        inputs.input_WS004_Com3 = '';
        inputs.input_WS004_Commentaire = 'commentaire';
        inputs.input_WS004_IdActeur = '1321244343';
        inputs.input_WS004_IdActeuraContacter = '';
        inputs.input_WS004_IdCompte = '3245335334';
        inputs.input_WS004_IdSite = '235525255637';
        inputs.input_WS004_MethodeContact = 'EM';
        inputs.input_WS004_Niveau1 = 'IND';
        inputs.input_WS004_Origine ='CRM';
        inputs.input_WS004_Utilisateur = 'IEM';
        inputs.input_WS009_CodeSysteme = '98';
        inputs.input_WS009_HorodateReleve = '';
        inputs.input_WS009_IdCompteur = '5436456463';
        inputs.input_WS009_IdPds = '46456456765';
        inputs.input_WS009_Index = 10;
        inputs.input_WS009_Origine = 'CRM';
        inputs.input_WS009_SourceReleve = 'source';
        inputs.input_WS009_TypeReleve = 'type';
        
        List<DeposeIndex247.FlowVariables> inputList = new List<DeposeIndex247.FlowVariables>();
        inputList.add(inputs);
        DeposeIndex247.DeposeIndex247(inputList);
    }
}