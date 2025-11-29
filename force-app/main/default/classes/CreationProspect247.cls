/**
 * @description       : Parcours client - lecture / ecriture des données WS
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 05-06-2025
 * @last modified by  : Ariane TANGUY
 * DD - 17/04/2025 - 380361  - Fiabilisation 24/7 Parcours Prospect 
 * 30/04/2025 - DD - 374898 - Contourner le RAP lorsque indisponible
 **/

public class CreationProspect247 {
    
    @InvocableMethod()
    public static List<FlowVariables> CreationProspect247 (List<FlowVariables> inputList){
        
        Set<id> donneesParcoursIdSet = new Set<id>();
        for(FlowVariables i : inputList){
            donneesParcoursIdSet.add(i.donneesParcoursId);
        }
        
        List<DonneeParcours__c> dpToUpsert = new List<DonneeParcours__c>();
        List<FlowVariables> outputList = new List<FlowVariables>();
        
        Map<id, DonneeParcours__c> donneesParcoursMap = new Map<id, DonneeParcours__c>([SELECT id, DonneesParcours__c, Etape__c, Statut__c, RecordId__c
                                                                                        FROM DonneeParcours__c 
                                                                                        WHERE id IN: donneesParcoursIdSet]);
        
        for(FlowVariables i : inputList){
            
            system.debug('-- i ' + i);
            
            FlowVariables f = new FlowVariables();
            
            // GET
            if(i.isGet && i.donneesParcoursId != NULL){
                
                system.debug('-- ' + donneesParcoursMap.get(i.donneesParcoursId).DonneesParcours__c);
                
                Map<String, Object> dpMap = (Map<String, Object>)JSON.deserializeUntyped(donneesParcoursMap.get(i.donneesParcoursId).DonneesParcours__c);
                system.debug('-- ' + dpMap);
                
                f.etape = donneesParcoursMap.get(i.donneesParcoursId).Etape__c;
                
                // Données communes
                f.AccountId = (String)dpMap.get('AccountId');
                f.Civilite = (String)dpMap.get('Civilite');
                f.ClasseClient = (String)dpMap.get('ClasseClient');
                f.ClientEntrepriseNationale = (String)dpMap.get('ClientEntrepriseNationale');
                f.ClientGrandCompte = (String)dpMap.get('ClientGrandCompte');
                f.CMU = (String)dpMap.get('CMU');
                f.CodeAPE = (String)dpMap.get('CodeAPE');
                f.CodeInterne1 = (String)dpMap.get('CodeInterne1');
                f.CodeInterne2 = (String)dpMap.get('CodeInterne2');
                f.CodeNaf = (String)dpMap.get('CodeNaf');
                f.CodePostalEF = (String)dpMap.get('CodePostalEF');
                f.CodePostalSite = (String)dpMap.get('CodePostalSite');
                f.ComplementNomEF = (String)dpMap.get('ComplementNomEF');
                f.ComplementNomSite = (String)dpMap.get('ComplementNomSite');
                f.ComplementVilleEF = (String)dpMap.get('ComplementVilleEF');
                f.ComplementVilleSite = (String)dpMap.get('ComplementVilleSite');
                f.ComplementVoieEF = (String)dpMap.get('ComplementVoieEF');
                f.ComplementVoieSite = (String)dpMap.get('ComplementVoieSite');
                f.CritereEnvoiCompte = (String)dpMap.get('CritereEnvoiCompte');
                f.Email = (String)dpMap.get('Email');
                f.EmailDupli1 = (String)dpMap.get('EmailDupli1');
                f.EmailDupli2 = (String)dpMap.get('EmailDupli2');
                f.EmailDupli3 = (String)dpMap.get('EmailDupli3');
                f.EmailDupliO = (String)dpMap.get('EmailDupliO');
                f.DescrNec = (String)dpMap.get('DescrNec');
                f.IdActeur = (String)dpMap.get('IdActeur');
                f.IdCompte = (String)dpMap.get('IdCompte');
                f.IdRapEF = (String)dpMap.get('IdRapEF');
                f.IdRapSite = (String)dpMap.get('IdRapSite');
                f.IdSite = (String)dpMap.get('IdSite');
                f.InscritEnLigne = (String)dpMap.get('InscritEnLigne');
                f.InseeEF = (String)dpMap.get('InseeEF');
                f.InseeSite = (String)dpMap.get('InseeSite');
                f.MajAdresse = (String)dpMap.get('MajAdresse');
                f.MatriculeHexaviaEF = (String)dpMap.get('MatriculeHexaviaEF');
                f.MatriculeHexaviaSite = (String)dpMap.get('MatriculeHexaviaSite');
                f.ModeContact = (String)dpMap.get('ModeContact');
                f.NomEF = (String)dpMap.get('NomEF');
                f.NomService = (String)dpMap.get('NomService');
                f.NomVoieSite = (String)dpMap.get('NomVoieSite');
                f.NonEligibleCoupure = (String)dpMap.get('NonEligibleCoupure');
                f.NumeroEngagement = (String)dpMap.get('NumeroEngagement');
                f.NumVoieEF = (String)dpMap.get('NumVoieEF');
                f.NumVoieSite = (String)dpMap.get('NumVoieSite');
                f.PaysEF = (String)dpMap.get('PaysEF');
                f.PaysSite = (String)dpMap.get('PaysSite');
                f.Siret = (String)dpMap.get('Siret');
                f.SiretPaiementCP = (String)dpMap.get('SiretPaiementCP');
                f.StatutOccupant = (String)dpMap.get('StatutOccupant');
                f.SupTel1 = (String)dpMap.get('SupTel1');
                f.SupTel2 = (String)dpMap.get('SupTel2');
                f.SupTel3 = (String)dpMap.get('SupTel3');
                f.TelBureau = (String)dpMap.get('TelBureau');
                f.TelFixe = (String)dpMap.get('TelFixe');
                f.TelPortable = (String)dpMap.get('TelPortable');
                f.Titulaire1Nom = (String)dpMap.get('Titulaire1Nom');
                f.Titulaire2Nom = (String)dpMap.get('Titulaire2Nom');
                f.Titulaire3Nom = (String)dpMap.get('Titulaire3Nom');
                f.TypePortail = (String)dpMap.get('TypePortail');
                f.TypeResidence = (String)dpMap.get('TypeResidence');
                f.TypeSite = (String)dpMap.get('TypeSite');
                f.VilleEF = (String)dpMap.get('VilleEF');
                f.VilleSite = (String)dpMap.get('VilleSite');
                f.TypeSite = (String)dpMap.get('TypeSite');
                f.numeroTvaIntracommunautaire = (String)dpMap.get('numeroTvaIntracommunautaire');
                f.idFiscal =(String)dpMap.get('idFiscal');
                f.segmentClient = (String)dpMap.get('segmentClient');
                f.clientEnCoursImmatriculation =(String)dpMap.get('clientEnCoursImmatriculation');
                f.paysActeur = (String)dpMap.get('paysActeur');
                f.adresseMailCommFacture =(String)dpMap.get('adresseMailCommFacture');
                f.entrepriseSansSiret = (String)dpMap.get('entrepriseSansSiret');
                f.acteurSansSite =(String)dpMap.get('acteurSansSite');
                // WS007 + WS008
                f.ApplicationSource = (String)dpMap.get('ApplicationSource');
                f.CallFromApexClass = (String)dpMap.get('CallFromApexClass');
                f.CodeSysteme = (String)dpMap.get('CodeSysteme');
                f.CreationCompte = (String)dpMap.get('CreationCompte');
                f.Origine = (String)dpMap.get('Origine');
                f.TypeInscription = (String)dpMap.get('TypeInscription');

                //WS008 DFF
                f.IdActeur_WS008 = (String)dpMap.get('IdActeur_WS008');
                f.TypeRelation_WS008 = (String)dpMap.get('TypeRelation_WS008');
                f.NumeroTvaIntracommunautaire_WS008 = (String)dpMap.get('NumeroTvaIntracommunautaire_WS008');
                f.IdFiscal_WS008 = (String)dpMap.get('IdFiscal_WS008');
                f.AdresseMailCommFacture_WS008 = (String)dpMap.get('AdresseMailCommFacture_WS008');
                f.BlocagePdp_WS008 = (String)dpMap.get('BlocagePdp_WS008');
                f.ClientEnCoursImmatriculation_WS008 = (String)dpMap.get('ClientEnCoursImmatriculation_WS008');
                f.CodeRoutageAcheteur_WS008 = (String)dpMap.get('CodeRoutageAcheteur_WS008');
                f.CommentaireBlocagePdp_WS008 = (String)dpMap.get('CommentaireBlocagePdp_WS008');
                f.EntrepriseSansSiret_WS008 = (String)dpMap.get('EntrepriseSansSiret_WS008');
                f.ExcluLoi_WS008 = (String)dpMap.get('ExcluLoi_WS008');
                f.IdentifiantAdressage_WS008 = (String)dpMap.get('IdentifiantAdressage_WS008');
                f.IdentifiantObjetFacture_WS008 = (String)dpMap.get('IdentifiantObjetFacture_WS008');
                f.MailingEinvoicing_WS008 = (String)dpMap.get('MailingEinvoicing_WS008');
                f.MotifExonerationTva_WS008 = (String)dpMap.get('MotifExonerationTva_WS008');
                f.NumeroOrdreVente_WS008 = (String)dpMap.get('NumeroOrdreVente_WS008');
                f.PaysActeur_WS008 = (String)dpMap.get('PaysActeur_WS008');
                f.PresenceAnnuairePpf_WS008 = (String)dpMap.get('PresenceAnnuairePpf_WS008');
                f.ReferenceAcheteur_WS008 = (String)dpMap.get('ReferenceAcheteur_WS008');
                f.ReferenceAppelOffresLot_WS008 = (String)dpMap.get('ReferenceAppelOffresLot_WS008');
                f.ReferenceBonCommande_WS008 = (String)dpMap.get('ReferenceBonCommande_WS008');
                f.ReferenceComptableAcheteur_WS008 = (String)dpMap.get('ReferenceComptableAcheteur_WS008');
                f.ReferenceContrat_WS008 = (String)dpMap.get('ReferenceContrat_WS008');
                f.ReferenceProjet_WS008 = (String)dpMap.get('ReferenceProjet_WS008');
                f.SegmentClient_WS008 = (String)dpMap.get('SegmentClient_WS008');
                f.TypeContrat_WS008 = (String)dpMap.get('TypeContrat_WS008');
                f.TypeEnvoiDff_WS008 = (String)dpMap.get('TypeEnvoiDff_WS008');
                f.OdyActeurPayeur_WS008 = (String)dpMap.get('OdyActeurPayeur_WS008');
                f.OdyActeurAdresseA_WS008 = (String)dpMap.get('OdyActeurAdresseA_WS008');
                
            } else {
                
                // SET - Update / Create a Donnee Parcours record
                DonneeParcours__c d;
                Map<String, Object> dpMap = new Map<String, Object>();
                if(i.donneesParcoursId != NULL){
                    d = donneesParcoursMap.get(i.donneesParcoursId);
                    dpMap = (Map<String, Object>)JSON.deserializeUntyped(d.DonneesParcours__c);
                } else {
                    d = new DonneeParcours__c();
                }
                d.Etape__c = i.etape;
                d.Statut__c = i.statut;
                d.Parcours__c = i.parcours;
                d.RecordId__c = i.AccountId;
                
                // Données communes 
                if(i.AccountId != NULL){
                    dpMap.put('AccountId', i.AccountId);
                }
                if(i.Civilite != NULL){
                    dpMap.put('Civilite', i.Civilite);
                }
                if(i.ClasseClient != NULL){
                    dpMap.put('ClasseClient', i.ClasseClient);
                }
                if(i.ClientEntrepriseNationale != NULL){
                    dpMap.put('ClientEntrepriseNationale', i.ClientEntrepriseNationale);
                }
                if(i.ClientGrandCompte != NULL){
                    dpMap.put('ClientGrandCompte', i.ClientGrandCompte);
                }
                if(i.CMU != NULL){
                    dpMap.put('CMU', i.CMU);
                }
                if(i.CodeAPE != NULL){
                    dpMap.put('CodeAPE', i.CodeAPE);
                }
                if(i.CodeInterne1 != NULL){
                    dpMap.put('CodeInterne1', i.CodeInterne1);
                }
                if(i.CodeInterne2 != NULL){
                    dpMap.put('CodeInterne2', i.CodeInterne2);
                }
                if(i.CodeNaf != NULL){
                    dpMap.put('CodeNaf', i.CodeNaf);
                }
                if(i.CodePostalEF != NULL){
                    dpMap.put('CodePostalEF', i.CodePostalEF);
                }
                if(i.CodePostalSite != NULL){
                    dpMap.put('CodePostalSite', i.CodePostalSite);
                }
                if(i.ComplementNomEF != NULL){
                    dpMap.put('ComplementNomEF', i.ComplementNomEF);
                }
                if(i.ComplementNomSite != NULL){
                    dpMap.put('ComplementNomSite', i.ComplementNomSite);
                }
                if(i.ComplementVilleEF != NULL){
                    dpMap.put('ComplementVilleEF', i.ComplementVilleEF);
                }
                if(i.ComplementVilleSite != NULL){
                    dpMap.put('ComplementVilleSite', i.ComplementVilleSite);
                }
                if(i.ComplementVoieEF != NULL){
                    dpMap.put('ComplementVoieEF', i.ComplementVoieEF);
                }
                if(i.ComplementVoieSite != NULL){
                    dpMap.put('ComplementVoieSite', i.ComplementVoieSite);
                }
                if(i.CritereEnvoiCompte != NULL){
                    dpMap.put('CritereEnvoiCompte', i.CritereEnvoiCompte);
                }
                if(i.DescrNec != NULL){
                    dpMap.put('DescrNec', i.DescrNec);
                }
                if(i.Email != NULL){
                    dpMap.put('Email', i.Email);
                }
                if(i.EmailDupli1 != NULL){
                    dpMap.put('EmailDupli1', i.EmailDupli1);
                }
                if(i.EmailDupli2 != NULL){
                    dpMap.put('EmailDupli2', i.EmailDupli2);
                }
                if(i.EmailDupli3 != NULL){
                    dpMap.put('EmailDupli3', i.EmailDupli3);
                }
                if(i.EmailDupliO != NULL){
                    dpMap.put('EmailDupliO', i.EmailDupliO);
                }
                if(i.IdActeur != NULL){
                    dpMap.put('IdActeur', i.IdActeur);
                }
                if(i.IdRapEF != NULL){
                    dpMap.put('IdRapEF', i.IdRapEF);
                }
                if(i.IdRapSite != NULL){
                    dpMap.put('IdRapSite', i.IdRapSite);
                }
                if(i.IdSite != NULL){
                    dpMap.put('IdSite', i.IdSite);
                }
                if(i.InscritEnLigne != NULL){
                    dpMap.put('InscritEnLigne', i.InscritEnLigne);
                }
                if(i.InseeEF != NULL){
                    dpMap.put('InseeEF', i.InseeEF);
                }
                if(i.InseeSite != NULL){
                    dpMap.put('InseeSite', i.InseeSite);
                }
                if(i.MajAdresse != NULL){
                    dpMap.put('MajAdresse', i.MajAdresse);
                }
                if(i.MatriculeHexaviaEF != NULL){
                    dpMap.put('MatriculeHexaviaEF', i.MatriculeHexaviaEF);
                }
                if(i.MatriculeHexaviaSite != NULL){
                    dpMap.put('MatriculeHexaviaSite', i.MatriculeHexaviaSite);
                }
                if(i.ModeContact != NULL){
                    dpMap.put('ModeContact', i.ModeContact);
                }
                if(i.NomEF != NULL){
                    dpMap.put('NomEF', i.NomEF);
                }
                if(i.NomService != NULL){
                    dpMap.put('NomService', i.NomService);
                }
                if(i.NomVoieEF != NULL){
                    dpMap.put('NomVoieEF', i.NomVoieEF);
                }
                if(i.NomVoieSite != NULL){
                    dpMap.put('NomVoieSite', i.NomVoieSite);
                }
                if(i.NumeroEngagement != NULL){
                    dpMap.put('NumeroEngagement', i.NumeroEngagement);
                }
                if(i.NumVoieEF != NULL){
                    dpMap.put('NumVoieEF', i.NumVoieEF);
                }
                if(i.NumVoieSite != NULL){
                    dpMap.put('NumVoieSite', i.NumVoieSite);
                }
                if(i.PaysEF != NULL){
                    dpMap.put('PaysEF', i.PaysEF);
                }
                if(i.PaysSite != NULL){
                    dpMap.put('PaysSite', i.PaysSite);
                }
                if(i.Siret != NULL){
                    dpMap.put('Siret', i.Siret);
                }
                if(i.SiretPaiementCP != NULL){
                    dpMap.put('SiretPaiementCP', i.SiretPaiementCP);
                }
                if(i.StatutOccupant != NULL){
                    dpMap.put('StatutOccupant', i.StatutOccupant);
                }
                if(i.SupTel1 != NULL){
                    dpMap.put('SupTel1', i.SupTel1);
                }
                if(i.SupTel2 != NULL){
                    dpMap.put('SupTel2', i.SupTel2);
                }
                if(i.SupTel3 != NULL){
                    dpMap.put('SupTel3', i.SupTel3);
                }
                if(i.TelBureau != NULL){
                    dpMap.put('TelBureau', i.TelBureau);
                }
                if(i.TelFixe != NULL){
                    dpMap.put('TelFixe', i.TelFixe);
                }
                if(i.TelPortable != NULL){
                    dpMap.put('TelPortable', i.TelPortable);
                }
                if(i.Titulaire1Nom != NULL){
                    dpMap.put('Titulaire1Nom', i.Titulaire1Nom);
                }
                if(i.Titulaire2Nom != NULL){
                    dpMap.put('Titulaire2Nom', i.Titulaire2Nom);
                }
                if(i.Titulaire3Nom != NULL){
                    dpMap.put('Titulaire3Nom', i.Titulaire3Nom);
                }
                if(i.TypePortail != NULL){
                    dpMap.put('TypePortail', i.TypePortail);
                }
                if(i.Titulaire2Nom != NULL){
                    dpMap.put('TypeResidence', i.TypeResidence);
                }
                if(i.TypeSite != NULL){
                    dpMap.put('TypeSite', i.TypeSite);
                }
                if(i.VilleEF != NULL){
                    dpMap.put('VilleEF', i.VilleEF);
                }
                if(i.VilleSite != NULL){
                    dpMap.put('VilleSite', i.VilleSite);
                }
                
                // WS007 + WS008
                if(i.ApplicationSource != NULL){
                    dpMap.put('ApplicationSource', i.ApplicationSource);
                }
                if(i.CallFromApexClass != NULL){
                    dpMap.put('CallFromApexClass', i.CallFromApexClass);
                }
                if(i.CodeSysteme != NULL){
                    dpMap.put('CodeSysteme', i.CodeSysteme);
                }
                if(i.CreationCompte != NULL){
                    dpMap.put('CreationCompte', i.CreationCompte);
                }
                if(i.Origine != NULL){
                    dpMap.put('Origine', i.Origine);
                }
                if(i.TypeInscription != NULL){
                    dpMap.put('TypeInscription', i.TypeInscription);
                }
                if(i.IdCompte != NULL){
                    dpMap.put('IdCompte', i.IdCompte);
                } else {
                    dpMap.put('IdCompte', '');
                }
                if(i.numeroTvaIntracommunautaire != NULL){
                    dpMap.put('numeroTvaIntracommunautaire', i.numeroTvaIntracommunautaire);
                }
                if (i.idFiscal != null) {
                    dpMap.put('idFiscal', i.idFiscal);
                }
                if (i.segmentClient != null) {
                    dpMap.put('segmentClient', i.segmentClient);
                }
                if (i.clientEnCoursImmatriculation != null) {
                    dpMap.put('clientEnCoursImmatriculation', i.clientEnCoursImmatriculation);
                }
                if (i.paysActeur != null) {
                    dpMap.put('paysActeur', i.paysActeur);
                }
                if (i.adresseMailCommFacture != null) {
                    dpMap.put('adresseMailCommFacture', i.adresseMailCommFacture);
                }
                if (i.entrepriseSansSiret != null) {
                    dpMap.put('entrepriseSansSiret', i.entrepriseSansSiret);
                }
                if (i.acteurSansSite != null) {
                    dpMap.put('acteurSansSite', i.acteurSansSite);
                }

                //WS008 DFF
                if (i.IdActeur_WS008 != null) {
                    dpMap.put('IdActeur_WS008', i.IdActeur_WS008);
                }
                if (i.TypeRelation_WS008 != null) {
                    dpMap.put('TypeRelation_WS008', i.TypeRelation_WS008);
                }
                if (i.NumeroTvaIntracommunautaire_WS008 != null) {
                    dpMap.put('NumeroTvaIntracommunautaire_WS008', i.NumeroTvaIntracommunautaire_WS008);
                }
                if (i.IdFiscal_WS008 != null) {
                    dpMap.put('IdFiscal_WS008', i.IdFiscal_WS008);
                }
                if (i.AdresseMailCommFacture_WS008 != null) {
                    dpMap.put('AdresseMailCommFacture_WS008', i.AdresseMailCommFacture_WS008);
                }
                if (i.BlocagePdp_WS008 != null) {
                    dpMap.put('BlocagePdp_WS008', i.BlocagePdp_WS008);
                }
                if (i.ClientEnCoursImmatriculation_WS008 != null) {
                    dpMap.put('ClientEnCoursImmatriculation_WS008', i.ClientEnCoursImmatriculation_WS008);
                }
                if (i.CodeRoutageAcheteur_WS008 != null) {
                    dpMap.put('CodeRoutageAcheteur_WS008', i.CodeRoutageAcheteur_WS008);
                }
                if (i.CommentaireBlocagePdp_WS008 != null) {
                    dpMap.put('CommentaireBlocagePdp_WS008', i.CommentaireBlocagePdp_WS008);
                }
                if (i.EntrepriseSansSiret_WS008 != null) {
                    dpMap.put('EntrepriseSansSiret_WS008', i.EntrepriseSansSiret_WS008);
                }
                if (i.ExcluLoi_WS008 != null) {
                    dpMap.put('ExcluLoi_WS008', i.ExcluLoi_WS008);
                }
                if (i.IdentifiantAdressage_WS008 != null) {
                    dpMap.put('IdentifiantAdressage_WS008', i.IdentifiantAdressage_WS008);
                }
                if (i.IdentifiantObjetFacture_WS008 != null) {
                    dpMap.put('IdentifiantObjetFacture_WS008', i.IdentifiantObjetFacture_WS008);
                }
                if (i.MailingEinvoicing_WS008 != null) {
                    dpMap.put('MailingEinvoicing_WS008', i.MailingEinvoicing_WS008);
                }
                if (i.MotifExonerationTva_WS008 != null) {
                    dpMap.put('MotifExonerationTva_WS008', i.MotifExonerationTva_WS008);
                }
                if (i.NumeroOrdreVente_WS008 != null) {
                    dpMap.put('NumeroOrdreVente_WS008', i.NumeroOrdreVente_WS008);
                }
                if (i.PaysActeur_WS008 != null) {
                    dpMap.put('PaysActeur_WS008', i.PaysActeur_WS008);
                }
                if (i.PresenceAnnuairePpf_WS008 != null) {
                    dpMap.put('PresenceAnnuairePpf_WS008', i.PresenceAnnuairePpf_WS008);
                }
                if (i.ReferenceAcheteur_WS008 != null) {
                    dpMap.put('ReferenceAcheteur_WS008', i.ReferenceAcheteur_WS008);
                }
                if (i.ReferenceAppelOffresLot_WS008 != null) {
                    dpMap.put('ReferenceAppelOffresLot_WS008', i.ReferenceAppelOffresLot_WS008);
                }
                if (i.ReferenceBonCommande_WS008 != null) {
                    dpMap.put('ReferenceBonCommande_WS008', i.ReferenceBonCommande_WS008);
                }
                if (i.ReferenceComptableAcheteur_WS008 != null) {
                    dpMap.put('ReferenceComptableAcheteur_WS008', i.ReferenceComptableAcheteur_WS008);
                }
                if (i.ReferenceContrat_WS008 != null) {
                    dpMap.put('ReferenceContrat_WS008', i.ReferenceContrat_WS008);
                }
                if (i.ReferenceProjet_WS008 != null) {
                    dpMap.put('ReferenceProjet_WS008', i.ReferenceProjet_WS008);
                }
                if (i.SegmentClient_WS008 != null) {
                    dpMap.put('SegmentClient_WS008', i.SegmentClient_WS008);
                }
                if (i.TypeContrat_WS008 != null) {
                    dpMap.put('TypeContrat_WS008', i.TypeContrat_WS008);
                }
                if (i.TypeEnvoiDff_WS008 != null) {
                    dpMap.put('TypeEnvoiDff_WS008', i.TypeEnvoiDff_WS008);
                }
                if (i.OdyActeurPayeur_WS008 != null) {
                    dpMap.put('OdyActeurPayeur_WS008', i.OdyActeurPayeur_WS008);
                }
                if (i.OdyActeurAdresseA_WS008 != null) {
                    dpMap.put('OdyActeurAdresseA_WS008', i.OdyActeurAdresseA_WS008);
                }


                

                dpMap.put('CallCapAdresse', i.CallCapAdresse);
                dpMap.put('CallCapAdresseEF', i.CallCapAdresseEF);
                dpMap.put('CallCapAdresseSite', i.CallCapAdresseSite);
                dpMap.put('NewAdresseEF', i.NewAdresseEF);
                dpMap.put('NewAdresseSite', i.NewAdresseSite);

                d.DonneesParcours__c = (String)JSON.serialize(dpMap);
                system.debug('-- ' + dpMap);
                
                upsert d;
                f.donneesParcoursId = d.id;
            }
            outputList.add(f);
        }
        
        return outputList;
    }
    
    // VARIABLES
    public class FlowVariables {
        
        // --------- Variables globales
        @InvocableVariable
        public String donneesParcoursId;
        
        @InvocableVariable
        public Boolean isGet;
        
        @InvocableVariable
        public String etape;
        
        @InvocableVariable
        public String statut;
        
        @InvocableVariable
        public String parcours;
        
        // --------- Variables communes
        
        @InvocableVariable
        public String AccountId;
        
        @InvocableVariable
        public String Civilite;
        
        @InvocableVariable
        public String ClasseClient;
        
        @InvocableVariable
        public String ClientEntrepriseNationale;
        
        @InvocableVariable
        public String ClientGrandCompte;
        
        @InvocableVariable
        public String CMU;
        
        @InvocableVariable
        public String CodeAPE;
        
        @InvocableVariable
        public String CodeInterne1;
        
        @InvocableVariable
        public String CodeInterne2;
        
        @InvocableVariable
        public String CodeNaf;
        
        @InvocableVariable
        public String CodePostalEF;
        
        @InvocableVariable
        public String CodePostalSite;
        
        @InvocableVariable
        public String ComplementNomEF;
        
        @InvocableVariable
        public String ComplementNomSite;
        
        @InvocableVariable
        public String ComplementVilleEF;
        
        @InvocableVariable
        public String ComplementVilleSite;
        
        @InvocableVariable
        public String ComplementVoieEF;
        
        @InvocableVariable
        public String ComplementVoieSite;
        
        @InvocableVariable
        public String CritereEnvoiCompte;
        
        @InvocableVariable
        public String DescrNec;
        
        @InvocableVariable
        public String Email;
        
        @InvocableVariable
        public String EmailDupli1;
        
        @InvocableVariable
        public String EmailDupli2;
        
        @InvocableVariable
        public String EmailDupli3;
        
        @InvocableVariable
        public String EmailDupliO;
        
        @InvocableVariable
        public String IdActeur;
        
        @InvocableVariable
        public String IdCompte;
        
        @InvocableVariable
        public String IdRapEF;
        
        @InvocableVariable
        public String IdRapSite;
        
        @InvocableVariable
        public String IdSite;
        
        @InvocableVariable
        public String InscritEnLigne;
        
        @InvocableVariable
        public String InseeEF;
        
        @InvocableVariable
        public String InseeSite;
        
        @InvocableVariable
        public String MajAdresse;
        
        @InvocableVariable
        public String MatriculeHexaviaEF;
        
        @InvocableVariable
        public String MatriculeHexaviaSite;
        
        @InvocableVariable
        public String ModeContact;
        
        @InvocableVariable
        public String NomEF;
        
        @InvocableVariable
        public String NomService;
        
        @InvocableVariable
        public String NomVoieEF;
        
        @InvocableVariable
        public String NomVoieSite;
        
        @InvocableVariable
        public String NonEligibleCoupure;
        
        @InvocableVariable
        public String NumeroEngagement;
        
        @InvocableVariable
        public String NumVoieEF;
        
        @InvocableVariable
        public String NumVoieSite;
        
        @InvocableVariable
        public String PaysEF;
        
        @InvocableVariable
        public String PaysSite;
        
        @InvocableVariable
        public String Siret;
        
        @InvocableVariable
        public String SiretPaiementCP;
        
        @InvocableVariable
        public String StatutOccupant;
        
        @InvocableVariable
        public String SupTel1;
        
        @InvocableVariable
        public String SupTel2;
        
        @InvocableVariable
        public String SupTel3;
        
        @InvocableVariable
        public String TelBureau;
        
        @InvocableVariable
        public String TelFixe;
        
        @InvocableVariable
        public String TelPortable;
        
        @InvocableVariable
        public String Titulaire1Nom;
        
        @InvocableVariable
        public String Titulaire2Nom;
        
        @InvocableVariable
        public String Titulaire3Nom;
        
        @InvocableVariable
        public String TypePortail;
        
        @InvocableVariable
        public String TypeResidence;
        
        @InvocableVariable
        public String TypeSite;
        
        @InvocableVariable
        public String VilleEF;
        
        @InvocableVariable
        public String VilleSite;

        @InvocableVariable
        public String numeroTvaIntracommunautaire;

        @InvocableVariable
        public String idFiscal;

        @InvocableVariable
        public String segmentClient;

        @InvocableVariable
        public String clientEnCoursImmatriculation;

        @InvocableVariable
        public String paysActeur;

        @InvocableVariable
        public String adresseMailCommFacture;

        @InvocableVariable
        public String entrepriseSansSiret;

        @InvocableVariable
        public String acteurSansSite;

        // WS008 DFF
        @InvocableVariable
        public String IdActeur_WS008;

        @InvocableVariable
        public String TypeRelation_WS008;

        @InvocableVariable
        public String NumeroTvaIntracommunautaire_WS008;

        @InvocableVariable
        public String IdFiscal_WS008;

        @InvocableVariable
        public String AdresseMailCommFacture_WS008;

        @InvocableVariable
        public String BlocagePdp_WS008;

        @InvocableVariable
        public String ClientEnCoursImmatriculation_WS008;

        @InvocableVariable
        public String CodeRoutageAcheteur_WS008;

        @InvocableVariable
        public String CommentaireBlocagePdp_WS008;

        @InvocableVariable
        public String EntrepriseSansSiret_WS008;

        @InvocableVariable
        public String ExcluLoi_WS008;

        @InvocableVariable
        public String IdentifiantAdressage_WS008;

        @InvocableVariable
        public String IdentifiantObjetFacture_WS008;

        @InvocableVariable
        public String MailingEinvoicing_WS008;

        @InvocableVariable
        public String MotifExonerationTva_WS008;

        @InvocableVariable
        public String NumeroOrdreVente_WS008;

        @InvocableVariable
        public String PaysActeur_WS008;

        @InvocableVariable
        public String PresenceAnnuairePpf_WS008;

        @InvocableVariable
        public String ReferenceAcheteur_WS008;

        @InvocableVariable
        public String ReferenceAppelOffresLot_WS008;

        @InvocableVariable
        public String ReferenceBonCommande_WS008;

        @InvocableVariable
        public String ReferenceComptableAcheteur_WS008;

        @InvocableVariable
        public String ReferenceContrat_WS008;

        @InvocableVariable
        public String ReferenceProjet_WS008;

        @InvocableVariable
        public String SegmentClient_WS008;

        @InvocableVariable
        public String TypeContrat_WS008;

        @InvocableVariable
        public String TypeEnvoiDff_WS008;

        @InvocableVariable
        public String OdyActeurPayeur_WS008;

        @InvocableVariable
        public String OdyActeurAdresseA_WS008;

        
        // --------- Variables WS007 + WS008
        
        @InvocableVariable
        public String ApplicationSource;
        
        @InvocableVariable
        public String CallFromApexClass;
        
        @InvocableVariable
        public String CodeSysteme;
        
        @InvocableVariable
        public String CreationCompte;
        
        @InvocableVariable
        public String Origine;
        
        @InvocableVariable
        public String TypeInscription;

        @InvocableVariable
        public Boolean CallCapAdresse;

        @InvocableVariable
        public Boolean CallCapAdresseEF;

        @InvocableVariable
        public Boolean CallCapAdresseSite;

        @InvocableVariable
        public Boolean NewAdresseEF;

        @InvocableVariable
        public Boolean NewAdresseSite;
    }
}