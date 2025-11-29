/**
 * @description       :
 * @author            : David DIOP
 * @group             :
 * @last modified on  : 09-04-2025
 * @last modified by  : Amara DIABATE
 * * 02/09/2025 - DD - 385579 - Améliorer la robustesse du batch de rattrapage
 **/
@isTest
public with sharing class BAT_RattrapageWS247Test {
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
        //Set<Object> setName = new Set<Object>();
        //ILI_Cls001_Factoty_TST.addCustomPermToUser(execUser.Id, new Set<String>{'CP008_CreationDossier'});
        system.debug('###Opportunity_TRG_TST:testSetup::nb requetes soql executees: 1 ' + system.Limits.getQueries());
        System.runAs(execUser){
                 // parcours index
        Account a = TestDataFactory.createAccount();
        insert a;
        
        EntiteFacturation__c ef = TestDataFactory.createEntiteFacturation(a);
        ef.CompteClient__c=a.Id;
        ef.ODYCompteID__c = '343546646';
        insert ef;  
         system.debug('###Opportunity_TRG_TST:testSetup::nb requetes soql executees: ef ' + system.Limits.getQueries());
        Case[] caseList = new Case[]{};

        //cas d'usage : parcours arrivée
        Case caseArrivee = TestDataFactory.createCase(a);
        caseArrivee.Origin = 'Phone';
        caseArrivee.TECH_SynchroStatus__c = 'A synchroniser';
        caseArrivee.Subject = 'Case arrivee';
        caseArrivee.EntiteDeFacturationDemande__c = ef.id;
        caseList.add(caseArrivee);
        //cas d'usage parcours DiagAss
         Case caseDiagAss = TestDataFactory.createCase(a);
        caseDiagAss.Origin = 'Phone';
        caseDiagAss.TECH_SynchroStatus__c = 'A synchroniser';
        caseDiagAss.Subject = 'Case DiagAss';
        caseDiagAss.EntiteDeFacturationDemande__c = ef.id;
        caseList.add(caseDiagAss);

        Case c = TestDataFactory.createCase(a);
        c.Origin = 'Phone';
        c.TECH_SynchroStatus__c = 'A synchroniser';
        c.EntiteDeFacturationDemande__c = ef.id;
        caseList.add(c);
        
        Case caseDiagAssRap = TestDataFactory.createCase(a);
        caseDiagAssRap.Origin = 'Phone';
        caseDiagAssRap.TECH_SynchroStatus__c = 'A synchroniser';
        caseDiagAssRap.Subject = 'Case DiagAss';
        caseDiagAssRap.EntiteDeFacturationDemande__c = ef.id;
        caseList.add(caseDiagAssRap);


        insert caseList;
        
        Site__c siteRecord = TestDataFactory.createSite('TEST');
        siteRecord.CompteClient__c = a.Id;
        siteRecord.TECH_SynchroStatus__c  = 'CallRap247';
        insert siteRecord;
        
        SObject[ ] records = new SObject[]{};
        system.debug('###Opportunity_TRG_TST:testSetup::nb requetes soql executees: 2 ' + system.Limits.getQueries());
        Transcodification__c[] transco = new Transcodification__c[]{
            new Transcodification__c(input1__c='IND', output4__c='TRUE', Type__c='creationDossier'),
            new Transcodification__c(input1__c='PRE',input2__c='Assainissement',input3__c='Enquête conformité',output2__c='PRE ASS COL',output4__c='TRUE', Type__c='creationDossier'),
            new Transcodification__c(input1__c='7365',output4__c='TRUE',output1__c='Syndicat inter hospitalier', Type__c='CatJuridiquePublicPrive'),
            new Transcodification__c(input1__c='20250',input2__c='7365',output4__c='TRUE',output1__c='Syndicat inter hospitalier', Type__c='NafPmSegmentationGc'),
            new Transcodification__c(input1__c='Propriétaire',input2__c='7365',output4__c='TRUE',output1__c='Syndicat inter hospitalier', Type__c='StatutOccupantEF')
        };
        records.addAll(transco);
        //insert transco;
       
         //création type de demandes
        TypeDemande__c[] typeDemandes = new TypeDemande__c[]{
                new TypeDemande__c(
                     Name='DEP Départ Client - Départ client relevé confiance',
                     Type__c='DEP',SousType__c='Départ client relevé confiance',
                     Categorie__c='Eau'),
                new TypeDemande__c(
                     Name='ARR Arrivée client - Arrivée client relevé confiance',
                     Type__c='ARR',
                     Categorie__c='EAU'),
                 new TypeDemande__c(
                     Name='MPA Mensualisation Prélèvement - Prélèvement adhérer',
                     Type__c='MPA',
                       Categorie__c='EAU',
                     SousType__c='Prélèvement adhérer'),
                    new TypeDemande__c(
                     Name='MPA Mensualisation Prélèvement - Mensualisation adhérer',
                     Type__c='MPA',
                       Categorie__c='EAU',
                     SousType__c='Prélèvement adhérer')};
         records.addAll(typeDemandes);
         insert records;
        //insert typeDemandes;
        
        // depose index
        String parcours = 'DeposeIndex';
        String etape = 'WS004';
        String donneesParcours = '{"input_WS009_TypeReleve":"50","input_WS009_SourceReleve":"TEL","input_WS009_Origine":"CRM",\n'+
            '"input_WS009_Index":100,"input_WS009_IdPds":"0419244685","input_WS009_HorodateReleve":"26-07-2024 00:00:00",\n'+
            '"input_WS009_CodeSysteme":"98","input_WS004_Utilisateur":"IEM","input_WS004_Origine":"CRM","input_WS004_Niveau1":"IND","input_WS004_MethodeContact":"EM",\n'+
            '"input_WS004_IdSite":"0419244638","input_WS004_IdCompte":"2748114239","input_WS004_IdActeur":"0649401526",\n'+
            '"input_WS004_Commentaire":"TEST","input_WS004_CodeSysteme":"98","input_TypologieDemande":"a0MG5000000SROoMAO",\n'+
            '"input_TypeDemande":"IND","input_SubjectDemande":"IND - Dépose d\'Index (valide) ",\n'+
            '"input_StatusDemande":"Clôturée Traitée sans contact sortant","input_SousTypeDemande":"Dépose d\'Index (valide)",\n'+
            '"input_PriorityDemande":"Medium","input_NatureDemande":"Demande","input_IdRecordCase":"'+c.Id+'",\n'+
            '"input_AutomationDate_HeureDemande":"2024-07-26T12:39:07.296Z","WS011_Input_type_parcours":"DeposeIndex","input_DescriptionDemande":"david diop"}';
        DonneeParcours__c dp = TestDataFactory.createDonneeParcours(etape,parcours,donneesParcours);
        insert dp;
        
        // parcours depart 
        String parcoursdepart = 'Depart';
        String etapeDepart = 'WS011';
        String donneesParcoursdepart = '{"CodePostalEF":"75000","idCompte":"236598741","Input_idSP1":"2356",\n'+
            '"toto EF":"toto EF","NumVoieEF":"23","PaysEF":"FR",\n'+
            '"VilleEF":"PARIS","Input_MatriculeVoieHexavia":"123234","Input_idDemande":"'+c.Id+'",\n'+
            '"Input_editionFacturePapier":"test facture","Input_demande":"",\n'+
            '"input_Adressecomplement3":"test","callFromBatch":"true",\n'+
            '"WS011_Input_CoherenceIndex":"test","WS011_Input_idDemande":"12345678",\n'+
            '"WS011_Input_Releve_Sp1":"test","Input_origine":"CRM","input_AdresseEfModifie":"Oui",\n'+
            '"WS011_Input_editionFacturePapier":"test","WS011_Input_type_parcours":"DEPART",\n'+
            '"WS011_Input_type_releve_sp1":"test","Input_EF_Id":"'+ef.Id+'","WS011_Input_idSP":"test"}';
        DonneeParcours__c dp1 = TestDataFactory.createDonneeParcours(etapeDepart,parcoursdepart,donneesParcoursdepart);
        insert dp1;

        string donneesParcoursArrivees= '{"input_WS016_Ville":"SOISSONS","input_WS016_TypeResidence":"","input_WS016_TypeReleveSp1":"Relevé client","input_WS016_TypeParcours":"ARRIVEE",\n'+
            '"input_WS016_TitulaireCompte":"ANTOINE-LEO CUVILLIEZ","input_WS016_Titulaire1Nom":"CUVILLIEZ, ANTOINE-LEO","input_WS016_Titulaire1LieuNaissance":"", "input_WS016_Titulaire1DateNaissance":"",\n'+
            '"input_WS016_TelephoneMobile":"+33 (0)6 29 02 80 13",\n'+
            '"input_WS016_SourceReleveSp1":"Agence en ligne","input_WS016_Rue":"32 AVENUE DE COMPIEGNE","input_WS016_ReleveSp1":"1398",\n'+
            '"input_WS016_Prelevement":"N","input_WS016_Periode":"M","input_WS016_ModeContactPrivilegie":"","input_WS016_Mensualisation":"N",\n'+
            '"input_WS016_IdSp1":"6263519270","input_WS016_IdDemande":"00467074","input_WS016_CP":"02200","input_WS016_CoherenceIndex":"OK",\n'+
            '"input_WS016_IdCompte":"7232469248","input_WS016_EditionFacturePapier":"NON","input_WS016_DateArrivee":"23/10/2024 13:32",\n'+
            '"input_WS016_CmpVoie":"","input_WS016_CmpVille":"","input_WS016_CmpNom":"","input_WS016_Civilite":"M","input_WS016_AlerteFuite":"N",\n'+
            '"input_SiteRecordId":"a0A7Q000009F0I6UAK","input_TypeSite":"APPART","input_TypeResidenceSite":"",\n'+
            '"input_PrelevementMensuel":"Prélèvement mensuel","input_PrelevementAEcheance":"Paiement à réception de facture","input_ModeDePaiementChoix":"Paiement à réception de facture",\n'+
            '"input_RecordId":"'+caseArrivee.Id+'","input_TypologieDemande":"'+typeDemandes[1].Id+'","input_TypeDemande":"ARR",\n'+
            '"input_SubjectDemande":"ARR Arrivée Client - Arrivée Client relevé confiance","input_StatusDemande":"Clôturée Traitée sans contact sortant",\n'+
            '"input_SousTypeDemande":"Arrivée client relevé confiance",\n'+
            '"input_DescriptionDemande":"test"}';
        DonneeParcours__c dpArrivee= TestDataFactory.createDonneeParcours('WS016','Arrivee',donneesParcoursArrivees);
        insert dpArrivee;

        string donneesParcoursArriveesWS017= '{"input_WS016_Ville":"SOISSONS","input_WS016_TypeResidence":"","input_WS016_TypeReleveSp1":"Relevé client","input_WS016_TypeParcours":"ARRIVEE",\n'+
            '"input_WS016_TitulaireCompte":"ANTOINE-LEO CUVILLIEZ","input_WS016_Titulaire1Nom":"CUVILLIEZ, ANTOINE-LEO","input_WS016_Titulaire1LieuNaissance":"", "input_WS016_Titulaire1DateNaissance":"",\n'+
            '"input_WS016_TelephoneMobile":"+33 (0)6 29 02 80 13","input_WS017_OdyCompteIdMandat":"356434554",\n'+
            '"input_WS016_SourceReleveSp1":"Agence en ligne","input_WS016_Rue":"32 AVENUE DE COMPIEGNE","input_WS016_ReleveSp1":"1398",\n'+
            '"input_WS016_Prelevement":"N","input_WS016_Periode":"M","input_WS016_ModeContactPrivilegie":"","input_WS016_Mensualisation":"N",\n'+
            '"input_WS016_IdSp1":"6263519270","input_WS016_IdDemande":"00467074","input_WS016_CP":"02200","input_WS016_CoherenceIndex":"OK",\n'+
            '"input_WS016_IdCompte":"7232469248","input_WS016_EditionFacturePapier":"NON","input_WS016_DateArrivee":"23/10/2024 13:32",\n'+
            '"input_WS016_CmpVoie":"","input_WS016_CmpVille":"","input_WS016_CmpNom":"","input_WS016_Civilite":"M","input_WS016_AlerteFuite":"N",\n'+
            '"input_SiteRecordId":"a0A7Q000009F0I6UAK","input_TypeSite":"APPART","input_TypeResidenceSite":"",\n'+
            '"input_PrelevementMensuel":"Prélèvement mensuel","input_PrelevementAEcheance":"Paiement à réception de facture","input_ModeDePaiementChoix":"Paiement à réception de facture",\n'+
            '"input_RecordId":"'+caseArrivee.Id+'","input_TypologieDemande":"'+typeDemandes[1].Id+'","input_TypeDemande":"ARR",\n'+
            '"input_SubjectDemande":"ARR Arrivée Client - Arrivée Client relevé confiance","input_StatusDemande":"Clôturée Traitée sans contact sortant",\n'+
            '"input_SousTypeDemande":"Arrivée client relevé confiance",\n'+
            '"input_DescriptionDemande":"test"}';
        DonneeParcours__c dpArriveeWS017= TestDataFactory.createDonneeParcours('WS017','Arrivee',donneesParcoursArriveesWS017);
        insert dpArriveeWS017;


        system.debug('###Opportunity_TRG_TST:testSetup::nb requetes soql executees: 10 ' + system.Limits.getQueries());
        String dpcDiagAss ='{"InputUtilisateur_WS004":"SF_USER","InputOrigine_WS004":"CRM","InputNiveau2_WS004":"Assainissement","InputNiveau1_WS004":"PRE","InputNature_WS004":"DEMANDE",\n'+
            '"InputApplicationSource_WS007":"Y", "Input_CmpVille_WS007":"","Input_IdSiteOdyConnu":false, "Input_EF_Compte":true,"InputDemande_Id":"'+caseDiagAss.Id+'",\n'+
            '"Input_SiteName":"5 RUE DES PINS 77170 BRIE COMTE ROBERT  ","InputNiveau3_WS004":"Enquête conformité","InputNiveau2_WS004":"Assainissement","InputNiveau1_WS004":"PRE","Input_EFODYCompte":"3784995935","Input_EFODYActeur":"2447358918","Input_EF_Id":"'+ef.Id+'"}';
        DonneeParcours__c dpDiagAss= TestDataFactory.createDonneeParcours('WS004','DiagAss',dpcDiagAss);
        insert dpDiagAss;

         String dpcDiagAssRap ='{"InputUtilisateur_WS004":"SF_USER","InputOrigine_WS004":"CRM","InputNiveau2_WS004":"Assainissement","InputNiveau1_WS004":"PRE","InputNature_WS004":"DEMANDE",\n'+
            '"InputApplicationSource_WS007":"Y","InputNomVille_RAP":"LE GRAU DU ROI", "Input_CmpVille_WS007":"","Input_IdSiteOdyConnu":false, "Input_EF_Compte":true,"InputDemande_Id":"'+caseDiagAssRap.Id+'",\n'+
            '"Input_SiteName":"5 RUE DES PINS 77170 BRIE COMTE ROBERT  ","InputNiveau3_WS004":"Enquête conformité","InputNiveau2_WS004":"Assainissement","InputNiveau1_WS004":"PRE","Input_EFODYCompte":"3784995935","Input_EFODYActeur":"2447358918","Input_EF_Id":"'+ef.Id+'"}';
        DonneeParcours__c dpDiagAssRap= TestDataFactory.createDonneeParcours('RAP','DiagAss',dpcDiagAssRap);
        insert dpDiagAssRap;
         String dpcSiren ='{"Input_codePostalEtablissement":"93380","Input_denominationUniteLegaleInsee":"","input_nomVoie":"","Input_siret":"23555DDDD"}';
        DonneeParcours__c dpSiren= TestDataFactory.createDonneeParcours('WS004','Sirene',dpcSiren);
        dpSiren.RecordId__c=a.Id;
        insert dpSiren;
        String donneesParcoursProspect='{"Origine":"CRM","CreationCompte":"O","CodeSysteme":"98","CallFromApexClass":"False","ApplicationSource":"Y","VilleSite":"NOGENT","VilleEF":"YUTZ","TypeSite":"CHANTIER","TypeResidence":"","Titulaire3Nom":"",\n'+
        '"Titulaire2Nom":"","Titulaire1Nom":"DR DEMANTELEMENT","TelPortable":"0609636046","TelFixe":"","TelBureau":"","StatutOccupant":"Propriétaire","Siret":"83374706600052","PaysSite":"FRANCE","PaysEF":"FRA",\n'+
        '"NumVoieSite":"3","NumVoieEF":"16","NomVoieSite":"RUE DE PROVENCE","NomVoieEF":"ALLEE DES MYOTIS","NomEF":"DR DEMANTELEMENT","NombreOccupants":"","ModeContact":"TEL","MatriculeHexaviaSite":"1035225","MatriculeHexaviaEF":"1035225",\n'+  
        '"MajAdresse":"O","JardinPiscine":"", "InseeSite":"52353","InseeEF":"52353","IdSite":"","IdRapSite":"46329705","IdRapEF":"46329705","Forage":false,"Email":"fictif@suez.com","ContactIdTexte":"003Sm00000HFzELIA1","ComplementVoieSite":"",\n'+
        '"ComplementVoieEF":"","ComplementVilleSite":"","ComplementVilleEF":"","ComplementNomSite":"","ComplementNomEF":"","CodePostalSite":"52800","CodePostalEF":"57970","CodeNaf":"4311Z","ClientGrandCompte":"","ClientEntrepriseNationale":"Non","ClasseClient":"PRO",\n'+
        '"Civilite":"SA","AccountId":"'+a.Id+'","IdCompte":"343546646"}';
        DonneeParcours__c dpProspect= TestDataFactory.createDonneeParcours('WS008','Prospect',donneesParcoursProspect);
        insert dpProspect;
            
            String donneesParcoursProspectKO='{"Origine":"CRM","CreationCompte":"O","CodeSysteme":"98","CallFromApexClass":"False","ApplicationSource":"Y","VilleSite":"NOGENT","VilleEF":"YUTZ","TypeSite":"CHANTIER","TypeResidence":"","Titulaire3Nom":"",\n'+
        '"Titulaire2Nom":"","Titulaire1Nom":"DR DEMANTELEMENT","TelPortable":"0609636046","TelFixe":"","TelBureau":"","StatutOccupant":"Propriétaire","Siret":"83374706600052","PaysSite":"FRANCE","PaysEF":"FRA",\n'+
        '"NumVoieSite":"3","NumVoieEF":"16","NomVoieSite":"RUE DE PROVENCE","NomVoieEF":"ALLEE DES MYOTIS","NomEF":"DR DEMANTELEMENT","NombreOccupants":"","ModeContact":"TEL","MatriculeHexaviaSite":"1035225","MatriculeHexaviaEF":"1035225",\n'+  
        '"MajAdresse":"O","JardinPiscine":"", "InseeSite":"52353","InseeEF":"52353","IdSite":"","IdRapSite":"46329705","IdRapEF":"46329705","Forage":false,"Email":"fictif@suez.com","ContactIdTexte":"003Sm00000HFzELIA1","ComplementVoieSite":"",\n'+
        '"ComplementVoieEF":"","ComplementVilleSite":"","ComplementVilleEF":"","ComplementNomSite":"","ComplementNomEF":"","CodePostalSite":"52800","CodePostalEF":"57970","CodeNaf":"4311Z","ClientGrandCompte":"","ClientEntrepriseNationale":"Non","ClasseClient":"PRO",\n'+
        '"Civilite":"SA","AccountId":"'+a.Id+'","IdCompte":"343546646"}';
        DonneeParcours__c dpProspectKO= TestDataFactory.createDonneeParcours('WS007','Prospect',donneesParcoursProspectKO);
        insert dpProspectKO;

        String donneesParcoursProspectKORap='{"Origine":"CRM","CreationCompte":"O","CodeSysteme":"98","CallFromApexClass":"False","ApplicationSource":"Y","VilleSite":"NOGENT","VilleEF":"YUTZ","TypeSite":"CHANTIER","TypeResidence":"","Titulaire3Nom":"",\n'+
        '"Titulaire2Nom":"","Titulaire1Nom":"DR DEMANTELEMENT","TelPortable":"0609636046","TelFixe":"","TelBureau":"","StatutOccupant":"Propriétaire","Siret":"83374706600052","PaysSite":"FRANCE","PaysEF":"FRA",\n'+
        '"NumVoieSite":"3","NumVoieEF":"16","NomVoieSite":"RUE DE PROVENCE","NomVoieEF":"ALLEE DES MYOTIS","NomEF":"DR DEMANTELEMENT","NombreOccupants":"","ModeContact":"TEL","MatriculeHexaviaSite":"1035225","MatriculeHexaviaEF":"1035225",\n'+  
        '"MajAdresse":"O","JardinPiscine":"", "InseeSite":"52353","InseeEF":"52353","IdSite":"","IdRapSite":"46329705","IdRapEF":"46329705","Forage":false,"Email":"fictif@suez.com","ContactIdTexte":"003Sm00000HFzELIA1","ComplementVoieSite":"",\n'+
        '"ComplementVoieEF":"","ComplementVilleSite":"","ComplementVilleEF":"","ComplementNomSite":"","ComplementNomEF":"","CodePostalSite":"52800","CodePostalEF":"57970","CodeNaf":"4311Z","ClientGrandCompte":"","ClientEntrepriseNationale":"Non","ClasseClient":"PRO",\n'+
        '"Civilite":"SA","AccountId":"'+a.Id+'","IdCompte":"343546646","NewAdresseSite":false,"NewAdresseEF":false, "CallCapAdresseSite":true,"CallCapAdresseEF":true,"CallCapAdresse":true}';
        DonneeParcours__c dpProspectKORap= TestDataFactory.createDonneeParcours('RAP','Prospect',donneesParcoursProspectKORap);
        insert dpProspectKORap;

     }
       
    }
    
    //@isTest
    static void deposeIndexCalloutOk() {
        System.Test.startTest();
        Case caseRecord = [SELECT Id FROM Case LIMIT 1];
        String body = '{"CM-RCLI-CDOS":{"output": { "idDossier": "string","codeRetour": "1","messageRetour": "string"},"input": {"idActeur": "string",'+
            '"idCompte": "string","utilisateur": "string",\n'+
            '"idActeuraContacter": "string","idSite": "string","typeDossier": "string","origine": "string","codeSysteme": "string","etat": "string",\n'+
            '"methodeContact": "string","commentaire": "string","caracteristique": [{"valeurCaracteristique": "string","typeCaracteristique": "string"}]}}}';
        String responseBody = '{"CodeRetour":"1","idDossier":"03771782","responseCode":"200"}';
        SendAckMock mck = new SendAckMock(200, 'OK', responseBody);
        System.Test.setMock(HttpCalloutMock.class, mck);
        BAT_RattrapageWS247 bRat = new BAT_RattrapageWS247('DeposeIndex');
        database.executebatch(bRat);
        System.Test.stopTest();
    }
    @isTest
    static void testDeposeIndexCalloutKO(){
         User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
         SYNC_MDT001_ParametrageSynchro__mdt param=[SELECT 	Valeur__c FROM SYNC_MDT001_ParametrageSynchro__mdt WHERE DeveloperName='Bouchon_WS004_creation_dossie'];
         param.Valeur__c='0';
         System.runAs(userTest){
            Test.startTest();
                String responseBody = '{"CodeRetour":"1","idDossier":"03771782","responseCode":"200"}';
                SendAckMock mck = new SendAckMock(200, 'OK', responseBody);
                Test.setMock(HttpCalloutMock.class, mck);
                BAT_RattrapageWS247 bRat = new BAT_RattrapageWS247('DeposeIndex');
                database.executebatch(bRat);
              Test.stopTest();
            DonneeParcours__c[] dps=[SELECT Id FROM DonneeParcours__c WHERE Parcours__c='DeposeIndex' AND Statut__c='KO'];
         }
    }
    
    @isTest
    static void testParcourArriveeCallout(){
         User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];
         System.runAs(userTest){
           Test.startTest();
               String responseBody = '{"CodeRetour":"1","id_demande":"03771782","responseCode":"200"}';
                SendAckMock mck = new SendAckMock(200, 'OK', responseBody);
                Test.setMock(HttpCalloutMock.class, mck);
                BAT_RattrapageWS247 bRat = new BAT_RattrapageWS247('Arrivee');
                database.executebatch(bRat);
           Test.stopTest();
         }
        
    }
     @isTest
    static void testParcourArriveeCalloutMensuel(){
         User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];
         System.runAs(userTest){
            DonneeParcours__c parcour=[SELECT Id,DonneesParcours__c FROM DonneeParcours__c WHERE Parcours__c='Arrivee' and Etape__c ='WS016'];
            Map<String, Object> dpMap = (Map<String, Object>)JSON.deserializeUntyped(parcour.DonneesParcours__c);
            dpMap.put('input_ModeDePaiementChoix', 'Prélèvement mensuel');
            parcour.DonneesParcours__c = JSON.serialize(dpMap);
            update parcour;
           Test.startTest();
               String responseBody = '{"CodeRetour":"1","id_demande":"03771782","responseCode":"200"}';
                SendAckMock mck = new SendAckMock(200, 'OK', responseBody);
                Test.setMock(HttpCalloutMock.class, mck);
                BAT_RattrapageWS247 bRat = new BAT_RattrapageWS247('Arrivee');
                database.executebatch(bRat);
           Test.stopTest();
         }
        
    }

      @isTest
    static void testParcourArriveeCalloutWS017(){
         User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];
         System.runAs(userTest){
            DonneeParcours__c parcour=[SELECT Id,DonneesParcours__c FROM DonneeParcours__c WHERE Parcours__c='Arrivee' and Etape__c ='WS016'];
            delete parcour;
           Test.startTest();
               String responseBody = '{"cmRcliMandat": {"input": {"codeApplicationExterne": "string","modeAppel": "string","idCompte": "string"},\n'+
                    ' "output": {"origineMandat": "string","numVoie": "string","motifRevocationMandat": "string","typePaiement": "string",\n'+
                        '"codeRetour": "1","rsCreancier": "string","rum": "string","dateMajIBAN": "string","cpltVoie": "string",\n'+
                        '"idCompte": "string","lieuSignature": "string","telMob": "string","ics": "string","adresseCreancier": "string","statutMandat": "string",\n'+
                        '"voie": "string","ville": "string","dateSignature": "string","dateRevocationMandat": "string","titulaire": "string","ancienIban": "string",\n'+
                        '"dateAncienIban": "string","cp": "string","Mail": "string","msgRetour": "string","iban": "string","pays": "string"}},"responseCode":"200"}';
               String responseBody2 = '{"cmRcliMandat": {"input": {"origineMandat": "string","idCompte": "string","codeApplicationExterne": "string"},"output": {"statutMandat": "string","origineMandat": "string","msgRetour": "string","idCompte": "string","ics": "string","codeRetour": "string","rsCreancier": "string","rum": "string","adresseCreancier": "string"}  },"responseCode":"500"}';

               
                  List<String> bodies = new list<String> {responseBody,responseBody2};
                SendAckMockTST mck = new SendAckMockTST(200,500, '0K','KO', bodies);
                Test.setMock(HttpCalloutMock.class, mck);
                BAT_RattrapageWS247 bRat = new BAT_RattrapageWS247('Arrivee');
                database.executebatch(bRat);
           Test.stopTest();
         }
    }

    
      @isTest
    static void testParcourArriveeCalloutWS018(){
         User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];
         System.runAs(userTest){
            DonneeParcours__c parcour=[SELECT Id,DonneesParcours__c FROM DonneeParcours__c WHERE Parcours__c='Arrivee' and Etape__c ='WS016'];
            delete parcour;
            DonneeParcours__c parcourr=[SELECT Id,DonneesParcours__c FROM DonneeParcours__c WHERE Parcours__c='Arrivee' and Etape__c ='WS017'];
            parcourr.Etape__c = 'WS018';
            update parcourr;
           Test.startTest();
               String responseBody2 = '{"cmRcliMandat": {"output": {"statutMandat": "string","msgRetour": "string","idCompte": "string","codeRetour": "1","rum": "string"}},"responseCode":"500"}';
               String responseBody = '{"cmRcliMandat": {"input": {"origineMandat": "string","idCompte": "string","codeApplicationExterne": "string"},"output": {"statutMandat": "string","origineMandat": "string","msgRetour": "string","idCompte": "string","ics": "string","codeRetour": "1","rsCreancier": "string","rum": "string","adresseCreancier": "string"}  },"responseCode":"200"}';
                List<String> bodies = new list<String> {responseBody,responseBody2};
                SendAckMockTST mck = new SendAckMockTST(200,500, '0K','KO', bodies);
                Test.setMock(HttpCalloutMock.class, mck);
                BAT_RattrapageWS247 bRat = new BAT_RattrapageWS247('Arrivee');
                database.executebatch(bRat);
           Test.stopTest();
         }
        
    }
    /**
     * @author Madicke Madicke
     * @description methode pour tester le parcours de départ
     */
    @isTest
    static void parcoursDepartCalloutOk() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];
        System.runAs(userTest){
            Test.startTest();
            String responseBody = '{"CodeRetour":"02","id_demande":"03771782","responseCode":"200"}';
            SendAckMock mck = new SendAckMock(200, 'OK', responseBody);
            Test.setMock(HttpCalloutMock.class, mck);
            BAT_RattrapageWS247 bRat = new BAT_RattrapageWS247('Depart');
            database.executebatch(bRat);
            Test.stopTest();
        }
        String query ='SELECT COUNT() FROM DonneeParcours__c WHERE Statut__c=\'KO\' AND Parcours__c=\'Depart\'';
        Assert.areEqual(0, Database.countQuery(query), 'test ok');
    }

    @IsTest
    static void testParcoursDiagAssCalloutOK(){
         User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];
     
         System.runAs(userTest){
            Test.startTest();
            String responseBody='{"CM-RCLI-CDOS":{"output":{"idDossier":"string","codeRetour":"1","messageRetour":"string"}},"responseCode":"200"}';
              SendAckMock mck = new SendAckMock(200, 'OK', responseBody);
            Test.setMock(HttpCalloutMock.class, mck);
            BAT_RattrapageWS247 bRat = new BAT_RattrapageWS247('DiagAss');
            database.executebatch(bRat);
            Test.stopTest();
         }
       String query ='SELECT COUNT() FROM DonneeParcours__c WHERE Statut__c=\'KO\' AND Parcours__c=\'DiagAss\' AND Etape__c=\'WS004\'';
       Assert.areEqual(0, Database.countQuery(query), 'Mise à jour des donnéesn parcours à OK');
   }

   @IsTest
    static void testParcoursDiagAssCalloutKO(){
         User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];
     
         System.runAs(userTest){
            Test.startTest();
            String responseBody='{"CM-RCLI-CDOS":{"output":{"idDossier":"string","codeRetour":"0","messageRetour":"string"}},"responseCode":"500"}';
              SendAckMock mck = new SendAckMock(500, 'K0', responseBody);
            Test.setMock(HttpCalloutMock.class, mck);
            BAT_RattrapageWS247 bRat = new BAT_RattrapageWS247('DiagAss');
            database.executebatch(bRat);
            Test.stopTest();
         }
        String query ='SELECT COUNT() FROM DonneeParcours__c WHERE Statut__c=\'KO\' AND Parcours__c=\'DiagAss\'';
        //Assert.areEqual(1, Database.countQuery(query), 'Mise à jour des donnéesn parcours à OK');
   }
   @IsTest
    static void testParcoursDiagAssHorsWS004(){
         User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];
     
         System.runAs(userTest){
            Test.startTest();
           String responseBody='{"CM-RCLI-CDOS":{"output":{"idDossier":"string","codeRetour":"0","messageRetour":"string"}},"responseCode":"500"}';
              SendAckMock mck = new SendAckMock(500, 'K0', responseBody);
            Test.setMock(HttpCalloutMock.class, mck);
            BAT_RattrapageWS247 bRat = new BAT_RattrapageWS247('DiagAss');
            database.executebatch(bRat);
            Test.stopTest();
         }
        //String query ='SELECT COUNT() FROM DonneeParcours__c WHERE Statut__c=\'KO\' AND Parcours__c=\'DiagAss\'';
        //Assert.areEqual(1, Database.countQuery(query), 'Mise à jour des donnéesn parcours à OK');
   }
   
   @isTest
   static void testParcoursSirenOK(){
         User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];
         EtatWebService__c etatWS = new EtatWebService__c(Name='ESW 22/07/2025', Sirene__c=true);
         insert etatWS;
         System.runAs(userTest){
            DonneeParcours__c parcours=[SELECT Id FROM DonneeParcours__c WHERE Parcours__c='Sirene'];
          
            String  dateDebut= Datetime.newInstance(2008, 12, 1).format('yyyy-MM-dd');
            String dateFin = Datetime.now().addYears(1).format('yyyy-MM-dd');
          
            Test.startTest();
            String responseBody='{"header":{},"etablissements":[{"score":0,"siren":"string","nic":"string","siret":"string","statutDiffusionEtablissement":"string","dateCreationEtablissement":"2022-10-03",\n'+
            '"trancheEffectifsEtablissement":"string","anneeEffectifsEtablissement":"string","activitePrincipaleRegistreMetiersEtablissement":"string", "dateDernierTraitementEtablissement":"string", "etablissementSiege":true, "nombrePeriodesEtablissement":0,\n'+
                '"uniteLegale":{"statutDiffusionUniteLegale":"string","unitePurgeeUniteLegale":true,"dateCreationUniteLegale":"string","sigleUniteLegale":"string","sexeUniteLegale":"M","prenom1UniteLegale":"string", "prenom2UniteLegale":"string",\n'+
                '"prenom3UniteLegale":"string", "prenom4UniteLegale":"string","prenomUsuelUniteLegale":"string","pseudonymeUniteLegale":"string","identifiantAssociationUniteLegale":"string", "trancheEffectifsUniteLegale":"string","anneeEffectifsUniteLegale":"string",\n'+
                '"dateDernierTraitementUniteLegale":"string", "nombrePeriodesUniteLegale":0, "categorieEntreprise":"PME", "anneeCategorieEntreprise":"string", "etatAdministratifUniteLegale":"A", "nomUniteLegale":"string","denominationUniteLegale":"string",\n'+
                '"denominationUsuelle1UniteLegale":"string","denominationUsuelle2UniteLegale":"string","denominationUsuelle3UniteLegale":"string","activitePrincipaleUniteLegale":"string","categorieJuridiqueUniteLegale":"7365","nicSiegeUniteLegale":"string",  "nomenclatureActivitePrincipaleUniteLegale":"NAP",\n'+
                '"nomUsageUniteLegale":"string","economieSocialeSolidaireUniteLegale":"string","caractereEmployeurUniteLegale":"O"}, "adresseEtablissement":{"complementAdresseEtablissement":"string","numeroVoieEtablissement":"string", "indiceRepetitionEtablissement":"string","typeVoieEtablissement":"string","libelleVoieEtablissement":"string",\n'+
                ' "codePostalEtablissement":"string", "libelleCommuneEtablissement":"string", "libelleCommuneEtrangerEtablissement":"string","distributionSpecialeEtablissement":"string","codeCommuneEtablissement":"string","codeCedexEtablissement":"string",\n'+
                '"libelleCedexEtablissement":"string","codePaysEtrangerEtablissement":"string","libellePaysEtrangerEtablissement":"string"},"periodesEtablissement":[{"dateFin":"'+dateFin+'","dateDebut":"'+dateDebut+'","etatAdministratifEtablissement":"string","changementEtatAdministratifEtablissement":true,"enseigne1Etablissement":"string",\n'+
                '"enseigne2Etablissement":"string","enseigne3Etablissement":"string","changementEnseigneEtablissement":true,"denominationUsuelleEtablissement":"string","changementDenominationUsuelleEtablissement":true,"activitePrincipaleEtablissement":"202.50","nomenclatureActivitePrincipaleEtablissement":"NAP","changementActivitePrincipaleEtablissement":true,\n'+
                '"caractereEmployeurEtablissement":"string","changementCaractereEmployeurEtablissement":true }]}],"facettes":[]}';
                SendAckMock mck = new SendAckMock(200, '0K', responseBody);
                Test.setMock(HttpCalloutMock.class, mck);
                BAT_RattrapageWS247 bRat = new BAT_RattrapageWS247('Sirene');
                database.executebatch(bRat);
            Test.stopTest();
         }
   }
   /**
     * @author David diop
     * @description methode pour tester le parcours de prospect
     */
   @isTest
   static void testParcoursProspectOK(){
      User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];
       EtatWebService__c etatWS = new EtatWebService__c(Name='ESW 23/07/2025', CreationProspect__c=true,MajClientModPerso2__c=true);
       insert etatWS;
       System.runAs(userTest){
         List<DonneeParcours__c> parcours=[SELECT Id FROM DonneeParcours__c WHERE Parcours__c='Prospect' and (Etape__c ='RAP' OR  Etape__c ='WS007')];
        delete parcours;
       String responseBody = '{"CM-RCLI-PER": {"output": {"idActeur":"38385474","idCompte":"83646363","idSite":"274746363","codeRetour":"1"}},"responseCode":"200"}';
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
       
        Test.startTest();
        SendAckMock mck = new SendAckMock(200, '0K', body);
        Test.setMock(HttpCalloutMock.class, mck);
        BAT_RattrapageWS247 bRat = new BAT_RattrapageWS247('Prospect');
        database.executebatch(bRat);
        Test.stopTest();
       }
   }
    
    @isTest
   static void testParcoursProspectKO(){
      User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];
       EtatWebService__c etatWS = new EtatWebService__c(Name='ESW 23/07/2025', CreationProspect__c=true,MajClientModPerso2__c=true);
       insert etatWS;
       System.runAs(userTest){
        DonneeParcours__c parcours=[SELECT Id FROM DonneeParcours__c WHERE Parcours__c='Prospect' and Etape__c ='WS008' ];
        delete parcours;
       String responseBody = '{"CM-RCLI-PER": {"output": {"idActeur":"38385474","idCompte":"83646363","idSite":"274746363","codeRetour":"1"}},"responseCode":"200"}';
           String body2 =  '{"problemDetailDocument": {"httpStatus": 0,"problemInstance": "string","serverMessage": {"longDescription": "string",' + 
                            '"messageText": "string","messageCategory": 0,\n'+
                            '"programName": "string","messageNbr": 0,"callSequence": "string"},\n'+
                            '"detail": "string","stackTrace": "string","title": "string","problemType": "string"}}';
           List<String> bodies = new list<String> {responseBody,body2};
        Test.startTest();
        SendAckMockTST mck = new SendAckMockTST(200,500, '0K','KO', bodies);
        System.debug('SendAckMockTST'+mck);
        Test.setMock(HttpCalloutMock.class, mck);
        BAT_RattrapageWS247 bRat = new BAT_RattrapageWS247('Prospect');
        database.executebatch(bRat);
        Test.stopTest();
       }
   }
       @isTest
   static void testParcoursProspectKORap(){
      User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];
       EtatWebService__c etatWS = new EtatWebService__c(Name='ESW 23/07/2025', CreationProspect__c=true,MajClientModPerso2__c=true);
       insert etatWS;
       System.runAs(userTest){
       List<DonneeParcours__c> parcours=[SELECT Id FROM DonneeParcours__c WHERE Parcours__c='Prospect' and (Etape__c ='WS008' OR  Etape__c ='WS007')];
        delete parcours;
        RapWrappers.AdressWrapper address = new RapWrappers.AdressWrapper().parse(TestDataFactory.getAddVerifyJson());

       String responseBody = '{"responseCode":"200","addaddressResponse":{"returnCode": "00201","returnMessage": "Adresse crÃ©Ã©e avec succÃ¨s",'+
       '        "address": ['+
            '            {'+
            '                "name": {'+
            '                    "nameComplement": null'+
            '                },'+
            '                "street": {'+
            '                    "hexaviaCode": 1751453,'+
            '                    "streetName": null,'+
            '                    "streetNumber": null,'+
            '                    "streetExt": null,'+
            '                    "streetComplement": null'+
            '                },'+
            '                "city": {'+
            '                    "zipCode": 92800,'+
            '                    "inseeCode": null,'+
            '                    "cityName": "PUTEAUX",'+
            '                    "cityComplement": null'+
            '                },'+
            '                "country": "FRANCE",'+
            '                "language": "FRA",'+
            '                "IdRAP": "43233274",'+
            '                "isDirectSave": true'+
            '            }'+
            '        ]'+
            '    }'+
            '    }}';
           String body2 =  '"responseCode":"500"';
           List<String> bodies = new list<String> {responseBody,body2};
        Test.startTest();
        SendAckMockTST mck = new SendAckMockTST(200,500, '0K','KO', bodies);
        System.debug('SendAckMockTST'+mck);
        Test.setMock(HttpCalloutMock.class, mck);
        BAT_RattrapageWS247 bRat = new BAT_RattrapageWS247('Prospect');
        database.executebatch(bRat);
        Test.stopTest();
       }
   }

     @isTest
   static void testParcoursProspectKORapToWs007(){
      User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];
       EtatWebService__c etatWS = new EtatWebService__c(Name='ESW 23/07/2025', CreationProspect__c=true,MajClientModPerso2__c=true);
       insert etatWS;
       System.runAs(userTest){
       List<DonneeParcours__c> parcours=[SELECT Id FROM DonneeParcours__c WHERE Parcours__c='Prospect' and (Etape__c ='WS008' OR  Etape__c ='WS007')];
        delete parcours;
        DonneeParcours__c parcour=[SELECT Id,DonneesParcours__c FROM DonneeParcours__c WHERE Parcours__c='Prospect' and Etape__c ='RAP'];
        Map<String, Object> dpMap = (Map<String, Object>)JSON.deserializeUntyped(parcour.DonneesParcours__c);
            dpMap.put('NewAdresseEF', true);
            parcour.DonneesParcours__c = JSON.serialize(dpMap);
            update parcour;
        RapWrappers.AdressWrapper address = new RapWrappers.AdressWrapper().parse(TestDataFactory.getAddVerifyJson());

       String responseBody = '{"responseCode":"200","addaddressResponse":{"returnCode": "00201","returnMessage": "Adresse crÃ©Ã©e avec succÃ¨s",'+
       '        "address": ['+
            '            {'+
            '                "name": {'+
            '                    "nameComplement": null'+
            '                },'+
            '                "street": {'+
            '                    "hexaviaCode": 1751453,'+
            '                    "streetName": null,'+
            '                    "streetNumber": null,'+
            '                    "streetExt": null,'+
            '                    "streetComplement": null'+
            '                },'+
            '                "city": {'+
            '                    "zipCode": 92800,'+
            '                    "inseeCode": null,'+
            '                    "cityName": "PUTEAUX",'+
            '                    "cityComplement": null'+
            '                },'+
            '                "country": "FRANCE",'+
            '                "language": "FRA",'+
            '                "IdRAP": "43233274",'+
            '                "isDirectSave": true'+
            '            }'+
            '        ]'+
            '    }'+
            '    }}';

       
           String body2 =  '"responseCode":"500"';
           List<String> bodies = new list<String> {responseBody,body2};
        Test.startTest();
        SendAckMockTST mck = new SendAckMockTST(200,500, '0K','KO', bodies);
        System.debug('SendAckMockTST'+mck);
        Test.setMock(HttpCalloutMock.class, mck);
        BAT_RattrapageWS247 bRat = new BAT_RattrapageWS247('Prospect');
        database.executebatch(bRat);
        Test.stopTest();
       }
   }

       @isTest
   static void testParcoursProspectKORapEFToWs007(){
      User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];
       EtatWebService__c etatWS = new EtatWebService__c(Name='ESW 23/07/2025', CreationProspect__c=true,MajClientModPerso2__c=true);
       insert etatWS;
       System.runAs(userTest){
       List<DonneeParcours__c> parcours=[SELECT Id FROM DonneeParcours__c WHERE Parcours__c='Prospect' and (Etape__c ='WS008' OR  Etape__c ='WS007')];
        delete parcours;
        DonneeParcours__c parcour=[SELECT Id,DonneesParcours__c FROM DonneeParcours__c WHERE Parcours__c='Prospect' and Etape__c ='RAP'];
        Map<String, Object> dpMap = (Map<String, Object>)JSON.deserializeUntyped(parcour.DonneesParcours__c);
            dpMap.put('NewAdresseSite', true);
            parcour.DonneesParcours__c = JSON.serialize(dpMap);
            update parcour;
        RapWrappers.AdressWrapper address = new RapWrappers.AdressWrapper().parse(TestDataFactory.getAddVerifyJson());

       String responseBody = '{"responseCode":"200","addaddressResponse":{"returnCode": "00201","returnMessage": "Adresse crÃ©Ã©e avec succÃ¨s",'+
       '        "address": ['+
            '            {'+
            '                "name": {'+
            '                    "nameComplement": null'+
            '                },'+
            '                "street": {'+
            '                    "hexaviaCode": 1751453,'+
            '                    "streetName": null,'+
            '                    "streetNumber": null,'+
            '                    "streetExt": null,'+
            '                    "streetComplement": null'+
            '                },'+
            '                "city": {'+
            '                    "zipCode": 92800,'+
            '                    "inseeCode": null,'+
            '                    "cityName": "PUTEAUX",'+
            '                    "cityComplement": null'+
            '                },'+
            '                "country": "FRANCE",'+
            '                "language": "FRA",'+
            '                "IdRAP": "43233274",'+
            '                "isDirectSave": true'+
            '            }'+
            '        ]'+
            '    }'+
            '    }}';

       
           String body2 =  '"responseCode":"500"';
           List<String> bodies = new list<String> {responseBody,body2};
        Test.startTest();
        SendAckMockTST mck = new SendAckMockTST(200,500, '0K','KO', bodies);
        Test.setMock(HttpCalloutMock.class, mck);
        BAT_RattrapageWS247 bRat = new BAT_RattrapageWS247('Prospect');
        database.executebatch(bRat);
        Test.stopTest();
       }
   }
            
}