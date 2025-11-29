/**
 * @description       : 
 * @author            : siwar ben hamida
 * @group             : 
 * @last modified on  : 
 * @last modified by  : siwar ben hamida
**/

public with sharing class EcheancierMensuCollection {
    @AuraEnabled    @InvocableVariable
    public  String  montantEcheance;
    @AuraEnabled    @InvocableVariable
    public  String  dateEcheance;
    
    // Define the structure of the Apex-Defined Variable
    public EcheancierMensuCollection(
        String montantEcheance,
        String dateEcheance
    ) {
        this.montantEcheance = montantEcheance ; 
        this.dateEcheance = dateEcheance;     
    }
    
    // Required no-argument constructor
    public EcheancierMensuCollection(){}
}