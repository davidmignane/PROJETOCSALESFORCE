/**
 * @description       :
 * @author            : david.diop.ext@suez.com
 * @group             :
 * @last modified on  : 10-29-2024
 * @last modified by  : David mignane DIOP
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   10-22-2024   david.diop.ext@suez.com   Initial Version
 **/
public  class ParcoursDiagAss24_7 {
    @InvocableMethod()
    public static List<FlowVariables> ParcoursDiagAss24_7 (List<FlowVariables> inputList){
        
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
                //TODO
            } else
            {
                // SET - Update / Create a Donnee Parcours record
                DonneeParcours__c d;
                Map<String, Object> dpMap = new Map<String, Object>();
                if(i.donneesParcoursId != NULL){
                    d = donneesParcoursMap.get(i.donneesParcoursId);
                    dpMap = (Map<String, Object>)JSON.deserializeUntyped(d.DonneesParcours__c);
                } else {
                    d = new DonneeParcours__c();
                }
                d.Etape__c = i.InputEtape;
                d.Statut__c = i.statut;
                d.Parcours__c = 'DiagAss';
                d.RecordId__c = i.InputDemande_Id;
                
                // Données communes
                
                if(i.Input_EF_Id != NULL){
                    dpMap.put('Input_EF_Id', i.Input_EF_Id);
                }
                if(i.Input_EFODYActeur != NULL){
                    dpMap.put('Input_EFODYActeur', i.Input_EFODYActeur);
                }
                if(i.Input_EFODYCompte != NULL){
                    dpMap.put('Input_EFODYCompte', i.Input_EFODYCompte);
                }
                if(i.Input_SiteName != NULL){
                    dpMap.put('Input_SiteName', i.Input_SiteName);
                }
                if(i.InputDemande_Id != NULL){
                    dpMap.put('InputDemande_Id', i.InputDemande_Id);
                }
                if(i.Input_EF_Compte != NULL){
                    dpMap.put('Input_EF_Compte', i.Input_EF_Compte);
                }
                if(i.Input_IdSiteOdyConnu != NULL){
                    dpMap.put('Input_IdSiteOdyConnu', i.Input_IdSiteOdyConnu);
                }
                if(i.Input_ODYSITEId_MajSite != NULL){
                    dpMap.put('Input_ODYSITEId_MajSite', i.Input_ODYSITEId_MajSite);
                }
                if(i.output_IdCompteOdyWS007 != NULL){
                    dpMap.put('output_IdCompteOdyWS007', i.output_IdCompteOdyWS007);
                }
                if(i.output_IdActeurOdyWS007 != NULL){
                    dpMap.put('output_IdActeurOdyWS007', i.output_IdActeurOdyWS007);
                }
                if(i.output_IdRapOdyRAP != NULL){
                    dpMap.put('output_IdRapOdyRAP', i.output_IdRapOdyRAP);
                }
                
                // ----- Variables WS007
                if(i.Input_CmpVille_WS007 != NULL){
                    dpMap.put('Input_CmpVille_WS007', i.Input_CmpVille_WS007);
                }
                if(i.InputApplicationSource_WS007 != NULL){
                    dpMap.put('InputApplicationSource_WS007', i.InputApplicationSource_WS007);
                }
                if(i.InputCivilite_WS007 != NULL){
                    dpMap.put('InputCivilite_WS007', i.InputCivilite_WS007);
                }
                if(i.InputClasseClient_WS007 != NULL){
                    dpMap.put('InputClasseClient_WS007', i.InputClasseClient_WS007);
                }
                if(i.InputCmpNom_WS007 != NULL){
                    dpMap.put('InputCmpNom_WS007', i.InputCmpNom_WS007);
                }
                if(i.InputCmpVoie_WS007 != NULL){
                    dpMap.put('InputCmpVoie_WS007', i.InputCmpVoie_WS007);
                }
                if(i.InputCodeHexavia_WS007 != NULL){
                    dpMap.put('InputCodeHexavia_WS007', i.InputCodeHexavia_WS007);
                }
                if(i.InputCodeInsee_WS007 != NULL){
                    dpMap.put('InputCodeInsee_WS007', i.InputCodeInsee_WS007);
                }
                if(i.InputCodeSysteme_WS007 != NULL){
                    dpMap.put('InputCodeSysteme_WS007', i.InputCodeSysteme_WS007);
                }
                if(i.InputCreationCompte_WS007 != NULL){
                    dpMap.put('InputCreationCompte_WS007', i.InputCreationCompte_WS007);
                }
                if(i.InputIdActeur_WS007 != NULL){
                    dpMap.put('InputIdActeur_WS007', i.InputIdActeur_WS007);
                }
                if(i.InputIdRap_WS007 != NULL){
                    dpMap.put('InputIdRap_WS007', i.InputIdRap_WS007);
                }
                if(i.InputIdSite_WS007 != NULL){
                    dpMap.put('InputIdSite_WS007', i.InputIdSite_WS007);
                }
                if(i.InputMail_WS007 != NULL){
                    dpMap.put('InputMail_WS007', i.InputMail_WS007);
                }
                if(i.InputNom_WS007 != NULL){
                    dpMap.put('InputNom_WS007', i.InputNom_WS007);
                }
                if(i.inputNomVoie_WS007 != NULL){
                    dpMap.put('inputNomVoie_WS007', i.inputNomVoie_WS007);
                }
                if(i.inputNumVoie_WS007 != NULL){
                    dpMap.put('inputNumVoie_WS007', i.inputNumVoie_WS007);
                }
                if(i.InputOrigine_WS007 != NULL){
                    dpMap.put('InputOrigine_WS007', i.InputOrigine_WS007);
                }
                if(i.InputRUE_WS007 != NULL){
                    dpMap.put('InputRUE_WS007', i.InputRUE_WS007);
                }
                if(i.InputTelephoneFixe_WS007 != NULL){
                    dpMap.put('InputTelephoneFixe_WS007', i.InputTelephoneFixe_WS007);
                }
                if(i.InputTypeActeur_WS007 != NULL){
                    dpMap.put('InputTypeActeur_WS007', i.InputTypeActeur_WS007);
                }
                if(i.InputTypeSite_WS007 != NULL){
                    dpMap.put('InputTypeSite_WS007', i.InputTypeSite_WS007);
                }
                if(i.InputVille_WS007 != NULL){
                    dpMap.put('InputVille_WS007', i.InputVille_WS007);
                }
                if(i.IntputCP_WS007 != NULL){
                    dpMap.put('IntputCP_WS007', i.IntputCP_WS007);
                }
                
                // ------RAP
                if(i.InputCodeHexavia_RAP != NULL){
                    dpMap.put('InputCodeHexavia_RAP', i.InputCodeHexavia_RAP);
                }
                if(i.InputCodeInseeVille_RAP != NULL){
                    dpMap.put('InputCodeInseeVille_RAP', i.InputCodeInseeVille_RAP);
                }
                if(i.InputComplementNom_RAP != NULL){
                    dpMap.put('InputComplementNom_RAP', i.InputComplementNom_RAP);
                }
                if(i.InputCodePostal_RAP != NULL){
                    dpMap.put('InputCodePostal_RAP', i.InputCodePostal_RAP);
                }
                if(i.InputComplementVille_RAP != NULL){
                    dpMap.put('InputComplementVille_RAP', i.InputComplementVille_RAP);
                }
                if(i.InputComplementVoie_RAP != NULL){
                    dpMap.put('InputComplementVoie_RAP', i.InputComplementVoie_RAP);
                }
                if(i.InputNomVille_RAP != NULL){
                    dpMap.put('InputNomVille_RAP', i.InputNomVille_RAP);
                }
                if(i.InputNomVoie_RAP != NULL){
                    dpMap.put('InputNomVoie_RAP', i.InputNomVoie_RAP);
                }
                if(i.InputNumeroVoie_RAP != NULL){
                    dpMap.put('InputNumeroVoie_RAP', i.InputNumeroVoie_RAP);
                }

                // ------- WS008
                if(i.Input_cpltVoie_WS008 != NULL){
                    dpMap.put('Input_cpltVoie_WS008', i.Input_cpltVoie_WS008);
                }
                if(i.InputCodeHexavia_WS008 != NULL){
                    dpMap.put('InputCodeHexavia_WS008', i.InputCodeHexavia_WS008);
                }
                if(i.InputCodeInsee_WS008 != NULL){
                    dpMap.put('InputCodeInsee_WS008', i.InputCodeInsee_WS008);
                }
                if(i.InputCodePays_WS008 != NULL){
                    dpMap.put('InputCodePays_WS008', i.InputCodePays_WS008);
                }
                if(i.InputCP_WS008 != NULL){
                    dpMap.put('InputCP_WS008', i.InputCP_WS008);
                }
                if(i.InputCpltNom_WS008 != NULL){
                    dpMap.put('InputCpltNom_WS008', i.InputCpltNom_WS008);
                }
                if(i.InputCpltVille_WS008 != NULL){
                    dpMap.put('InputCpltVille_WS008', i.InputCpltVille_WS008);
                }
                if(i.InputId_WS008 != NULL){
                    dpMap.put('InputId_WS008', i.InputId_WS008);
                }
                if(i.InputIdRap_WS008 != NULL){
                    dpMap.put('InputIdRap_WS008', i.InputIdRap_WS008);
                }
                if(i.InputMajAdresse_WS008 != NULL){
                    dpMap.put('InputMajAdresse_WS008', i.InputMajAdresse_WS008);
                }
                if(i.InputNom_WS008 != NULL){
                    dpMap.put('InputNom_WS008', i.InputNom_WS008);
                }
                if(i.InputNomTitulaire1_WS008 != NULL){
                    dpMap.put('InputNomTitulaire1_WS008', i.InputNomTitulaire1_WS008);
                }
                if(i.InputNumSeul_WS008 != NULL){
                    dpMap.put('InputNumSeul_WS008', i.InputNumSeul_WS008);
                }
                if(i.InputOrigine_WS008 != NULL){
                    dpMap.put('InputOrigine_WS008', i.InputOrigine_WS008);
                }
                if(i.InputPrenom_WS008 != NULL){
                    dpMap.put('InputPrenom_WS008', i.InputPrenom_WS008);
                }
                if(i.InputStatutOccupant_WS008 != NULL){
                    dpMap.put('InputStatutOccupant_WS008', i.InputStatutOccupant_WS008);
                }
                if(i.InputVille_WS008 != NULL){
                    dpMap.put('InputVille_WS008', i.InputVille_WS008);
                }
                if(i.InputVoie_WS008 != NULL){
                    dpMap.put('InputVoie_WS008', i.InputVoie_WS008);
                }

                // ------- WS004
                if(i.InputCodeSysteme_WS004 != NULL){
                    dpMap.put('InputCodeSysteme_WS004', i.InputCodeSysteme_WS004);
                }
                if(i.InputCommentaire_WS004 != NULL){
                    dpMap.put('InputCommentaire_WS004', i.InputCommentaire_WS004);
                }
                if(i.InputIdActeur_WS004 != NULL){
                    dpMap.put('InputIdActeur_WS004', i.InputIdActeur_WS004);
                }
                if(i.InputIdSite_WS004 != NULL){
                    dpMap.put('InputIdSite_WS004', i.InputIdSite_WS004);
                }
                if(i.InputMethodeContact_WS004 != NULL){
                    dpMap.put('InputMethodeContact_WS004', i.InputMethodeContact_WS004);
                }
                if(i.InputNature_WS004 != NULL){
                    dpMap.put('InputNature_WS004', i.InputNature_WS004);
                }
                if(i.InputNiveau1_WS004 != NULL){
                    dpMap.put('InputNiveau1_WS004', i.InputNiveau1_WS004);
                }
                if(i.InputNiveau2_WS004 != NULL){
                    dpMap.put('InputNiveau2_WS004', i.InputNiveau2_WS004);
                }
                if(i.InputNiveau3_WS004 != NULL){
                    dpMap.put('InputNiveau3_WS004', i.InputNiveau3_WS004);
                }
                if(i.InputOrigine_WS004 != NULL){
                    dpMap.put('InputOrigine_WS004', i.InputOrigine_WS004);
                }
                if(i.InputUtilisateur_WS004 != NULL){
                    dpMap.put('InputUtilisateur_WS004', i.InputUtilisateur_WS004);
                }

                d.DonneesParcours__c = (String)JSON.serialize(dpMap);
                system.debug('-- ' + dpMap);
                
                insert d;
                f.donneesParcoursId = d.id;

            }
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
        public String InputEtape;
        
        @InvocableVariable
        public String statut;
        
        @InvocableVariable
        public String parcours;
        
        @InvocableVariable
        public Boolean Input_EF_Compte;
        @InvocableVariable
        public Boolean Input_IdSiteOdyConnu;
        @InvocableVariable
        public String Input_EF_Id;
        @InvocableVariable
        public String Input_EFODYActeur;
        @InvocableVariable
        public String Input_EFODYCompte;
        @InvocableVariable
        public String Input_SiteName;
        @InvocableVariable
        public String InputDemande_Id;

        @InvocableVariable
        public String Input_ODYSITEId_MajSite;
        @InvocableVariable
        public String output_IdCompteOdyWS007;
        @InvocableVariable
        public String output_IdActeurOdyWS007;
        @InvocableVariable
        public String output_IdRapOdyRAP;
        
        // ----- Variables WS007
        @InvocableVariable
        public String Input_CmpVille_WS007;
        @InvocableVariable
        public String InputApplicationSource_WS007;
        @InvocableVariable
        public String InputCivilite_WS007;
        @InvocableVariable
        public String InputClasseClient_WS007;
        @InvocableVariable
        public String InputCmpNom_WS007;
        @InvocableVariable
        public String InputCmpVoie_WS007;
        @InvocableVariable
        public String InputCodeHexavia_WS007;
        @InvocableVariable
        public String InputCodeInsee_WS007;
        @InvocableVariable
        public String InputCodeSysteme_WS007;
        @InvocableVariable
        public String InputCreationCompte_WS007;
        @InvocableVariable
        public String InputIdActeur_WS007;
        @InvocableVariable
        public String InputIdRap_WS007;
        @InvocableVariable
        public String InputIdSite_WS007;
        @InvocableVariable
        public String InputMail_WS007;
        @InvocableVariable
        public String InputNom_WS007;
        @InvocableVariable
        public String inputNomVoie_WS007;
        @InvocableVariable
        public String inputNumVoie_WS007;
        @InvocableVariable
        public String InputOrigine_WS007;
        @InvocableVariable
        public String InputRUE_WS007;
        @InvocableVariable
        public String InputTelephoneFixe_WS007;
        @InvocableVariable
        public String InputTypeActeur_WS007;
        @InvocableVariable
        public String InputTypeSite_WS007;
        @InvocableVariable
        public String InputVille_WS007;
        @InvocableVariable
        public String IntputCP_WS007;
        
        // ------RAP
        @InvocableVariable
        public String InputCodeHexavia_RAP;
        @InvocableVariable
        public String InputCodeInseeVille_RAP;
        @InvocableVariable
        public String InputComplementNom_RAP;
        @InvocableVariable
        public String InputCodePostal_RAP;
        @InvocableVariable
        public String InputComplementVille_RAP;
        @InvocableVariable
        public String InputComplementVoie_RAP;
        @InvocableVariable
        public String InputNomVille_RAP;
        @InvocableVariable
        public String InputNomVoie_RAP;
        @InvocableVariable
        public Integer InputNumeroVoie_RAP;
        
        
        // ------- WS008
        @InvocableVariable
        public String Input_cpltVoie_WS008;
        @InvocableVariable
        public String InputCodeHexavia_WS008;
        @InvocableVariable
        public String InputCodeInsee_WS008;
        @InvocableVariable
        public String InputCodePays_WS008;
        @InvocableVariable
        public String InputCP_WS008;
        @InvocableVariable
        public String InputCpltNom_WS008;
        @InvocableVariable
        public String InputCpltVille_WS008;
        @InvocableVariable
        public String InputId_WS008;
        @InvocableVariable
        public String InputIdRap_WS008;
        @InvocableVariable
        public String InputMajAdresse_WS008;
        @InvocableVariable
        public String InputNom_WS008;
        @InvocableVariable
        public String InputNomTitulaire1_WS008;
        @InvocableVariable
        public String InputNumSeul_WS008;
        @InvocableVariable
        public String InputOrigine_WS008;
        @InvocableVariable
        public String InputPrenom_WS008;
        @InvocableVariable
        public String InputStatutOccupant_WS008;
        @InvocableVariable
        public String InputVille_WS008;
        @InvocableVariable
        public String InputVoie_WS008;
        
        // ------- WS004
        @InvocableVariable
        public String InputCodeSysteme_WS004;
        @InvocableVariable
        public String InputCommentaire_WS004;
        @InvocableVariable
        public String InputIdActeur_WS004;
        @InvocableVariable
        public String InputIdSite_WS004;
        @InvocableVariable
        public String InputMethodeContact_WS004;
        @InvocableVariable
        public String InputNature_WS004;
        @InvocableVariable
        public String InputNiveau1_WS004;
        @InvocableVariable
        public String InputNiveau2_WS004;
        @InvocableVariable
        public String InputNiveau3_WS004;
        @InvocableVariable
        public String InputOrigine_WS004;
        @InvocableVariable
        public String InputUtilisateur_WS004;
    }
}