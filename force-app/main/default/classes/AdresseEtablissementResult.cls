// ========================================================================================================
// * Organisation  :  Suez_RCD
// * File Name    :  AdresseEtablissementResult.apxc
// * Description  :  
// * Source    :  
// * Date      :  08/08/2022
// * Author    :  Inetum
// * MODIFICATION(S) 
// * Date - Author - #Ticket - Description
// ........................................................................................................
// *15/09/2022 - BEJAOUI Salsabil - Build - Création de la classe AdresseEtablissementResult qui permet parser le resultat de la classe InvokeCallSiretQ.
// ======================================================================================================== 

public class AdresseEtablissementResult {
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
}