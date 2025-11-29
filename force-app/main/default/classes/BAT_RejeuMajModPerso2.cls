/**
* @description       : Rejeu du MajModPerso2 pour les données 376509
* @author            : Ariane TANGUY
* @group             : 
* @last modified on  : 
* @last modified by  : 
**/
public class BAT_RejeuMajModPerso2 implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{	
    
    // BAT_RejeuMajModPerso2 b = new BAT_RejeuMajModPerso2();
    // Database.executeBatch(b);
    
    public BAT_RejeuMajModPerso2() {
    }
    
    public Database.querylocator start(Database.BatchableContext bc){
        
        // Recuperation des demandes KO ou à envoyer vers odyssee
        String query = 'SELECT AdresseComplement__c, NomVoie__c, NumeroVoie__c, TECH_SynchroStatus__c ' +
            'FROM EntiteFacturation__c ';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<EntiteFacturation__c> efList){
        
        List<EntiteFacturation__c> efToUpdate = new List<EntiteFacturation__c>();
        for(EntiteFacturation__c e : efList){
            Boolean addToList = false;
            if(e.TECH_SynchroStatus__c == 'En attente'){
                e.TECH_SynchroStatus__c = NULL;
                addToList = true;
            }
            if(e.NumeroVoie__c != NULL ||
               e.NomVoie__c != NULL ||
               e.AdresseComplement__c != NULL){
                   String adresse = (e.NumeroVoie__c != null ? e.NumeroVoie__c : '') + 
                       (e.NumeroVoie__c != null && e.NomVoie__c != NULL ? ' ' : '') + 
                       (e.NomVoie__c != null ? e.NomVoie__c : '');
                   if(e.AdresseComplement__c != adresse){
                       e.TECH_SynchroStatus__c = 'En attente';
                       if(Test.isRunningTest()){
                           e.TECH_Bypass__c = TRUE;
                       }
                       addToList = true;
                   }
               }
            if(addToList){
                efToUpdate.add(e);
            }
        }
        update efToUpdate;
    }
    
    public void finish(Database.BatchableContext bc){
    }
}