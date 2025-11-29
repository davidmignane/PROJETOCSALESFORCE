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
// * Date      :  01/02/2023
// * Author    :  Inetum
// * MODIFICATION(S) 
// * Date - Author - #Ticket - Description
// ........................................................................................................
// * 18/01/2023 - Hilal Bushera - Update - Defition de la structure Apex-Defined de Compteur 
// * 09/08/2024 - siwar ben hamida - Ajout du commentaire
// ======================================================================================================== 

public with sharing class Dossier {
    
    @AuraEnabled    @InvocableVariable
    public  String idDossier ; 
    @AuraEnabled    @InvocableVariable
    public  String idActeur; 
    @AuraEnabled    @InvocableVariable
    public  String idCompte; 
    @AuraEnabled    @InvocableVariable
    public  String idSite; 
    @AuraEnabled    @InvocableVariable
    public  String libelleSousFamille; 
    @AuraEnabled    @InvocableVariable
    public  String natureDossier;
    @AuraEnabled    @InvocableVariable
    public  String descrCodeStatutDossier; 
    @AuraEnabled    @InvocableVariable
    public  String dateHeureCreationDossier; 
    @AuraEnabled    @InvocableVariable
    public  String dateHeureMajDossier; 
    @AuraEnabled    @InvocableVariable
    public  String libelleOrigineDemande;
    @AuraEnabled    @InvocableVariable
    public  String  typeDeDossier;
    @AuraEnabled    @InvocableVariable
    public  String  commentaire;
    
    
    // Define the structure of the Apex-Defined Variable
    public Dossier(
        String idDossier,
        String idActeur,
        String idCompte,
        String idSite,
        String libelleSousFamille,
        String natureDossier,
        String descrCodeStatutDossier,
        String dateHeureCreationDossier,
        String dateHeureMajDossier,
        String libelleOrigineDemande,
        String typeDeDossier,
        String commentaire
    ) {
        this.idDossier = idDossier ; 
        this.idActeur = idActeur ;
        this.idCompte = idCompte;
        this.idSite = idSite;
        this.libelleSousFamille = libelleSousFamille;
        this.natureDossier = natureDossier;
        this.descrCodeStatutDossier = descrCodeStatutDossier;
        this.dateHeureCreationDossier = dateHeureCreationDossier;
        this.dateHeureMajDossier = dateHeureMajDossier;
        this.libelleOrigineDemande = libelleOrigineDemande;
        this.typeDeDossier = typeDeDossier;
        this.commentaire = commentaire;
    }
    
    // Required no-argument constructor
    public Dossier() {}  
}