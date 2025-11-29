/**
  * @description       : 
 * @author            : siwar.benhamida.ext@suez.com
 * @group             : 
 * @last modified on  : 10-16-2024
 * @last modified by  : siwar.benhamida.ext@suez.com
**/
trigger HashExternal_IDinTranscodification on Transcodification__c (before insert,before update) { 
    for(Transcodification__c t : trigger.new){
        // Contatenation de Type et des Inputs
        // 16/10/2024 - US 361987 - SBH - Revoir les critère de doublon de transcodification
        String ExternalId  = t.Type__c+t.input1__c+t.input2__c+t.input3__c+t.input4__c/*+t.input5__c*/;
        if(t.Type__c == 'ProfileToPermSetAssignment' || t.Type__c =='ProfileRoleToPermSetAssignment'){
        	ExternalId = t.Type__c + t.input1__c + t.input2__c+ t.output1__c /*+t.input3__c+ t.output1__c + t.output2__c*/;    
        }
        // Creer un hash a partir de ExternalId
        Blob hashExternalId = Crypto.generateDigest('MD5', Blob.valueOf(ExternalId));
        t.External_ID__c=EncodingUtil.base64Encode(hashExternalId);
    }
    
}