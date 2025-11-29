/**
 * @description       : 
 * @author            : Khalidou Sow BA
 * @group             : 
 * @last modified on  : 10-30-2024
 * @last modified by  : Khalidou Sow BA
**/
@isTest public with sharing class RapCallouts_Test {

    @IsTest
    static void doCallOutTest(){
        List<String> metadataTypesNames = new List<String>{'RapApiKey','RapEndpoint'} ;
        Map<String, String> rap_api = new Map<String, String>();
        List<SYNC_MDT001_ParametrageSynchro__mdt> mdt = [   SELECT QualifiedApiName,Valeur__c 
                                                            FROM SYNC_MDT001_ParametrageSynchro__mdt 
                                                            WHERE QualifiedApiName 
                                                            IN :metadataTypesNames ];

        for (SYNC_MDT001_ParametrageSynchro__mdt meta : mdt) {
            rap_api.put(meta.QualifiedApiName,String.valueOf(meta.Valeur__c));
        }
        

        String endpoint = rap_api.get('RapEndpoint') +'/addresses/addVerifyAdress?hexaviaCode=1751453&streetName=&NameCompelement=&streetNumber=&streetExt=&streetComplement=&zipCode=92800&inseeCode=&cityName=PUTEAUX&cityComplement=&country=FRANCE&language=FRA';
        Map<String, String> headers = new Map<String, String>{'KeyId' => rap_api.get('RapApiKey') };
        Map<String, String> body = new Map<String, String>{'test' => 'test' };

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, new RapCalloutMock('',200) );
            HttpResponse response =   RapCallouts.doCallOut(endpoint, 'POST',body,headers,'');
            System.assertEquals(response.getStatusCode(), 200);
            System.assertNotEquals(response.getBody(), null);
        Test.stopTest();
        
    }

    @IsTest
    static void doCallOutTestKO(){
        List<String> metadataTypesNames = new List<String>{'RapApiKey','RapEndpoint'} ;
        Map<String, String> rap_api = new Map<String, String>();
        List<SYNC_MDT001_ParametrageSynchro__mdt> mdt = [   SELECT QualifiedApiName,Valeur__c 
                                                            FROM SYNC_MDT001_ParametrageSynchro__mdt 
                                                            WHERE QualifiedApiName 
                                                            IN :metadataTypesNames ];

        for (SYNC_MDT001_ParametrageSynchro__mdt meta : mdt) {
            rap_api.put(meta.QualifiedApiName,String.valueOf(meta.Valeur__c));
        }

        String endpoint = rap_api.get('RapEndpoint') +'/addresses/addVerifyAdress?hexaviaCode=1751453&streetName=&NameCompelement=&streetNumber=&streetExt=&streetComplement=&zipCode=92800&inseeCode=&cityName=PUTEAUX&cityComplement=&country=FRANCE&language=FRA';
        Map<String, String> headers = new Map<String, String>{'KeyId' => rap_api.get('RapApiKey') };
        Map<String, String> body = new Map<String, String>{'test' => 'test' };

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, new RapCalloutMock('',400) );
            HttpResponse response =   RapCallouts.doCallOut(endpoint, 'POST',body,headers,'');
            System.assertEquals(response.getStatusCode(), 400);
            System.assert([SELECT Id FROM WebServiceLogs__c].size() > 0);
        Test.stopTest();
        
    }
}