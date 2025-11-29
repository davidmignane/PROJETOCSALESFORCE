/**
 * @description       : 
 * @author            : Hilal Bushera
 * @group             : 
**/
// ========================================================================================================
// * Organisation  : Suez_RCD
// * File Name    :  
// * Description  :  
// * Source    :  
// * Date      :  25/01/2023
// * Author    :  Inetum
// * MODIFICATION(S) 
// * Date - Author - #Ticket - Description
// ........................................................................................................
// * 18/01/2023 - Hilal Bushera - Update - Defition de la structure Apex-Defined de ATs 
// ======================================================================================================== 

public with sharing class ATsConstructor {
    
    @AuraEnabled    @InvocableVariable
    public  String idAT ; 
    @AuraEnabled    @InvocableVariable
    public  String dateCreation; 
    @AuraEnabled    @InvocableVariable
    public  String dateDebutRDV; 
    @AuraEnabled    @InvocableVariable
    public  String dateFinRDV; 
    @AuraEnabled    @InvocableVariable
    public  String dateRealisationRDV; 
    @AuraEnabled    @InvocableVariable
    public  String typeActiviteTerrain;
    @AuraEnabled    @InvocableVariable
    public  String etatAT;
    @AuraEnabled    @InvocableVariable
    public  String Commentaire;
    
    // Define the structure of the Apex-Defined Variable
    public ATsConstructor(
        String idAT,
        String dateCreation,
        String dateDebutRDV,
        String dateFinRDV,
        String dateRealisationRDV,
        String typeActiviteTerrain,
        String etatAT,
        String commentaire
    ) {
        this.idAT = idAT ; 
        this.dateCreation = dateCreation ;
        this.dateDebutRDV = dateDebutRDV;
        this.dateFinRDV = dateFinRDV;
        this.dateRealisationRDV = dateRealisationRDV;
        this.typeActiviteTerrain = typeActiviteTerrain;
        this.etatAT = etatAT;
        this.commentaire = commentaire;
    }
 
    // Required no-argument constructor
    public ATsConstructor() {}  
}