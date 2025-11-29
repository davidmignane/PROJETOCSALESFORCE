/**
 * @description       : 
 * @author            : Khalidou I. Sow BA
 * @group             : 
 * @last modified on  : 11-27-2025
 * @last modified by  : David DIOP
 * 
 * 1.1   27-10-2023   Amara DIABATE        Update add callout Addnormalized in flow
 * 30/04/2025 - DD - 374898 - Contourner le RAP lorsque indisponible
**/

public with sharing class RapController {
    private static final SYNC_MDT001_ParametrageSynchro__mdt parametrageSynchro  = SYNC_MDT001_ParametrageSynchro__mdt.getInstance('ResponseCodeDown247');
    @AuraEnabled
    public static List<EntiteFacturation__c> getEntiteAdresses(String recordId) {
        return  [SELECT id,CodePostal__c,NumeroVoie__c,Pays__c,Ville__c,NomVoie__c,AdresseComplement__c,AdresseComplement3__c,AdresseComplement2__c,AdresseComplement4__c,INSEE__c 
                FROM EntiteFacturation__c 
                WHERE Id =:recordId WITH SECURITY_ENFORCED];
    }

    @AuraEnabled
    public static List<Account> getAccountAdresses(String recordId) {
        return  [Select id,ShippingPostalCode,ShippingCountry ,ShippingStreet from Account where Id =:recordId WITH SECURITY_ENFORCED];
    }

    @AuraEnabled
    public static List<Case> getCaseAdresses(String recordId) {
        return  [Select id,Web_Adresse_Facturation__c,Web_Adresse_Facturation_Ligne_2__c,Web_Adresse_Facturation_Ligne_3__c,Web_CP_Facturation__c,Web_Ville_Facturation__c from Case where Id =:recordId WITH SECURITY_ENFORCED];
    }

    @AuraEnabled
    public static String getCities(String key,String recordId,Boolean callCapAdresse) { 
        if(callCapAdresse){
            return JSON.serialize(RapService.getAllCitiesCapAdresse(key,recordId));
        }else {
            RapWrappers.CityWrapper wrappedRes = RapService.searchCities(key,recordId);
            return JSON.serialize(wrappedRes?.cities?.city); 
        }
        
        //return JSON.serialize(wrappedRes); 

    }
    
    @AuraEnabled
        public static String getStreets(Map<String,String> keys,String recordId,String postalCode,String city, String qualityCode,Boolean callCapAdresse) {           
        if(callCapAdresse){
            return JSON.serialize(RapService.getAllStreetsCapAdresse(keys,postalCode,city,qualityCode,recordId));
        } else {
            RapWrappers.StreetWrapper res =  RapService.searchStreets(keys,recordId);
            return JSON.serialize(res?.Streets);
        }
    } 

    @AuraEnabled
    public static Map<String,Object> addVerifyAddress(Map<String,String> payload,String recordId) {
        System.debug('payload '+payload);
        System.debug('payload '+recordId);
        Map<String, Object> response =  new Map<String,Object>();
        
        RapWrappers.AdressWrapper resp = RapService.addVerifyAddresses(payload,recordId);
        response.put('responseCode',  resp.responseCode);
        response.put('parametrageSynchro',parametrageSynchro.Valeur__c);
        response.put('response',  JSON.serialize(resp?.addaddressResponse));

        System.debug('#######response '+resp.responseCode);

        //return JSON.serialize(resp?.addaddressResponse);
        //return JSON.serialize(resp);
        return response;

    }

    @InvocableMethod(label='Add Normalized Address' description='Returns the address.' category='Address')
    public static List<AddNormalizedAddressResult> PostaddNormalizedAddress(FlowRequest[] FlowInputsRequest ) 
    {   
        // recuperation des params 
        Map<String,String> payload = New Map<String,String>(); 
        String recordId = '';
        for(FlowRequest request : FlowInputsRequest) {
            if (request.hexaviaCode != null && request.hexaviaCode != '') {
                payload.put('hexaviaCode', request.hexaviaCode); 
            }

            if (request.streetName != null && request.streetName != '') {
                payload.put('streetName', request.streetName); 
            }

            if (request.nameComplement != null && request.nameComplement != '') {
               payload.put('nameComplement', request.nameComplement); 
            }

            if (request.streetNumber != null) {
                payload.put('streetNumber', String.valueOf(request.streetNumber)); 
            }

            if (request.streetExt != null && request.streetExt != '') {
                payload.put('streetExt', request.streetExt); 
            }

            if (request.streetComplement != null && request.streetComplement != '') {
                payload.put('streetComplement', request.streetComplement); 
            }

            if (request.zipCode != null && request.zipCode != '') {
                payload.put('zipCode', request.zipCode); 
            }

            if (request.inseeCode != null && request.inseeCode != '') {
                payload.put('inseeCode', request.inseeCode); 
            }

            if (request.cityName != null && request.cityName != '') {
                payload.put('cityName', request.cityName); 
            }

            if (request.cityComplement != null && request.cityComplement != '') {
                payload.put('cityComplement', request.cityComplement); 
            }

            if (request.country != null && request.country != '') {
                payload.put('country', request.country); 
            } 
            if (request.qualityCode != null && request.qualityCode != '') {
                payload.put('qualityCode', request.qualityCode); 
            } 
            recordId =  request.recordId;
        }
        AddNormalizedAddressResult resultResponse = new AddNormalizedAddressResult(); 
        // appel de la methode addNormalizedAddress
        RapWrappers.AdressWrapper resp = RapService.addNormalizedAddress(payload,recordId);
        System.debug('responseCode'+resp?.responseCode);
        if( resp != null ) {
            System.debug(resp?.normalizedAddressResponse);

            RapWrappers.normalizedAddressResponse responseRequest = resp?.normalizedAddressResponse; 
            resultResponse.returnCode     = responseRequest?.returnCode; 
            resultResponse.returnMessage  = responseRequest?.returnMessage; 
            resultResponse.numberResults  = responseRequest?.numberResults; 
            RapWrappers.address address   = responseRequest?.address; 
            resultResponse.IdRap          = address?.IdRAP; 
            resultResponse.responseCode     = resp?.responseCode;

            System.debug( 'result :'+ resultResponse);  

            List<AddNormalizedAddressResult> responseWrapper= new List<AddNormalizedAddressResult>();
            responseWrapper.add(resultResponse); 
            return responseWrapper; 
        }
        else {
            return null;
        }
    }

    @AuraEnabled
    public static Map<String,Object> addNormalizedAddress(Map<String,String> payload , String recordId) {
        RapWrappers.AdressWrapper resp = RapService.addNormalizedAddress(payload, recordId);
        Map<String, Object> response =  new Map<String,Object>();
        System.debug(resp);
        response.put('responseCode',  resp.responseCode);
        response.put('parametrageSynchro',parametrageSynchro.Valeur__c);
        response.put('response',  JSON.serialize(resp?.normalizedAddressResponse));
        return response;
    }

    @AuraEnabled(cacheable=true)
    public static string getCountryList(){
        return RapService.getStaticResourceByName('Countries')?.Body.toString();
    }
   
    @AuraEnabled
    public static Map<String,Object> updateEntiteFacturation(List<EntiteFacturation__c> entiteList){
        Map<String, Object> res = new Map<String, Object>();
        res.put('error', false);
        try {
            update entiteList;
            res.put('data', entiteList);
        } catch (Exception e) { 
            res.put('error', true);
            LogHandlerException.LogException(e,'');
        }

        return res;
    }

    @AuraEnabled
    public static Boolean isDebugMode(){
        return RapService.getCustomMdtName('RapDebugActive').Valeur__c == '1';
    }
    
    //Input Call Add Normalized Address
    public class FlowRequest 
    {
        @InvocableVariable()
        public String hexaviaCode;

        @InvocableVariable()
        public String streetName;

        @InvocableVariable()
        public String nameComplement ;

        @InvocableVariable()
        public Integer streetNumber ;

        @InvocableVariable()
        public String streetExt;

        @InvocableVariable()
        public String streetComplement;

        @InvocableVariable()
        public String zipCode ;

        @InvocableVariable()
        public String inseeCode;

        @InvocableVariable(required=true)
        public String cityName;

        @InvocableVariable()
        public String cityComplement;

        @InvocableVariable(required=true)
        public String country;

        @InvocableVariable(required=true)
        public String qualityCode;

        @InvocableVariable
        public String recordId;
    }

    

    // Output call api Add Normalized Address
    public class AddNormalizedAddressResult {
        @InvocableVariable(label='Records for Output returnMessage' description='yourDescription' required=true)
        public String returnMessage;
         
        @InvocableVariable(label='Records for Output returnCode' description='yourDescription' required=true)
        public String returnCode;

        @InvocableVariable(label='Records for Output numberResults' description='yourDescription' required=true)
        public Integer numberResults; 

        @InvocableVariable(label='Records for Output IdRap' description='yourDescription' required=true)
        public String IdRap; 

        @InvocableVariable(label='Records for Output responseCode' description='yourDescription' required=true)
        public Integer responseCode; 
      }

}