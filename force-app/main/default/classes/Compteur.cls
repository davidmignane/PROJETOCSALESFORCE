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
// * 18/01/2023 - Hilal Bushera - Update - Defition de la structure Apex-Defined de Compteur 
// ======================================================================================================== 

public with sharing class Compteur {
    
    @AuraEnabled    @InvocableVariable
    public  String idCompteur ; 
    @AuraEnabled    @InvocableVariable
    public  String numDeSerie; 
    @AuraEnabled    @InvocableVariable
    public  String dateInstallation; 
    @AuraEnabled    @InvocableVariable
    public  String dateDepose; 
    @AuraEnabled    @InvocableVariable
    public  String diametreCompteur; 
    @AuraEnabled    @InvocableVariable
    public  String etatCompteur;
    
    // Define the structure of the Apex-Defined Variable
    public Compteur(
        String idCompteur,
        String numDeSerie,
        String dateInstallation,
        String dateDepose,
        String diametreCompteur,
        String etatCompteur
    ) {
        this.idCompteur = idCompteur ; 
        this.numDeSerie = numDeSerie ;
        this.dateInstallation = dateInstallation;
        this.dateDepose = dateDepose;
        this.diametreCompteur = diametreCompteur;
        this.etatCompteur = etatCompteur;
    }
 
    // Required no-argument constructor
    public Compteur() {}  
}