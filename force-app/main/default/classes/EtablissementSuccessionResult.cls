/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 09-03-2024
 * @last modified by  : David mignane DIOP
**/
public with sharing class EtablissementSuccessionResult {

    @AuraEnabled    @InvocableVariable
    public  String siretEtablissementPredecesseur;
    @AuraEnabled    @InvocableVariable
    public  String siretEtablissementSuccesseur;
    @AuraEnabled    @InvocableVariable
    public  Boolean transfertSiege;
    @AuraEnabled    @InvocableVariable
    public  Boolean continuiteEconomique;
    @AuraEnabled    @InvocableVariable
    public  String dateLienSuccession;
    @AuraEnabled    @InvocableVariable
    public  String dateDernierTraitementLienSuccession;

    @AuraEnabled    @InvocableVariable
    public  String responseCode;
    @AuraEnabled    @InvocableVariable
    public  String messageRetour;

    public EtablissementSuccessionResult() {

    }
}