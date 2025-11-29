@isTest
public with sharing class ParcoursArrivee247_Test {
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

        String donneesParcours =  '{"input_WS019_Voie":"RUE DUNOIS","input_WS019_Ville":"PARIS","input_WS019_TypePaiement":"R",\n'+
        '"input_WS019_Titulaire":"KHERBOUCHE, NICOLAS","input_WS019_TelMob":"","input_WS019_Pays":"",\n'+
        '"input_WS019_NumVoie":"32","input_WS019_Mail":"","input_WS019_LieuSignature":"PARIS",\n'+
        '"input_WS019_IdCompte":"982748114239","input_WS019_Iban":"FR7630001007941234567890185",\n'+
        '"input_WS019_DateSignature":"12/08/2024 12 :26 :00","input_WS019_CpltVoie":"32 RUE DUNOIS",\n'+
        '"input_WS019_CP":"75013","input_WS018_OdyCompteIdMandat":"982748114239",\n'+
        '"input_WS018_OrigineMandat":"AUTO","input_WS017_OdyCompteIdMandat":"982748114239",\n'+
        '"input_WS016_Ville":"PARIS","input_WS016_TypeResidence":"PRINCIP",\n'+
        '"input_WS016_TypeReleveSp1":"Relevé client","input_WS016_TypeParcours":"ARRIVEE",\n'+
        '"input_WS016_TitulaireCompte":"NICOLAS KHERBOUCHE","input_WS016_Titulaire1Nom":"KHERBOUCHE",\n'+
        '"input_WS016_Titulaire1LieuNaissance":"","input_WS016_Titulaire1DateNaissance":"",\n'+
         '"input_WS016_TelephoneMobile":"","input_WS016_TelephoneFixe":"",\n'+
         '"input_WS016_StatutOccupant":"PROPRIO","input_WS016_SourceReleveSp1":"Téléphone",\n'+
         '"input_WS016_Rue":"32 RUE DUNOIS","input_WS016_ReleveSp1":"12","input_WS016_Prelevement":"O",\n'+
         '"input_WS016_Periode":"M","input_WS016_MontantEcheance":3000,\n'+
         '"input_WS016_ModeContactPrivilegie":"O","input_WS016_Origine":"CRM","input_WS016_Mensualisation":"O",\n'+
         '"input_WS016_IdSp1":"0419244685","input_WS016_IdDemande":"00005194",\n'+
         '"input_WS016_IdCompte":"2748114239","input_WS016_Iban":"FR7630001007941234567890185",\n'+
         '"input_WS016_EditionFacturePapier":"NON","input_WS016_DateArrivee":"12/08/2024 14:26",\n'+
         '"input_WS016_CP":"75013","input_WS016_CoherenceIndex":"KO","input_WS016_CmpVoie":"Bâtiment 3",\n'+
         '"input_WS016_CmpVille":"","input_WS016_CmpNom":"APPT 21","input_WS016_Civilite":"M",\n'+
         '"input_WS016_AlerteFuite":"O","input_SiteRecordId":"a0A26000007MQqiEAG","input_SurfaceTerrainSite":70,\n'+
         '"input_SurfaceLogementSite":25,"input_TypeSite":"APPART","input_TypeResidenceSite":"PRINCIP",\n'+
         '"input_NombreOccupantsSite":"2","input_JardinPiscineSite":"Jardin","input_PrelevementMensuel":"Prélèvement mensuel ",\n'+
         '"input_PrelevementAEcheance":"Prélèvement à échéance","input_ModeDePaiementChoix":"Prélèvement mensuel ",\n'+
         '"input_RecordId":"'+c.Id+'","input_TypologieDemande":"a0MG5000000SROgMAO","input_TypeDemande":"ARR",\n'+
         '"input_SubjectDemande":"ARR Arrivée Client - Arrivée Client relevé confiance",\n'+
         '"input_StatusDemande":"Clôturée Traitée sans contact sortant","input_SousTypeDemande":"Arrivée client relevé confiance",\n'+
         '"input_DescriptionDemande":"test arrivée"}';
        DonneeParcours__c dp = TestDataFactory.createDonneeParcours(etape,parcours,donneesParcours);
        insert dp;
    }
    @isTest
    static void Arrivee247Set() {
        DonneeParcours__c dp = [SELECT Id FROM DonneeParcours__c limit 1];
        ParcoursArrivee247.FlowVariables inputs  = new ParcoursArrivee247.FlowVariables();
        inputs.isGet = TRUE;
        inputs.donneesParcoursId = dp.Id;
        
        List<ParcoursArrivee247.FlowVariables> inputList = new List<ParcoursArrivee247.FlowVariables>();
        inputList.add(inputs);
        ParcoursArrivee247.ParcoursArrivee247(inputList);
    }
    
    @isTest static void Arrivee247Get() {
        ParcoursArrivee247.FlowVariables inputs  = new ParcoursArrivee247.FlowVariables();
        inputs.isGet = False;
        inputs.etape = 'WS016';
        inputs.statut = 'KO';
        inputs.parcours = 'Arrivee';
        inputs.input_DescriptionDemande = '';
        inputs.input_RecordId = '2342355335';
        inputs.input_SousTypeDemande = 'SousType';
        inputs.input_StatusDemande = 'Clôturée Traitée sans contact sortant';
        inputs.input_SubjectDemande = '';
        inputs.input_TypeDemande = 'IND';
        inputs.input_TypologieDemande = 'fsfsdgsdgsg';
        inputs.input_ModeDePaiementChoix = '98';
        inputs.input_PrelevementAEcheance = 'test';
        inputs.input_PrelevementMensuel = 'test';

        inputs.input_JardinPiscineSite = 'dff';
        inputs.input_NombreOccupantsSite = 'test';
        inputs.input_TypeResidenceSite = 'site';
        inputs.input_TypeSite = 'commentaire';
        inputs.input_SurfaceLogementSite = 10;
        inputs.input_SurfaceTerrainSite = 35;
        inputs.input_SiteRecordId = '3245335334';

        inputs.input_WS016_AlerteFuite = '235525255637';
        inputs.input_WS016_Civilite = 'EM';
        inputs.input_WS016_CmpNom = 'IND';
        inputs.input_WS016_CmpVille ='CRM';
        inputs.input_WS016_CmpVoie = 'IEM';
        inputs.input_WS016_CoherenceIndex = '98';
        inputs.input_WS016_CP = '35343';
        inputs.input_WS016_DateArrivee = '5436456463';
        inputs.input_WS016_EditionFacturePapier = '46456456765';
        inputs.input_WS016_Iban = '10';
        inputs.input_WS016_IdDemande = 'CRM';
        inputs.input_WS016_IdSp1 = 'source';
        inputs.input_WS016_Mensualisation = 'type';

        inputs.input_WS016_MontantEcheance = 10;
        inputs.input_WS016_Periode = 'type';
        inputs.input_WS016_ReleveSp1 = 'type';
        inputs.input_WS016_Rue = 'type';
        inputs.input_WS016_Rum = 'type';
        inputs.input_WS016_SourceReleveSp1 = 'type';
        inputs.input_WS016_StatutOccupant = 'type';
        inputs.input_WS016_TelephoneFixe = 'type';
        inputs.input_WS016_TelephoneMobile = 'type';
        inputs.input_WS016_Titulaire1DateNaissance = 'type';
        inputs.input_WS016_Titulaire1LieuNaissance = 'type';
        inputs.input_WS016_Titulaire1Nom = 'type';
        inputs.input_WS016_TitulaireCompte = 'type';
        inputs.input_WS016_TypeParcours = 'source';
        inputs.input_WS016_TypeReleveSp1 = 'source';
        inputs.input_WS016_TypeResidence = 'source';
        inputs.input_WS016_Ville = 'source';
        inputs.input_WS016_Origine='CRM';
        inputs.input_WS016_Prelevement='O';
        inputs.input_WS016_ModeContactPrivilegie='O';
        inputs.input_WS016_IdCompte='2748114239';
        inputs.input_WS017_OdyCompteIdMandat = '7657672376735';
        inputs.input_WS018_OdyCompteIdMandat = '7657672376735';
        inputs.input_WS018_OrigineMandat = 'AUTO';
        inputs.input_WS019_CP = '95000';
        inputs.input_WS019_CpltVoie = 'CRM';
        inputs.input_WS019_DateSignature = 'SIGNATURE';
        inputs.input_WS019_Iban = 'IBANHUHUHKD';
        inputs.input_WS019_IdCompte = 'IBANHUHUHKD';
        inputs.input_WS019_LieuSignature = 'IBANHUHUHKD';
        inputs.input_WS019_Mail = 'd@g.com';
        inputs.input_WS019_NumVoie = '12';
        inputs.input_WS019_Pays = 'PAYS';
        inputs.input_WS019_Rum = 'rum12';
        inputs.input_WS019_TelMob = 'telMob';
        inputs.input_WS019_Titulaire = 'titulaire';
        inputs.input_WS019_TypePaiement = 'paiement';
        inputs.input_WS019_Ville = 'ville';
        inputs.input_WS019_Voie = 'voie';

        List<ParcoursArrivee247.FlowVariables> inputList = new List<ParcoursArrivee247.FlowVariables>();
        inputList.add(inputs);
        ParcoursArrivee247.ParcoursArrivee247(inputList);
    }
}