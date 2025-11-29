/**
* @description       : Parcours Depart - lecture / ecriture des données WS
* @author            : Amara DIABATE
* @group             : 
* @last modified on  : 08-05-2025
* @last modified by  : david  diop
* 01/08/2025 - DD - 383603 - alimenter la balise origine dans les API DEP et ARR
**/
public with sharing class ParcoursDepart24_7 {

    @InvocableMethod()
    public static List<FlowVariables> ParcoursDepart24_7 (List<FlowVariables> inputList){
        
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
            
            system.debug('-- i ' + i);
            
            FlowVariables f = new FlowVariables();
            
            // GET
            if(i.isGet && i.donneesParcoursId != NULL){
                
                system.debug('-- ' + donneesParcoursMap.get(i.donneesParcoursId).DonneesParcours__c);
                
                Map<String, Object> dpMap = (Map<String, Object>)JSON.deserializeUntyped(donneesParcoursMap.get(i.donneesParcoursId).DonneesParcours__c);
                system.debug('-- ' + dpMap);
                
                f.etape = donneesParcoursMap.get(i.donneesParcoursId).Etape__c;
                
                // Données communes
               
                f.CodePostalEF = (String)dpMap.get('CodePostalEF');
                f.idCompte = (String)dpMap.get('idCompte');
                f.Input_idSP1 = (String)dpMap.get('Input_idSP1');       
                f.NomEF = (String)dpMap.get('NomEF');
                f.NumVoieEF = (String)dpMap.get('NumVoieEF');
                f.PaysEF = (String)dpMap.get('PaysEF');
                f.VilleEF = (String)dpMap.get('VilleEF');
                f.Input_MatriculeVoieHexavia = (String)dpMap.get('Input_MatriculeVoieHexavia');
                f.Input_idDemande = (String)dpMap.get('Input_idDemande');
                f.Input_editionFacturePapier = (String)dpMap.get('Input_editionFacturePapier');
                f.Input_demande = (String)dpMap.get('Input_demande');
                f.input_Adressecomplement3 = (String)dpMap.get('input_Adressecomplement3');
                f.input_Adressecomplement2 = (String)dpMap.get('input_Adressecomplement2');
                f.input_Adressecomplement = (String)dpMap.get('input_Adressecomplement');
                f.Input_EF_Id = (String)dpMap.get('Input_EF_Id');
                f.input_description =  (String)dpMap.get('input_description');
                f.Is_update_EF = (String)dpMap.get('Is_update_EF');
                
                // WS011
                f.callFromBatch = (String)dpMap.get('callFromBatch');
                f.WS011_Input_CoherenceIndex = (String)dpMap.get('WS011_Input_CoherenceIndex');
                f.WS011_Input_idDemande = (String)dpMap.get('WS011_Input_idDemande');
                f.WS011_Input_dateDepart = (Datetime)dpMap.get('WS011_Input_dateDepart');
                f.WS011_Input_editionFacturePapier = (String)dpMap.get('WS011_Input_editionFacturePapier');
                f.WS011_Input_Releve_Sp1 = (String)dpMap.get('WS011_Input_Releve_Sp1');
                f.WS011_Input_Source_Releve_Sp1 = (String)dpMap.get('WS011_Input_Source_Releve_Sp1');
                f.WS011_Input_type_parcours = (String)dpMap.get('WS011_Input_type_parcours');
                f.WS011_Input_type_releve_sp1 = (String)dpMap.get('WS011_Input_type_releve_sp1');
                f.WS011_Input_idSP1 = (String)dpMap.get('WS011_Input_idSP1');
                f.Input_origine = (String)dpMap.get('Input_origine');
                
               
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
                d.Parcours__c = 'Depart';
                d.RecordId__c = i.Input_idDemande;
                
                // Données communes

                if(i.CodePostalEF != NULL){
                    dpMap.put('CodePostalEF', i.CodePostalEF);
                }

                if(i.Input_EF_Id != NULL) {
                    dpMap.put('Input_EF_Id', i.Input_EF_Id);
                }
                
                if(i.Is_update_EF != NULL) {
                    dpMap.put('Is_update_EF', i.Is_update_EF);
                }

                if(i.input_description != null ) {
                    dpMap.put('input_description', i.input_description);
                }
              
                if(i.idCompte != NULL){
                    dpMap.put('idCompte', i.idCompte);
                }
              
                if(i.NomEF != NULL){
                    dpMap.put('NomEF', i.NomEF);
                }
                
                if(i.NumVoieEF != NULL){
                    dpMap.put('NumVoieEF', i.NumVoieEF);
                }
        
                if(i.PaysEF != NULL){
                    dpMap.put('PaysEF', i.PaysEF);
                }
                if(i.VilleEF != NULL){
                    dpMap.put('VilleEF', i.VilleEF);
                }

                if(i.Input_MatriculeVoieHexavia != NULL){
                    dpMap.put('Input_MatriculeVoieHexavia', i.Input_MatriculeVoieHexavia);
                }
                if(i.Input_idDemande != NULL){
                    dpMap.put('Input_idDemande', i.Input_idDemande);
                }
                if(i.input_Adressecomplement3 != NULL){
                    dpMap.put('input_Adressecomplement3', i.input_Adressecomplement3);
                }
                if(i.input_Adressecomplement2 != NULL){
                    dpMap.put('input_Adressecomplement2', i.input_Adressecomplement2);
                }
                if(i.input_Adressecomplement != NULL){
                    dpMap.put('input_Adressecomplement', i.input_Adressecomplement);
                }

                if(i.input_AdresseEfModifie != NULL){
                    dpMap.put('input_AdresseEfModifie', i.input_AdresseEfModifie);
                }

                
              
                // WS011
                if(i.callFromBatch != NULL){
                    dpMap.put('callFromBatch', i.callFromBatch);
                }
                if(i.WS011_Input_CoherenceIndex != NULL){
                    dpMap.put('WS011_Input_CoherenceIndex', i.WS011_Input_CoherenceIndex);
                }
                if(i.WS011_Input_idDemande != NULL){
                    dpMap.put('WS011_Input_idDemande', i.WS011_Input_idDemande);
                }
                if(i.WS011_Input_dateDepart != NULL){
                    dpMap.put('WS011_Input_dateDepart', i.WS011_Input_dateDepart);
                } 
                if(i.WS011_Input_editionFacturePapier != NULL){
                    dpMap.put('WS011_Input_editionFacturePapier', i.WS011_Input_editionFacturePapier);
                } 
                if(i.WS011_Input_Releve_Sp1 != NULL){
                    dpMap.put('WS011_Input_Releve_Sp1', i.WS011_Input_Releve_Sp1);
                } 
                if(i.WS011_Input_Source_Releve_Sp1 != NULL){
                    dpMap.put('WS011_Input_Source_Releve_Sp1', i.WS011_Input_Source_Releve_Sp1);
                } 
                if(i.WS011_Input_type_parcours != NULL){
                    dpMap.put('WS011_Input_type_parcours', i.WS011_Input_type_parcours);
                } 
                if(i.WS011_Input_type_releve_sp1 != NULL){
                    dpMap.put('WS011_Input_type_releve_sp1', i.WS011_Input_type_releve_sp1);
                }                
                if(i.WS011_Input_idSP1 != NULL){
                    dpMap.put('WS011_Input_idSP1', i.WS011_Input_idSP1);
                }    
                if(i.Input_origine != NULL){
                    dpMap.put('Input_origine', i.Input_origine);
                }              
                
                d.DonneesParcours__c = (String)JSON.serialize(dpMap);
                system.debug('-- ' + dpMap);
                
                insert d;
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
        public String Input_EF_Id;

        @InvocableVariable
        public String Is_update_EF;

        @InvocableVariable
        public String CodePostalEF;
        
        @InvocableVariable
        public String Input_idDemande;

        @InvocableVariable
        public String IdCompte;

        @InvocableVariable
        public String Input_MatriculeVoieHexavia;
        
        @InvocableVariable
        public String NomEF;
        
        @InvocableVariable
        public String NumVoieEF;
        
        @InvocableVariable
        public String Input_demande;
       
        @InvocableVariable
        public String PaysEF;
        
        @InvocableVariable
        public String VilleEF;

        @InvocableVariable
        public String Input_idSP1;

        @InvocableVariable
        public String Input_editionFacturePapier;

        @InvocableVariable
        public String input_description;

        @InvocableVariable
        public String input_Adressecomplement;

        @InvocableVariable
        public String input_Adressecomplement2;

        @InvocableVariable
        public String input_Adressecomplement3;

        @InvocableVariable
        public String input_AdresseEfModifie;
        
        // --------- Variables WS011
        
        @InvocableVariable
        public String callFromBatch; 
        @InvocableVariable
        public String WS011_Input_idDemande;
        @InvocableVariable
        public String WS011_Input_CoherenceIndex;
        
        @InvocableVariable
        public Datetime WS011_Input_dateDepart;
       
        @InvocableVariable
        public String WS011_Input_editionFacturePapier;

        @InvocableVariable
        public String WS011_Input_Releve_Sp1;

         @InvocableVariable
        public String WS011_Input_Source_Releve_Sp1;

        @InvocableVariable
        public String WS011_Input_type_parcours;

        @InvocableVariable
        public String WS011_Input_type_releve_sp1;

        @InvocableVariable
        public String WS011_Input_idSP1;

        @InvocableVariable
        public String Input_origine;
    }
}