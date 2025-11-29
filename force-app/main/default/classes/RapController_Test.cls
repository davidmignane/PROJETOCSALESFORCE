/**
 * @description       : 
 * @author            : Khalidou I. Sow BA
 * @group             : 
 * @last modified on  : 12-13-2024
 * @last modified by  :  Amara DIABATE
 * Modifications Log
 * Ver   Date         Author               Modification
 * 1.0   02-06-2023   Khalidou I. Sow BA   Initial Version
 * 1.1   27-10-2023   Amara DIABATE        Update add callout Addnormalized in flow
 * 02/09/2025 - DD - 385579 - Améliorer la robustesse du batch de rattrapage
**/
@isTest public with sharing class RapController_Test {
private static final String USERNAME = 'suezrcdadminuser@suez.com.env';
    @TestSetup
    static void makeData(){
        User execUser = ILI_Cls001_Factoty_TST.createUser ('System Administrator', new Map<String, Object>{'userName'=>USERNAME});
      
        insert execUser;
        PermissionSet ps = new PermissionSet();
        String[] permissionBypass = new String[]{
            'PS_Demande_Bypass_VR','PS_EF_ByPass_VR','PS_Interlocuteur_Bypass_VR',
            'PS_Compte_Bypass_VR','PS_Flow_Compte','PS_Flow_Demande','PS_Global_FullAccess',
            'PS_Flow_EF','PS_Flow_Interlocuteur','PS_InterlocuteurPrincipal_ByPass_Flow'};
        PermissionSetAssignment[] permissionSets = ILI_Cls001_Factoty_TST.getPermissionSetAssignement(execUser.Id,permissionBypass);
        insert permissionSets;
        System.runAs(execUser){
        List<Account> accs = TestDataFactory.createAccount(1);
        insert accs;
        
        List<EntiteFacturation__c> entiteFact = TestDataFactory.entiteFacts(1);
        entiteFact[0].CompteClient__c = accs[0].Id;
        insert entiteFact;
        }
    }

    @IsTest
    static void getEntiteAdressesTest(){
         User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        EntiteFacturation__c ent = [Select id from EntiteFacturation__c limit 1];
        Test.startTest();
            List<EntiteFacturation__c>  entites = RapController.getEntiteAdresses(ent.Id);
            System.assertNotEquals(null, entites);
        Test.stopTest();
        }
    }

    @IsTest
    static void getAccountAdressesTest(){
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Account ent = [Select id from Account limit 1];
        Test.startTest();
            List<Account>  accounts = RapController.getAccountAdresses(ent.Id);
            System.assertNotEquals(0, accounts.size());
        Test.stopTest();   
        }
    }

    @isTest
    static void getCitiesTest(){
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Test.setMock(HttpCalloutMock.class, new RapCalloutMock('CITY',200) );
        Test.startTest();
            String res = RapController.getCities('12500','',false);
            System.debug('res '+res);
            System.assertNotEquals(null, res);
        Test.stopTest();
        }
    }

    @isTest
    static void getCitiesTestKO(){
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Test.setMock(HttpCalloutMock.class, new RapCalloutMock('CITY',400) );
        Test.startTest();
            String res = RapController.getCities('12500','',false);
            System.debug('res '+res);
            System.assertEquals('null', res);
        Test.stopTest();
        }
    }

    @isTest
    static void getStreetTest(){
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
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
        Test.setMock(HttpCalloutMock.class, new RapCalloutMock('STREET',200) );
        Test.startTest();
            String res = RapController.getStreets(params,'','','','',false);
            System.debug('res '+res);
            System.assertNotEquals(null, res);
        Test.stopTest();
        }
    }

    @isTest
    static void getStreetTestKO(){
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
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
            String res = RapController.getStreets(params,'','','','',false);
            System.assertEquals('null', res);
        Test.stopTest();
        }
    }

    @isTest
    static void addVerifyTest(){
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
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
        Test.setMock(HttpCalloutMock.class, new RapCalloutMock('ADDVERIFY',200) );
        Test.startTest();
            Map<String, Object> res = RapController.addVerifyAddress(params,'');
            System.debug('res '+res);
            System.assertNotEquals(null, res);
        Test.stopTest();
        }
    }

    @isTest
    static void addVerifyTestKO(){
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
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
        Test.setMock(HttpCalloutMock.class, new RapCalloutMock('ADDVERIFY',400) );
        Test.startTest();
            Map<String, Object> res= RapController.addVerifyAddress(params,'');
            System.assertEquals('null', res.get('response'));
        Test.stopTest();
        }
    }

    @isTest
    static void addNormalizeTest(){
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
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
        Test.setMock(HttpCalloutMock.class, new RapCalloutMock('ADDNORMALIZE',200) );
        Test.startTest();
            Map<String, Object> res = RapController.addNormalizedAddress(params,'');
            System.debug('res '+res);
            System.assertNotEquals(null, res);
        Test.stopTest();
        }
    }

    @isTest
    static void addNormalizeTestKO(){
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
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
            Map<String, Object> res = RapController.addNormalizedAddress(params,'');
            System.debug('res '+res);
            System.assertEquals('null', res.get('response'));
        Test.stopTest();
        }
    }

    @isTest
    static void updateEntiteTest(){
        List<EntiteFacturation__c> entites = [select id from EntiteFacturation__c];
        User u = TestDataFactory.createAdminUser();
            u.alias = 'admBatEF';
            insert u;
         List<String> psStringList = new List<String>{'PS_FLOW_AFTERSAVE_CUST_TRIG013_AU_EntiteFacturation', 'PS_Flow_EF'};
         List<PermissionSetAssignment> psToInsert = new List<PermissionSetAssignment>();
     for(String s : psStringList){
         id psId = [SELECT id FROM PermissionSet WHERE Name =: s].id;
         psToInsert.add(new PermissionSetAssignment(PermissionSetId = psId, 
                                                    AssigneeId = u.id));
     }
     insert psToInsert;
        system.runAs(u){
        Test.startTest();
            Map<String,Object> res = RapController.updateEntiteFacturation(entites);
            System.assertNotEquals(null, res);
        Test.stopTest();
        }
    }
    @isTest
    static void updateEntiteTestKO(){
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        List<EntiteFacturation__c> entites = [select id from EntiteFacturation__c];
        //invalid picklist value
        entites[0].Statut_de_l_occupant__c = 'test';
        Test.startTest();
            Map<String,Object> res = RapController.updateEntiteFacturation(entites);
            System.assertEquals(res.get('error'), true);
        Test.stopTest();
        }
    }

    @isTest
    static void getCountryListTest(){
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        List<EntiteFacturation__c> entites = [select id from EntiteFacturation__c];
        Test.startTest();
            String res = RapController.getCountryList();
            System.assertNotEquals(null, res);
        Test.stopTest();
        }
    }

    @isTest
    static void isDebugModeTest(){
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Test.startTest();
            Boolean res = RapController.isDebugMode();
            System.assert(res != null);
        Test.stopTest();
        }
    }

    // ADIA
    @isTest
    static void CalloutFlowaddNormalizeTest() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        RapController.FlowRequest inputRequest = new RapController.FlowRequest(); 
        inputRequest.hexaviaCode = '1751401';
        inputRequest.nameComplement = 'RACCORDEMENT EGOUT DEPARTEMENTAL';
        inputRequest.streetName =  'RUE ROQUE DE FILLOL';
        inputRequest.streetNumber = 12;
        inputRequest.streetComplement = '152'; 
        inputRequest.zipCode =  '92800';
        inputRequest.inseeCode =  '92062';
        inputRequest.cityName = 'PUTEAUX';
        inputRequest.country = 'FRANCE';

        List<RapController.FlowRequest> inputRequestList = new List<RapController.FlowRequest>(); 
        inputRequestList.add(inputRequest);

        Test.setMock(HttpCalloutMock.class, new RapCalloutMock('ADDNORMALIZE',200) );
        Test.startTest();
            List<RapController.AddNormalizedAddressResult> responseWrapper= new List<RapController.AddNormalizedAddressResult>();
            responseWrapper = RapController.PostaddNormalizedAddress(inputRequestList);
            System.debug('res '+responseWrapper);
            System.assertNotEquals(null, responseWrapper);
        Test.stopTest();
        }
    }

    @isTest
    static void CalloutFlowaddNormalizeTestKO(){
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        RapController.FlowRequest inputRequest = new RapController.FlowRequest(); 
        inputRequest.streetName =  'RUE ROQUE DE FILLOL';
        inputRequest.streetNumber = 12;
        inputRequest.zipCode =  '92800';
        inputRequest.inseeCode =  '92062';
        inputRequest.cityName = 'PUTEAUX';
        inputRequest.country = 'FRANCE';

        List<RapController.FlowRequest> inputRequestList = new List<RapController.FlowRequest>(); 
        inputRequestList.add(inputRequest);

        Test.setMock(HttpCalloutMock.class, new RapCalloutMock('ADDNORMALIZE',400) );
        Test.startTest();
            List<RapController.AddNormalizedAddressResult> responseWrapper= new List<RapController.AddNormalizedAddressResult>();
            responseWrapper = RapController.PostaddNormalizedAddress(inputRequestList);
            System.debug('res '+responseWrapper);
            System.assert(responseWrapper != null);
        Test.stopTest();
        }
    }

}