/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 03-13-2025
 * @last modified by  : David mignane DIOP 
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   03-12-2025   david.diop.ext@suez.com   Initial Version
**/
public with sharing class MappingActeursRelations {
    
    public class Requests {
        @InvocableVariable(label = 'Liste Acteur')
        public String jsonData;
    }
    public class Results {
        @InvocableVariable
        public List<ActeursRelationList>  acteurRelation;
    }
    public class ActeursRelation{
        @AuraEnabled
        public String idActeur;
        @AuraEnabled
        public String typeRelation;       
    }
    public class listeActeurs{
        @InvocableVariable
        public List<ActeursRelation> listeActeurs;
    }
    @InvocableMethod
    public static List<Results> traiterListeActeurs(List<Requests> jsonInput){
        
        List<Results> responseWrapper = new List<Results>();
        List<ActeursRelationList> acteurRelation = new List<ActeursRelationList>();
            
        for(Requests r : jsonInput){
            
            Results result = new Results();
            
            if(r.jsonData != NULL && r.jsonData != '' && r.jsonData != '{}'){
                
                listeActeurs parsedData = (listeActeurs) JSON.deserialize(r.jsonData, listeActeurs.class);
                List<String> setId = new List<String>();
                Map<String,String> accountMap = new Map<String,String>();
                for(ActeursRelation ac:parsedData.listeActeurs){
                    setId.add(ac.idActeur);
                }
                for(Account acc:[SELECT Id,ODY_Acteur_ID__c FROM Account WHERE ODY_Acteur_ID__c IN :setId]){
                        accountMap.put(acc.ODY_Acteur_ID__c,acc.Id);
                }
                for(ActeursRelation a:parsedData.listeActeurs){
                     ActeursRelationList acteur = new ActeursRelationList();
                    if(accountMap.containsKey(a.idActeur)){
                        acteur.idActeur = a.idActeur;
                        acteur.typeRelation = a.typeRelation;
                        acteur.idSalesforce = accountMap.get(a.idActeur);
                        acteurRelation.add(acteur);
                    } else {
                        acteur.idActeur = a.idActeur;
                        acteur.typeRelation = a.typeRelation;
                        acteur.idSalesforce = null;
                        acteurRelation.add(acteur);
                    }
                        
                }
                result.acteurRelation = acteurRelation;
            }
            
            responseWrapper.add(result);
        }
        
        return responseWrapper;
    }
}