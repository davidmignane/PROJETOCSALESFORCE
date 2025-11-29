// ========================================================================================================
// * Organisation  :  Suez_RCD
// * File Name    :  Invoke_Get_EF_By_Id_Acteur.apxc
// * Description  :  
// * Source    :  
// * Date      :  08/08/2022
// * Author    :  Inetum
// * MODIFICATION(S) 
// * Date - Author - #Ticket - Description
// ........................................................................................................
// * 29/06/2022 - KAMELBACCAR - Build - Création de la classe qui permet parser le resultat de la classe InvokeCallSiretQ. 
// ======================================================================================================== 
// *12/09/2022 - BEJAOUI Salsabil -Mise a jours aux champs 




public class SiretResult {

    @AuraEnabled    @InvocableVariable
    public  String statut;

    @AuraEnabled    @InvocableVariable
    public  String message_c;

    @AuraEnabled    @InvocableVariable
    public List  <EtablissementResult> etablissements; 

    @AuraEnabled    @InvocableVariable
    public AdresseEtablissementResult adresseEtablissement; 

    @AuraEnabled    @InvocableVariable
    public List<PeriodesEtablissementResult> periodesEtablissements; 
  
}