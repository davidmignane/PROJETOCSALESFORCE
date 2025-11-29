/**
 * @description       :
 * @author            : Ariane TANGUY
 * @group             :
 * @last modified on  : 03-07-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 **/
@isTest
public with sharing class CreationProspect247Test {
    
    @testSetup static void setup(){
        
        // Create an account
        Account a = TestDataFactory.createAccount();
        insert a;
        
        // Create a contact
        Contact c = TestDataFactory.createContact(a);
        insert c;
        
        // Create a DP
        String parcours = 'Prospect';
        String etape = 'WS007';
        String donneesParcours = '{"AccountId":"'+a.Id+'","Civilite":"M","ClasseClient":"PART"}';
        DonneeParcours__c dp = TestDataFactory.createDonneeParcours(etape, parcours, donneesParcours);
        insert dp;
    }
    
    @isTest
    static void CreationProspect247Get() {
        
        DonneeParcours__c dp = [SELECT Id FROM DonneeParcours__c limit 1];
        CreationProspect247.FlowVariables f  = new CreationProspect247.FlowVariables();
        f.isGet = TRUE;
        f.donneesParcoursId = dp.Id;
        
        List<CreationProspect247.FlowVariables> inputList = new List<CreationProspect247.FlowVariables>();
        inputList.add(f);
        List<CreationProspect247.FlowVariables> outputList = CreationProspect247.CreationProspect247(inputList);
        
        system.assertEquals('WS007', outputList[0].etape);
    }
    
    @isTest static void CreationProspect247Set() {
        
        CreationProspect247.FlowVariables f  = new CreationProspect247.FlowVariables();
        f.isGet = FALSE;
        f.etape = 'WS008';
        f.statut = 'KO';
        f.parcours = 'Prospect';
        f.AccountId = [SELECT id FROM Account LIMIT 1].id;
        f.Civilite = 'M';
        f.ClasseClient = 'PART';
        f.CodePostalEF = '75085';
        f.CodePostalSite = '75845';
        f.ComplementNomEF = 'ComplementNomEF';
        f.ComplementNomSite = 'ComplementNomSite';
        f.Email = 'felix.lebrun@yopmail.com';
        f.MajAdresse = 'O';
        f.ModeContact = 'COUR';
        f.NomEF = 'Ma jolie EF';
        f.NomVoieSite = 'RUE MARTIN';
        f.NumVoieSite = 'RUE MARTIN';
        f.PaysEF = 'FRANCE';
        f.PaysSite = 'FRANCE';
        f.TelBureau = '0452145751';
        f.TelFixe = '0452145751';
        f.TelPortable = '0652145751';
        f.VilleEF = 'VilleEF';
        f.VilleSite = 'VilleSite';
        f.numeroTvaIntracommunautaire = '';
        f.idFiscal ='';
        f.segmentClient = '';
        f.clientEnCoursImmatriculation ='';
        f.paysActeur = 'FR';
        f.adresseMailCommFacture ='';
        f.entrepriseSansSiret = 'O';
        f.acteurSansSite ='O';
        f.IdActeur_WS008 = '';
        f.TypeRelation_WS008 = '';
        f.NumeroTvaIntracommunautaire_WS008 = '';
        f.IdFiscal_WS008 = '';
        f.AdresseMailCommFacture_WS008 = '';
        f.BlocagePdp_WS008 = '';
        f.ClientEnCoursImmatriculation_WS008 = '';
        f.CodeRoutageAcheteur_WS008 = '';
        f.CommentaireBlocagePdp_WS008 = '';
        f.EntrepriseSansSiret_WS008 = '';
        f.ExcluLoi_WS008 = '';
        f.IdentifiantAdressage_WS008 = '';
        f.IdentifiantObjetFacture_WS008 = '';
        f.MailingEinvoicing_WS008 = '';
        f.MotifExonerationTva_WS008 = '';
        f.NumeroOrdreVente_WS008 = '';
        f.PaysActeur_WS008 = '';
        f.PresenceAnnuairePpf_WS008 = '';
        f.ReferenceAcheteur_WS008 = '';
        f.ReferenceAppelOffresLot_WS008 = '';
        f.ReferenceBonCommande_WS008 = '';
        f.ReferenceComptableAcheteur_WS008 = '';
        f.ReferenceContrat_WS008 = '';
        f.ReferenceProjet_WS008 = '';
        f.SegmentClient_WS008 = '';
        f.TypeContrat_WS008 ='';
        f.TypeEnvoiDff_WS008 = '';
        List<CreationProspect247.FlowVariables> inputList = new List<CreationProspect247.FlowVariables>();
        inputList.add(f);
        List<CreationProspect247.FlowVariables> outputList = CreationProspect247.CreationProspect247(inputList);
        
        // Get the related DP
        List<DonneeParcours__c> dpList = [SELECT id, etape__c FROM DonneeParcours__c WHERE Etape__c = 'WS008' LIMIT 1];
        system.assertEquals(1, dpList.size());
    }
}