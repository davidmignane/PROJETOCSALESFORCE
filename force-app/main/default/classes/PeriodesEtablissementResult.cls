// ========================================================================================================
// * Organisation  :  Suez_RCD
// * File Name    :  PeriodesEtablissementResult.apxc
// * Description  :  
// * Source    :  
// * Date      :  15/09/2022 
// * Author    :  Inetum
// * MODIFICATION(S) 
// * Date - Author - #Ticket - Description
// ........................................................................................................
// *15/09/2022 - BEJAOUI Salsabil - Build - Création de la classe PeriodesEtablissementResult qui permet parser le resultat de la classe InvokeCallSiretQ.
// ======================================================================================================== 
public class PeriodesEtablissementResult {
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
    
}