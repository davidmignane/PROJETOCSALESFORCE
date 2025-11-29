/**
 * @description       : 
 * @author            : siwar ben hamida
 * @group             : 
 * @last modified on  : 
 * @last modified by  : siwar ben hamida
**/
public with sharing  class EcheancierPaimentCollection {
    @AuraEnabled    @InvocableVariable
    public  String  montantEcheance;
    @AuraEnabled    @InvocableVariable
    public  String  dateEcheance;
    @AuraEnabled    @InvocableVariable
    public  String  type;
    
    // Define the structure of the Apex-Defined Variable
    public EcheancierPaimentCollection(
        String montantEcheance,
        String echeancierPaiment,
        String type
    ) {
        this.montantEcheance = montantEcheance ; 
        this.dateEcheance = dateEcheance;    
        this.type = type;     
    }
    
    // Required no-argument constructor
    public EcheancierPaimentCollection(){}
}