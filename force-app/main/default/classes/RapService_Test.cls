/**
 * @description       : classe de test Rap Service
 * @author            : Khalidou Sow BA
 * @group             : 
 * @last modified on  : 12-13-2024
 * @last modified by  : Amara DIABATE
**/
@isTest public with sharing class RapService_Test {
    
    @isTest
    static void searchCitiesTest(){
        Test.setMock(HttpCalloutMock.class, new RapCalloutMock('CITY',200) );
        Test.startTest();
            RapWrappers.CityWrapper res = RapService.searchCities('31000','');
            System.debug('31000 TOULOUSE '+res.cities.city[0].zipCity);
            System.assertEquals('31000 TOULOUSE', res.cities.city[0].zipCity);
        Test.stopTest();
    }

    @isTest
    static void searchCitiesTestKO(){
        Test.setMock(HttpCalloutMock.class, new RapCalloutMock('CITY',400) );
        Test.startTest();
            RapWrappers.CityWrapper res = RapService.searchCities('31000','');
            System.assertEquals(null, res);
        Test.stopTest();
    }

    @isTest
    static void searchStreetsTest(){
        Map<String, String> params = new Map<String, String>{
                'hexaviaCode' =>  '',
                'streetName' =>  'RUE ROQUE DE FILLOL',
                'nameComplement' => '',
                'streetNumber' =>  '12',
                'streetExt' =>  '',
                'streetComplement' =>  '',
                'zipCode' =>  '92800',
                'inseeCode' =>  '92062',
                'cityName' =>  'PUTEAUX',
                'cityComplement' =>  '',
                'country' =>  'FRANCE',
                'language' =>  'FRA',
                'hexaviaCode' =>  '123456'
        };
        Test.setMock(HttpCalloutMock.class, new RapCalloutMock('STREET',200) );
        Test.startTest();
            RapWrappers.StreetWrapper res = RapService.searchStreets(params,'');
            System.debug('res '+res);
            System.assert(res.Streets.Street.size() > 0 );
        Test.stopTest();
    }

    @isTest
    static void searchStreetsTestKO(){
        Map<String, String> params = new Map<String, String>{
                'hexaviaCode' =>  '',
                'streetName' =>  'RUE ROQUE DE FILLOL',
                'nameComplement' => '',
                'streetNumber' =>  '12',
                'streetExt' =>  '',
                'streetComplement' =>  '',
                'zipCode' =>  '92800',
                'inseeCode' =>  '92062',
                'cityName' =>  'PUTEAUX',
                'cityComplement' =>  '',
                'country' =>  'FRANCE',
                'language' =>  'FRA'
        };
        Test.setMock(HttpCalloutMock.class, new RapCalloutMock('STREET',400) );
        Test.startTest();
            RapWrappers.StreetWrapper res = RapService.searchStreets(params,'');
            System.debug('res '+res);
            System.assert(res == null);
        Test.stopTest();
    }

    @isTest
    static void addVerifyAddresses(){
        Map<String, String> params = new Map<String, String>{
                'hexaviaCode' =>  '',
                'streetName' =>  'RUE ROQUE DE FILLOL',
                'nameComplement' => '',
                'streetNumber' =>  '12',
                'streetExt' =>  '',
                'streetComplement' =>  'Bâtiment N',
                'zipCode' =>  '92800',
                'inseeCode' =>  '92062',
                'cityName' =>  'PUTEAUX',
                'cityComplement' =>  '',
                'country' =>  'FRANCE',
                'language' =>  'FRA'
        };
        Test.setMock(HttpCalloutMock.class, new RapCalloutMock('ADDVERIFY',200) );
        Test.startTest();
            RapWrappers.AdressWrapper res = RapService.addVerifyAddresses(params,'');
            System.assert(res.addaddressResponse.address.size() > 0 );
        Test.stopTest();
    }

    @isTest
    static void addVerifyAddressesKO(){
        Map<String, String> params = new Map<String, String>{
                'hexaviaCode' =>  '',
                'streetName' =>  'RUE ROQUE DE FILLOL',
                'nameComplement' => '',
                'streetNumber' =>  '12',
                'streetExt' =>  '',
                'streetComplement' =>  'Bâtiment B',
                'zipCode' =>  '92800',
                'inseeCode' =>  '92062',
                'cityName' =>  'PUTEAUX',
                'cityComplement' =>  '',
                'country' =>  'FRANCE',
                'language' =>  'FRA'
        };
        Test.setMock(HttpCalloutMock.class, new RapCalloutMock('ADDVERIFY',400) );
        Test.startTest();
            RapWrappers.AdressWrapper res = RapService.addVerifyAddresses(params,'');
            System.assert(res != null );
        Test.stopTest();
    }

    
    @isTest
    static void addNormalizedAddress(){
        Map<String, String> params = new Map<String, String>{
                'hexaviaCode' =>  '',
                'streetName' =>  'RUE ROQUE DE FILLOL',
                'nameComplement' => '',
                'streetNumber' =>  '12',
                'streetExt' =>  '',
                'streetComplement' =>  '',
                'zipCode' =>  '92800',
                'inseeCode' =>  '92062',
                'cityName' =>  'PUTEAUX',
                'cityComplement' =>  '',
                'country' =>  'FRANCE',
                'language' =>  'FRA',
                'qualityCode' => '42'
        };
        Test.setMock(HttpCalloutMock.class, new RapCalloutMock('ADDNORMALIZE',200) );
        Test.startTest();
            RapWrappers.AdressWrapper res = RapService.addNormalizedAddress(params,'');
            System.assert(res.normalizedAddressResponse.address != null );
        Test.stopTest();
    }

    @isTest
    static void addNormalizedAddressKO(){
        Map<String, String> params = new Map<String, String>{
                'hexaviaCode' =>  '',
                'streetName' =>  'RUE ROQUE DE FILLOL',
                'nameComplement' => '',
                'streetNumber' =>  '12',
                'streetExt' =>  '',
                'streetComplement' =>  '',
                'zipCode' =>  '92800',
                'inseeCode' =>  '92062',
                'cityName' =>  'PUTEAUX',
                'cityComplement' =>  '',
                'country' =>  'FRANCE',
                'language' =>  'FRA'
        };
        Test.setMock(HttpCalloutMock.class, new RapCalloutMock('ADDNORMALIZE',400) );
        Test.startTest();
            RapWrappers.AdressWrapper res = RapService.addNormalizedAddress(params,'');
            System.assert(res != null );
        Test.stopTest();
    }

    @IsTest
    static void getStaticResourceByNameTest(){
        Test.startTest();
            StaticResource str = RapService.getStaticResourceByName('Countries');
            System.assert(str != null);
        Test.stopTest();
    }

    @IsTest
    static void getCustomMdtNamesTest(){
        Test.startTest();
            Map<String,String> cstm = RapService.getCustomMdtNames(new List<String>{'RapApiKey','RapEndpoint'});
            System.assert(cstm != null);
        Test.stopTest();
    }
    
    @IsTest
    static void getCustomMdtNameTest(){
        Test.startTest();
            SYNC_MDT001_ParametrageSynchro__mdt cstm = RapService.getCustomMdtName('RapDebugActive');
            System.assert(cstm != null);
        Test.stopTest();
    }

}