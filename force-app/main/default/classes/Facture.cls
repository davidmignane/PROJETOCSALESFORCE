/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 04-14-2023
 * @last modified by  : David Mignane Diop
**/
// ========================================================================================================
// * Organisation  : Suez_RCD
// * File Name    :  Invoke_Get_EF_By_Id_Acteur.apxc
// * Description  :  
// * Source    :  
// * Date      :  10/10/2022
// * Author    :  Inetum
// * MODIFICATION(S) 
// * Date - Author - #Ticket - Description
// ........................................................................................................
// * 10/10/2022 - Bejaoui Salsabil - Build - Création de l'output de l'entité facturation du flux 
// * 18/01/2023 - Hilal Bushera - Update - Define the structure of the Apex-Defined Variable
// ======================================================================================================== 

public with sharing class Facture {
    
    @AuraEnabled    @InvocableVariable
    public  String idFacture ; 
    @AuraEnabled    @InvocableVariable
    public  String dateFinalisation; 
    @AuraEnabled    @InvocableVariable
    public  String idDocument; 
    @AuraEnabled    @InvocableVariable
    public  String motifFacture; 
    @AuraEnabled    @InvocableVariable
    public  String montantTtcFacture; 
    @AuraEnabled    @InvocableVariable
    public  String montantTtcRestantDu;
    @AuraEnabled    @InvocableVariable
    public  String dateEcheance;
    @AuraEnabled    @InvocableVariable
    public  String dateExtraction;
    @AuraEnabled    @InvocableVariable
    public  String origineFacture;
    @AuraEnabled    @InvocableVariable
    public  String urlFacture;
    
    // Define the structure of the Apex-Defined Variable
    public Facture(
        String idFacture,
        String dateFinalisation,
        String idDocument,
        String motifFacture,
        String montantTtcFacture,
        String montantTtcRestantDu,
        String dateEcheance,
        String dateExtraction,
        String origineFacture,
        String urlFacture
    ) {
        this.idFacture = idFacture ; 
        this.dateFinalisation = dateFinalisation ;
        this.idDocument = idDocument;
        this.motifFacture = motifFacture;
        this.montantTtcFacture = montantTtcFacture;
        this.montantTtcRestantDu = montantTtcRestantDu;
        this.dateEcheance = dateEcheance;
        this.dateExtraction = dateExtraction;
        this.origineFacture = origineFacture;
        this.urlFacture = urlFacture;
    }
 
    // Required no-argument constructor
    public Facture() {}  
}