/**
 * @description       :
 * @author            : David DIOP
 * @group             :
 * @last modified on  : 09-30-2025
 * @last modified by  : David DIOP
 * 01/08/2025 - DD - 383603 - alimenter la balise origine dans les API DEP et ARR
 * 30/09/2025 - DD - 383022 - MCO - EAU] - SF_USER dans le champ commentaire interne (MAj GR_MpaMensualisation)
 **/
public with sharing class ParcoursArrivee247 {
    @InvocableMethod()
    public static List<FlowVariables> ParcoursArrivee247 (List<FlowVariables> inputList){
        Set<id> donneesParcoursIdSet = new Set<id>();
        for(FlowVariables i : inputList){
            donneesParcoursIdSet.add(i.donneesParcoursId);
        }
        List<DonneeParcours__c> dpToUpsert = new List<DonneeParcours__c>();
        List<FlowVariables> outputList = new List<FlowVariables>();
        
        Map<id, DonneeParcours__c> donneesParcoursMap = new Map<id, DonneeParcours__c>([SELECT id, DonneesParcours__c, Etape__c, Statut__c
                                                                                        FROM DonneeParcours__c 
                                                                                        WHERE id IN: donneesParcoursIdSet]);
        for(FlowVariables i : inputList){
            FlowVariables f = new FlowVariables();
            // GET
            if(i.isGet && i.donneesParcoursId != NULL){
                Map<String, Object> dpMap = (Map<String, Object>)JSON.deserializeUntyped(donneesParcoursMap.get(i.donneesParcoursId).DonneesParcours__c);
                f.etape = donneesParcoursMap.get(i.donneesParcoursId).Etape__c;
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
                d.RecordId__c = i.input_RecordId;
                
                // Données communes
                if(i.input_DescriptionDemande != NULL){
                    dpMap.put('input_DescriptionDemande', i.input_DescriptionDemande);
                }
                if(i.input_SousTypeDemande != NULL){
                    dpMap.put('input_SousTypeDemande', i.input_SousTypeDemande);
                }
                
                if(i.input_StatusDemande != NULL){
                    dpMap.put('input_StatusDemande', i.input_StatusDemande);
                }
                
                if(i.input_SubjectDemande != NULL){
                    dpMap.put('input_SubjectDemande', i.input_SubjectDemande);
                }
                if(i.input_TypeDemande != NULL){
                    dpMap.put('input_TypeDemande', i.input_TypeDemande);
                }
                if(i.input_TypologieDemande != NULL){
                    dpMap.put('input_TypologieDemande', i.input_TypologieDemande);
                }
                if(i.input_RecordId != NULL){
                    dpMap.put('input_RecordId', i.input_RecordId);
                }
                if(i.input_ModeDePaiementChoix != NULL){
                    dpMap.put('input_ModeDePaiementChoix', i.input_ModeDePaiementChoix);
                }
                if(i.input_PrelevementAEcheance != NULL){
                    dpMap.put('input_PrelevementAEcheance', i.input_PrelevementAEcheance);
                }
                if(i.input_PrelevementMensuel != NULL){
                    dpMap.put('input_PrelevementMensuel', i.input_PrelevementMensuel);
                }
                
                // --------- Variables Site
                if(i.input_JardinPiscineSite != NULL){
                    dpMap.put('input_JardinPiscineSite', i.input_JardinPiscineSite);
                }
                if(i.input_NombreOccupantsSite != NULL){
                    dpMap.put('input_NombreOccupantsSite', i.input_NombreOccupantsSite);
                }
                if(i.input_TypeResidenceSite != NULL){
                    dpMap.put('input_TypeResidenceSite', i.input_TypeResidenceSite);
                }
                if(i.input_TypeSite != NULL){
                    dpMap.put('input_TypeSite', i.input_TypeSite);
                }
                if(i.input_SurfaceLogementSite != NULL){
                    dpMap.put('input_SurfaceLogementSite', i.input_SurfaceLogementSite);
                }
                if(i.input_SurfaceTerrainSite != NULL){
                    dpMap.put('input_SurfaceTerrainSite', i.input_SurfaceTerrainSite);
                }
                if(i.input_SiteRecordId != NULL){
                    dpMap.put('input_SiteRecordId', i.input_SiteRecordId);
                }
                //--------- Variables WS016
                if(i.input_WS016_AlerteFuite != null){
                    dpMap.put('input_WS016_AlerteFuite', i.input_WS016_AlerteFuite);
                }
                if(i.input_WS016_Civilite != null){
                    dpMap.put('input_WS016_Civilite', i.input_WS016_Civilite);
                }
                if(i.input_WS016_CmpNom != null){
                    dpMap.put('input_WS016_CmpNom', i.input_WS016_CmpNom);
                }
                if(i.input_WS016_CmpVille != null){
                    dpMap.put('input_WS016_CmpVille', i.input_WS016_CmpVille);
                }
                if(i.input_WS016_CmpVoie != null){
                    dpMap.put('input_WS016_CmpVoie', i.input_WS016_CmpVoie);
                }
                if(i.input_WS016_CoherenceIndex != null){
                    dpMap.put('input_WS016_CoherenceIndex', i.input_WS016_CoherenceIndex);
                }
                if(i.input_WS016_CP != null){
                    dpMap.put('input_WS016_CP', i.input_WS016_CP);
                }
                if(i.input_WS016_DateArrivee != null){
                    dpMap.put('input_WS016_DateArrivee', i.input_WS016_DateArrivee);
                }
                if(i.input_WS016_EditionFacturePapier != null){
                    dpMap.put('input_WS016_EditionFacturePapier', i.input_WS016_EditionFacturePapier);
                }
                if(i.input_WS016_Iban != null){
                    dpMap.put('input_WS016_Iban', i.input_WS016_Iban);
                }
                if(i.input_WS016_IdCompte != null){
                    dpMap.put('input_WS016_IdCompte', i.input_WS016_IdCompte);
                }
                if(i.input_WS016_IdDemande != null){
                    dpMap.put('input_WS016_IdDemande', i.input_WS016_IdDemande);
                }
                if(i.input_WS016_IdSp1 != null){
                    dpMap.put('input_WS016_IdSp1', i.input_WS016_IdSp1);
                }
                if(i.input_WS016_Mensualisation != null){
                    dpMap.put('input_WS016_Mensualisation', i.input_WS016_Mensualisation);
                }
                if(i.input_WS016_ModeContactPrivilegie != null){
                    dpMap.put('input_WS016_ModeContactPrivilegie', i.input_WS016_ModeContactPrivilegie);
                }
                if(i.input_WS016_MontantEcheance != null){
                    dpMap.put('input_WS016_MontantEcheance', i.input_WS016_MontantEcheance);
                }
                if(i.input_WS016_Periode != null){
                    dpMap.put('input_WS016_Periode', i.input_WS016_Periode);
                }
                if(i.input_WS016_Prelevement != null){
                    dpMap.put('input_WS016_Prelevement', i.input_WS016_Prelevement);
                }
                if(i.input_WS016_ReleveSp1 != null){
                    dpMap.put('input_WS016_ReleveSp1', i.input_WS016_ReleveSp1);
                }
                if(i.input_WS016_Rue != null){
                    dpMap.put('input_WS016_Rue', i.input_WS016_Rue);
                }
                if(i.input_WS016_Rum != null){
                    dpMap.put('input_WS016_Rum', i.input_WS016_Rum);
                }
                if(i.input_WS016_SourceReleveSp1 != null){
                    dpMap.put('input_WS016_SourceReleveSp1', i.input_WS016_SourceReleveSp1);
                }
                if(i.input_WS016_StatutOccupant != null){
                    dpMap.put('input_WS016_StatutOccupant', i.input_WS016_StatutOccupant);
                }
                if(i.input_WS016_TelephoneFixe != null){
                    dpMap.put('input_WS016_TelephoneFixe', i.input_WS016_TelephoneFixe);
                }
                if(i.input_WS016_TelephoneMobile != null){
                    dpMap.put('input_WS016_TelephoneMobile', i.input_WS016_TelephoneMobile);
                }
                if(i.input_WS016_Titulaire1DateNaissance != null){
                    dpMap.put('input_WS016_Titulaire1DateNaissance', i.input_WS016_Titulaire1DateNaissance);
                }
                if(i.input_WS016_Titulaire1LieuNaissance != null){
                    dpMap.put('input_WS016_Titulaire1LieuNaissance', i.input_WS016_Titulaire1LieuNaissance);
                }
                if(i.input_WS016_Titulaire1Nom != null){
                    dpMap.put('input_WS016_Titulaire1Nom', i.input_WS016_Titulaire1Nom);
                }
                if(i.input_WS016_TitulaireCompte != null){
                    dpMap.put('input_WS016_TitulaireCompte', i.input_WS016_TitulaireCompte);
                }
                if(i.input_WS016_TypeParcours != null){
                    dpMap.put('input_WS016_TypeParcours', i.input_WS016_TypeParcours);
                }
                if(i.input_WS016_TypeReleveSp1 != null){
                    dpMap.put('input_WS016_TypeReleveSp1', i.input_WS016_TypeReleveSp1);
                }
                if(i.input_WS016_TypeResidence != null){
                    dpMap.put('input_WS016_TypeResidence', i.input_WS016_TypeResidence);
                }
                if(i.input_WS016_Ville != null){
                    dpMap.put('input_WS016_Ville', i.input_WS016_Ville);
                }
                 if(i.input_WS016_Origine != null){
                    dpMap.put('input_WS016_Origine', i.input_WS016_Origine);
                }
                
                // --------- Variables WS017
                if(i.input_WS017_OdyCompteIdMandat != NULL){
                    dpMap.put('input_WS017_OdyCompteIdMandat', i.input_WS017_OdyCompteIdMandat);
                }
                
                // --------- Variables WS018
                if(i.input_WS018_OrigineMandat != NULL){
                    dpMap.put('input_WS018_OrigineMandat', i.input_WS018_OrigineMandat);
                }
                if(i.input_WS018_OdyCompteIdMandat != NULL){
                    dpMap.put('input_WS018_OdyCompteIdMandat', i.input_WS018_OdyCompteIdMandat);
                }
                // --------- Variables WS019
                if(i.input_WS019_CP != NULL){
                    dpMap.put('input_WS019_CP', i.input_WS019_CP);
                }
                if(i.input_WS019_CpltVoie != NULL){
                    dpMap.put('input_WS019_CpltVoie', i.input_WS019_CpltVoie);
                }
                if(i.input_WS019_DateSignature != NULL){
                    dpMap.put('input_WS019_DateSignature', i.input_WS019_DateSignature);
                }
                if(i.input_WS019_Iban != NULL){
                    dpMap.put('input_WS019_Iban', i.input_WS019_Iban);
                }
                if(i.input_WS019_IdCompte != NULL){
                    dpMap.put('input_WS019_IdCompte', i.input_WS019_IdCompte);
                }
                if(i.input_WS019_LieuSignature != NULL){
                    dpMap.put('input_WS019_LieuSignature', i.input_WS019_LieuSignature);
                }
                if(i.input_WS019_Mail != NULL){
                    dpMap.put('input_WS019_Mail', i.input_WS019_Mail);
                }
                if(i.input_WS019_NumVoie != NULL){
                    dpMap.put('input_WS019_NumVoie', i.input_WS019_NumVoie);
                }
                if(i.input_WS019_Pays != NULL){
                    dpMap.put('input_WS019_Pays', i.input_WS019_Pays);
                }
                if(i.input_WS019_Rum != NULL){
                    dpMap.put('input_WS019_Rum', i.input_WS019_Rum);
                }
                if(i.input_WS019_TelMob != NULL){
                    dpMap.put('input_WS019_TelMob', i.input_WS019_TelMob);
                }
                if(i.input_WS019_Titulaire != NULL){
                    dpMap.put('input_WS019_Titulaire', i.input_WS019_Titulaire);
                }
                if(i.input_WS019_TypePaiement != NULL){
                    dpMap.put('input_WS019_TypePaiement', i.input_WS019_TypePaiement);
                }
                if(i.input_WS019_Ville != NULL){
                    dpMap.put('input_WS019_Ville', i.input_WS019_Ville);
                }
                if(i.input_WS019_Voie != NULL){
                    dpMap.put('input_WS019_Voie', i.input_WS019_Voie);
                }
                if(i.input_TechUserId != NULL){
                    dpMap.put('input_TechUserId', i.input_TechUserId);
                }
                
                d.DonneesParcours__c = (String)JSON.serialize(dpMap);
                
                insert d;
                f.donneesParcoursId = d.id;
                
            }
            outputList.add(f);
        }
        return outputList;
    }
    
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
        public String input_DescriptionDemande;
        @InvocableVariable
        public String input_SousTypeDemande;
        @InvocableVariable
        public String input_StatusDemande;
        @InvocableVariable
        public String input_SubjectDemande;
        @InvocableVariable
        public String input_TypeDemande;
        @InvocableVariable
        public String input_TypologieDemande;
        @InvocableVariable
        public String input_RecordId;
        @InvocableVariable
        public String input_ModeDePaiementChoix;
        @InvocableVariable
		public String input_PrelevementAEcheance;
        @InvocableVariable
        public String input_PrelevementMensuel;
        
        // --------- Variables Site
        @InvocableVariable
        public String input_JardinPiscineSite;
        @InvocableVariable
        public String input_NombreOccupantsSite;
        @InvocableVariable
        public String input_TypeResidenceSite;
        @InvocableVariable
        public String input_TypeSite;
        @InvocableVariable
        public integer input_SurfaceLogementSite;
        @InvocableVariable
        public integer input_SurfaceTerrainSite;
        @InvocableVariable
        public String input_SiteRecordId;
        
        // --------- Variables WS016
        @InvocableVariable
        public String input_WS016_AlerteFuite;
        @InvocableVariable
        public String input_WS016_Civilite;
        @InvocableVariable
        public String input_WS016_CmpNom;
        @InvocableVariable
        public String input_WS016_CmpVille;
        @InvocableVariable
        public String input_WS016_CmpVoie;
        @InvocableVariable
        public String input_WS016_CoherenceIndex;
        @InvocableVariable
        public String input_WS016_CP;
        @InvocableVariable
        public String input_WS016_DateArrivee;
        @InvocableVariable
        public String input_WS016_EditionFacturePapier;
        @InvocableVariable
        public String input_WS016_Iban;
        @InvocableVariable
        public String input_WS016_IdCompte;
        @InvocableVariable
        public String input_WS016_IdDemande;
        @InvocableVariable
        public String input_WS016_IdSp1;
        @InvocableVariable
        public String input_WS016_Mensualisation;
        @InvocableVariable
        public String input_WS016_ModeContactPrivilegie;
        @InvocableVariable
        public Double input_WS016_MontantEcheance;
        @InvocableVariable
        public String input_WS016_Periode;
        @InvocableVariable
        public String input_WS016_Prelevement;
        @InvocableVariable
        public String input_WS016_ReleveSp1;
        @InvocableVariable
        public String input_WS016_Rue;
        @InvocableVariable
        public String input_WS016_Rum;
        @InvocableVariable
        public String input_WS016_SourceReleveSp1;
        @InvocableVariable
        public String input_WS016_StatutOccupant;
        @InvocableVariable
        public String input_WS016_TelephoneFixe;
        @InvocableVariable
        public String input_WS016_TelephoneMobile;
        @InvocableVariable
        public String input_WS016_Titulaire1DateNaissance;
        @InvocableVariable
        public String input_WS016_Titulaire1LieuNaissance;
        @InvocableVariable
        public String input_WS016_Titulaire1Nom;
        @InvocableVariable
        public String input_WS016_TitulaireCompte;
        @InvocableVariable
        public String input_WS016_TypeParcours;
        @InvocableVariable
        public String input_WS016_TypeReleveSp1;
        @InvocableVariable
        public String input_WS016_TypeResidence;
        @InvocableVariable
        public String input_WS016_Ville;
        @InvocableVariable
        public String input_WS016_Origine;
        
        // --------- Variables WS017
        @InvocableVariable
        public String input_WS017_OdyCompteIdMandat;
        
        // --------- Variables WS018
        @InvocableVariable
        public String input_WS018_OdyCompteIdMandat;
        @InvocableVariable
        public String input_WS018_OrigineMandat;
        
        // --------- Variables WS019
        @InvocableVariable
        public String input_WS019_CP;
        @InvocableVariable
        public String input_WS019_CpltVoie;
        @InvocableVariable
        public String input_WS019_DateSignature;
        @InvocableVariable
        public String input_WS019_Iban;
        @InvocableVariable
        public String input_WS019_IdCompte;
        @InvocableVariable
        public String input_WS019_LieuSignature;
        @InvocableVariable
        public String input_WS019_Mail;
        @InvocableVariable
        public String input_WS019_NumVoie;
        @InvocableVariable
        public String input_WS019_Pays;
        @InvocableVariable
        public String input_WS019_Rum;
        @InvocableVariable
        public String input_WS019_TelMob;
        @InvocableVariable
        public String input_WS019_Titulaire;
        @InvocableVariable
        public String input_WS019_TypePaiement;
        @InvocableVariable
        public String input_WS019_Ville;
        @InvocableVariable
        public String input_WS019_Voie;
        
        @InvocableVariable
        public String input_TechUserId;
        
        
    }
}