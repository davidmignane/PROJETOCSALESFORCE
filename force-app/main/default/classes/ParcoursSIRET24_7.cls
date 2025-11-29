/**
* @description       : Parcours SIRET - lecture / ecriture des données WS
* @author            : Imen Jaouadi
* @group             : 
* @last modified on  : 30-01-2025
* @last modified by  :
**/
public with sharing class ParcoursSIRET24_7 {
    
    @InvocableMethod()
    public static List<FlowVariables> ParcoursSIRET24_7 (List<FlowVariables> inputList){
        
        List<FlowVariables> outputList = new List<FlowVariables>();
        
        for(FlowVariables input : inputList){
            
            system.debug('-- input ' + input);
            
            FlowVariables f_vars = new FlowVariables();
                        
            DonneeParcours__c d=new DonneeParcours__c();
            Map<String, Object> dpMap = new Map<String, Object>();
            d.Etape__c = input.etape;
            d.Statut__c = input.statut;
            d.Parcours__c = 'Sirene';
            d.RecordId__c = input.IdCompte;
                
            // Données

            if(input.Input_codePostalEtablissement != NULL){
                dpMap.put('Input_codePostalEtablissement', input.Input_codePostalEtablissement);
            }

            if(input.Input_denominationUniteLegaleInsee != NULL) {
                dpMap.put('Input_denominationUniteLegaleInsee', input.Input_denominationUniteLegaleInsee);
            }
            
            if(input.input_nomVoie != NULL) {
                dpMap.put('input_nomVoie', input.input_nomVoie);
            }

            if(input.Input_siret != null ) {
                dpMap.put('Input_siret', input.Input_siret);
            }
            
            if(input.idCompte != NULL){
                dpMap.put('idCompte', input.idCompte);
            }

            if(input.callFromBatch != NULL){
                dpMap.put('callFromBatch', input.callFromBatch);
            }       
            
            d.DonneesParcours__c = (String)JSON.serialize(dpMap);
            system.debug('-- dpMap ' + dpMap);
            
            insert d;
            f_vars.donneesParcoursId = d.id;

            outputList.add(f_vars);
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
        
        // --------- Variables WS001

        @InvocableVariable
        public String IdCompte;

        @InvocableVariable
        public String Input_codePostalEtablissement;
        
        @InvocableVariable
        public String Input_denominationUniteLegaleInsee;
        
        @InvocableVariable
        public String input_nomVoie;
        
        @InvocableVariable
        public String Input_siret;
       
        @InvocableVariable
        public String callFromBatch; 
    }
}