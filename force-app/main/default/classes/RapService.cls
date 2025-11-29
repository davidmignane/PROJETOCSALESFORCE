/**
 * @description       : Classe de service pour l'api RAP
 * @author            : Khalidou Sow BA
 * @group             :
 * @last modified on  : 09-29-2025
 * @last modified by  : AMARA DIABATE
 * 30/04/2025 - DD - 374898 - Contourner le RAP lorsque indisponible
 **/
public with sharing class RapService {
    
    static Map<String,String> rap_api = getCustomMdtNames(new List<String>{'RapApiKey','RapEndpoint','CapAdresseEndpoint'});
    
    public static RapWrappers.CityWrapper searchCities(String key,String recordId) {
        String path = '/cities?ZipCity='+EncodingUtil.urlEncode(key, 'UTF-8');
        String method = 'GET';
        RapWrappers.CityWrapper resp;
        try {
            Map<String, String> headers = new Map<String, String>{'KeyId' => rap_api.get('RapApiKey')};
            HttpResponse response = RapCallouts.doCallOut(rap_api.get('RapEndpoint')+path,method,null,headers,recordId);
            if (response.getStatusCode() == 200) {
                System.debug('res.getBody '+response.getBody());
                System.debug('res.getBody 2 '+ new RapWrappers.CityWrapper().parse(response.getBody()));
                resp = new RapWrappers.CityWrapper().parse(response.getBody()) ;
            }
            
        } catch (Exception e) {
            LogHandlerException.LogException(e,recordId);
        }
        return resp;
    }
    public static List<RapWrappers.city> getAllCitiesCapAdresse(String key,String recordId) {
        String path = rap_api.get('CapAdresseEndpoint')+key+'&step=SearchLocality&countryCode=FRA&languageCode=fr&jsoncallback=SearchAddress&callback=SearchAddress';
        String method = 'GET';
        Map<String, String> headers = new Map<String, String>();
        HttpResponse res2 = RapCallouts.doCallOut(path,method,null,headers,'');
        List<RapWrappers.city> cities =  new List<RapWrappers.city>();
        if (res2.getStatusCode() == 200) {
            System.debug(res2.getBody());
            string jsonString =  res2.getBody();
            string jsons = jsonString.replace('SearchAddress(','').replace(')','');
            Map<String,Object> result = (Map<String,Object>) JSON.deserializeUntyped(jsons);
            System.debug(result.get('addresses'));
            Map<String,Object> addresses = (Map<String,Object>) result.get('addresses');
            List<Object> adressList = (List<Object>)addresses.get('address');
            
            for(Object adrobj:adressList){
                Map<String, Object> addr = (Map<String, Object>) adrobj;
                if(addr.containsKey('inputOutput') && String.valueOf(addr.get('inputOutput')).trim() != ''){
                    RapWrappers.city citie =  new RapWrappers.city();
                    citie.zipCity = (String)addr.get('inputOutput');
                    citie.countryCode = ((String)addr.get('countryCode')).toUppercase();
                    citie.languageCode = (String)addr.get('languageCode');
                    citie.city = (String)addr.get('locality');
                    citie.inseeCode = (String)addr.get('localityId');
                    citie.postalCode = (String)addr.get('postalCode');
                    citie.qualityCode = (String)addr.get('qualityCode');
                    System.debug('test'+citie);
                    cities.add(citie);
                }
            }
        }
        return cities;
    }
    
    public static RapWrappers.StreetWrapper searchStreets(Map<String,String> keys,String recordId) {
        String method = 'GET';
        RapWrappers.StreetWrapper resp;
        try {
            Map<String, String> headers = new Map<String, String>{
                'KeyId' => rap_api.get('RapApiKey')
            };
            String path = '/streets?';
            for(String key : keys.keySet()){
                String param = '&'+key+'='+EncodingUtil.urlEncode(keys.get(key), 'UTF-8');
                path +=  param;
            }
            System.debug('path ' +path);
            HttpResponse  response = RapCallouts.doCallOut(rap_api.get('RapEndpoint')+path,method,null,headers,recordId);
            
            if (response.getStatusCode() == 200) {
                resp =  new RapWrappers.StreetWrapper().parse(response.getBody());
            }
        } catch (Exception e) {
            LogHandlerException.LogException(e,recordId);
        }
        return resp;
    }
    
    public static RapWrappers.Streets getAllStreetsCapAdresse(Map<String,String> keys,String postalCode,String city,String qualityCode,String recordId){
        String path = rap_api.get('CapAdresseEndpoint')+EncodingUtil.urlEncode(keys.get('street'),'UTF-8')+'&step=SearchStreet&countryCode=FRA&languageCode=fr&qualityCode='+qualityCode+'&localityId='+keys.get('inseeCode')+'&postalCode='+postalCode+'&locality='+EncodingUtil.urlEncode(city,'UTF-8')+'&jsoncallback=SearchAddress&callback=SearchAddress';
        String method = 'GET';
        Map<String, String> headers = new Map<String, String>();
        HttpResponse res2 = RapCallouts.doCallOut(path,method,null,headers,'');
        RapWrappers.Streets streets =  new RapWrappers.Streets();
        if (res2.getStatusCode() == 200) {
            System.debug(res2.getBody());
            string jsonString =  res2.getBody();
            string jsons = jsonString.replace('SearchAddress(','').replace(')','');
            Map<String,Object> result = (Map<String,Object>) JSON.deserializeUntyped(jsons);
            System.debug(result.get('addresses'));
            Map<String,Object> addresses = (Map<String,Object>) result.get('addresses');
            List<Object> adressList = (List<Object>)addresses.get('address');
            streets.Street = new List<RapWrappers.Street>();
            for(Object adrobj:adressList){
                Map<String, Object> addr = (Map<String, Object>) adrobj;
                if(addr.containsKey('inputOutput') && String.valueOf(addr.get('inputOutput')).trim() != ''){
                    RapWrappers.Street street =  new RapWrappers.Street();
                    street.streetCity = (String)addr.get('inputOutput');
                    street.countryCode = ((String)addr.get('countryCode')).toUppercase();
                    street.languageCode = (String)addr.get('languageCode');
                    street.city = (String)addr.get('locality');
                    street.cityComplement = (String)addr.get('localitySynonym');
                    street.inseeCode = (String)addr.get('localityId');
                    street.zipCode = (String)addr.get('postalCode');
                    street.qualityCode = (String)addr.get('qualityCode');
                    street.hexaviaCode = (String)addr.get('streetId');
                    street.streetType = (String)addr.get('streetType');
                    street.streetName = (String)addr.get('streetName');
                    street.streetInfo2 = (String)addr.get('streetInfo_2');
                    street.streetInfo1 = (String)addr.get('streetInfo_1');
                    streets.Street.add(street);
                }
            }
        }
        return streets;
    }
    
    public static RapWrappers.AdressWrapper addVerifyAddresses(Map<String,String> keys, String recordId) {
        System.debug('recordId'+recordId);
        RapWrappers.AdressWrapper resp  = New RapWrappers.AdressWrapper() ;
        HttpResponse response ;
        String path = '/addresses/addVerifyAddress?';
        String method = 'POST';
        try {
            Map<String, String> headers = new Map<String, String>{
                'KeyId' => rap_api.get('RapApiKey')
            };
            
            for(String key : keys.keySet()){
                // appel à la classe Translate accent pour retirer les caractères avec accent
                String param = '&'+key+'='+EncodingUtil.urlEncode(TranslateAccent.removeDiacritics(keys.get(key)),'UTF-8');
                // .replace('é', 'e')
                // .replace('è', 'e')
                // .replace('ê', 'e')
                // .replaceAll('[^a-zA-Z0-9\\s+]', ' '), 'UTF-8');
                path += param;
            }
            path+= '&language=FRA';
            System.debug('path'+path);
            response = RapCallouts.doCallOut(rap_api.get('RapEndpoint')+path,method,null,headers,recordId);
            System.debug('response'+response);
            resp.responseCode = response.getStatusCode();
            if (response.getStatusCode() == 200) {
                System.debug('###### test david voie1 '+response.getBody());
                resp =  new RapWrappers.AdressWrapper().parse(response.getBody());
                System.debug('###### test david voie '+resp);
                resp.responseCode = response.getStatusCode();
                Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                System.debug('path'+result.get('addaddressResponse'));
            }
        } catch (Exception e) {
            LogHandlerException.LogException(e,recordId);
        }
        return resp;
    }
    
    public static RapWrappers.AdressWrapper addNormalizedAddress(Map<String,String> keys,String recordId) {
        System.debug('address saisie key'+keys);
        RapWrappers.AdressWrapper resp  = New RapWrappers.AdressWrapper();
        HttpResponse response ;
        String path = '/addresses/addNormalizedAddress?';
        String method = 'POST';
        
        try {
            Map<String, String> headers = new Map<String, String>{
                'KeyId' => rap_api.get('RapApiKey')
            };
            for(String key : keys.keySet()){
                System.debug('test'+key+'tttt'+keys.get(key));
                String param = '&'+key+'='+EncodingUtil.urlEncode(keys.get(key), 'UTF-8');
                path += param;
            }
            path+= '&language=FRA';
            response = RapCallouts.doCallOut(rap_api.get('RapEndpoint')+path,method,null,headers,recordId);
            resp.responseCode = response.getStatusCode();
            if (response.getStatusCode() == 200) {
                resp =  new RapWrappers.AdressWrapper().parse(response.getBody().replaceFirst('addSelectedAddressResponse', 'normalizedAddressResponse'));
                resp.responseCode = response.getStatusCode();
            }
        } catch (Exception e) {
            LogHandlerException.LogException(e,recordId);
        }
        return resp;
    }
    
    public static StaticResource getStaticResourceByName(String name) {
        StaticResource static_resource = [SELECT Id, SystemModStamp,Body
                                  FROM StaticResource 
                                  WHERE Name = :name
                                  LIMIT 1];
        return static_resource;
    }
    
    public static Map<String,String> getCustomMdtNames(String[] metadataTypesNames) {
        //List<String> metadataTypesName = new List<String>{'DelaiRejeuAttente','DelaiRejeuErreur','DelaiResolutionMaxAttente','DelaiResolutionMaxErreur'};
        Map<String, String> metadata = new Map<String, String>();
        if (!metadataTypesNames.isEmpty()) {
            List<SYNC_MDT001_ParametrageSynchro__mdt> mdt = [   SELECT QualifiedApiName,Valeur__c 
                                                                FROM SYNC_MDT001_ParametrageSynchro__mdt 
                                                                WHERE QualifiedApiName 
                                                                IN :metadataTypesNames ];
            
            for (SYNC_MDT001_ParametrageSynchro__mdt meta : mdt) {
                metadata.put(meta.QualifiedApiName,String.valueOf(meta.Valeur__c));
            }
        }
        
        return metadata;
    }
    
    public static SYNC_MDT001_ParametrageSynchro__mdt getCustomMdtName(String metadataTypesName) {
        return [    SELECT QualifiedApiName,Valeur__c 
                    FROM SYNC_MDT001_ParametrageSynchro__mdt 
                    WHERE QualifiedApiName = :metadataTypesName  limit 1];
    }
    
}