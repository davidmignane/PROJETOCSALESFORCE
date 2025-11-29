/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 03-22-2024
 * @last modified by  : David DIOP
**/
// ========================================================================================================
// * Organisation  :  Suez_RCD
// * File Name    :  EtablissementResult.apxc
// * Description  :  
// * Source    :  
// * Date      :  15/09/2022
// * Author    :  Inetum
// * MODIFICATION(S) 
// * Date - Author - #Ticket - Description
// ........................................................................................................
// *15/09/2022 - BEJAOUI Salsabil - Build - Création de la classe EtablissementResult qui permet parser le resultat de la classe InvokeCallSiretQ.
// ======================================================================================================== 
// *23/11/2022 - Kamel BACCAR - Build - Ajout des champs numeroVoieEtablissement + libelleVoieEtablissement.
// * 02/09/2024 - ADIA -365778 - ajout categorieJuridiqueUniteLegale
// ======================================================================================================== 

public class EtablissementResult {
    @AuraEnabled    @InvocableVariable
    public  String activitePrincipaleRegistreMetiers_c;
    @AuraEnabled    @InvocableVariable
    public  String anneeEffectifs_c;
    @AuraEnabled    @InvocableVariable
    public  String dateCreation_c;
    @AuraEnabled    @InvocableVariable
    public  String dateDernierTraitement_c;
    @AuraEnabled    @InvocableVariable
    public  Boolean IsSiege_c ;
    @AuraEnabled    @InvocableVariable
    public  String nic_c;
    @AuraEnabled    @InvocableVariable
    public  String nombrePeriodes_c;
    @AuraEnabled    @InvocableVariable
    public  String siren_c;
    @AuraEnabled    @InvocableVariable
    public  String siret_c;
    @AuraEnabled    @InvocableVariable
    public  String statutDiffusion_c;
    @AuraEnabled    @InvocableVariable
    public  String trancheEffectifs_c;
    
    @AuraEnabled    @InvocableVariable
    public  String denominationUsuelle_c;
    
    @AuraEnabled    @InvocableVariable
    public  String caractereEmployeur_c;
    
    @AuraEnabled    @InvocableVariable
    public  String etatAdministratif_c;
   
    @AuraEnabled    @InvocableVariable
    public  String nomenclatureActivitePrincipale_c;

    @AuraEnabled    @InvocableVariable
    public  String activitePrincipale_c;
  
    @AuraEnabled    @InvocableVariable
    public  Date dateFin_c;
   
    @AuraEnabled    @InvocableVariable
    public  Date dateDebut_c;


    @AuraEnabled    @InvocableVariable
    public  string  uniteLegale_c;
        
    
    @AuraEnabled    @InvocableVariable
    public  String typeVoie_c;
    @AuraEnabled    @InvocableVariable
    public  String libellePaysEtranger_c;
    @AuraEnabled    @InvocableVariable
    public  String libelleCommuneEtranger_c;
    @AuraEnabled    @InvocableVariable
    public  String libelleCommune_c ;
    @AuraEnabled    @InvocableVariable
    public  String libelleCedex_c;
    @AuraEnabled    @InvocableVariable
    public  String indiceRepetition_c;
    @AuraEnabled    @InvocableVariable
    public  String complementAdresse_c;
    @AuraEnabled    @InvocableVariable
    public  String codePostal_c;
    @AuraEnabled    @InvocableVariable
    public  String codePaysEtranger_c;
    @AuraEnabled    @InvocableVariable
    public  String codeCommune_c;
    @AuraEnabled    @InvocableVariable
    public  String codeCedex_c;
    @AuraEnabled    @InvocableVariable
    public  String  numeroVoieEtablissement;
    @AuraEnabled    @InvocableVariable
    public  String  libelleVoieEtablissement;
    @AuraEnabled    @InvocableVariable
    public  String  denominationUniteLegale;
    // (('('('()')')'))
    @AuraEnabled    @InvocableVariable
    public  String  enseigne1Etablissement;
    @AuraEnabled  @InvocableVariable
    public  string etatAdministratifEtablissement;
    @AuraEnabled    @InvocableVariable
    public String categorieJuridiqueUniteLegale;
    
    public EtablissementResult(){



    }
}