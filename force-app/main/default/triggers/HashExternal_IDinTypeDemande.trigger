/**
 * @description       : 
 * @author            : siwar.benhamida.ext@suez.com
 * @group             : 
 * @last modified on  : 10-16-2024
 * @last modified by  : siwar.benhamida.ext@suez.com
**/
trigger HashExternal_IDinTypeDemande on TypeDemande__c (before insert,before update) { 

    for(TypeDemande__c type : trigger.new){
        // Contatenation de name,Type ,Sous-type, Sous-sous-type et categorie
        // 14/10/2024 - US 361987 - SBH - Revoir les critère de doublon de Type de demande
        String ExternalId  = type.name  +type.Type__c;/*+type.SousType__c+type.SsType__c+type.Categorie__c;*/
       
        // Creer un hash a partir de ExternalId
        Blob hashExternalId = Crypto.generateDigest('MD5', Blob.valueOf(ExternalId));
        type.External_ID__c=EncodingUtil.base64Encode(hashExternalId);
    }
    
}