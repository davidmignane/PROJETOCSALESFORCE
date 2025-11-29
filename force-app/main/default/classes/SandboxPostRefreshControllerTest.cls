/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 11-06-2024
 * @last modified by  : David mignane DIOP 
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   09-30-2024   david.diop.ext@suez.com   Initial Version
**/
@isTest
public with sharing class SandboxPostRefreshControllerTest {
    @testVisible 
    static ParametragePostRefresh__mdt remoteSiteSetting { 
        get {
            if(remoteSiteSetting == null){
                remoteSiteSetting = [SELECT id, SandboxName__c
                                     FROM ParametragePostRefresh__mdt 
                                     LIMIT 1]; 
            }  
            return remoteSiteSetting;
        } set; 
    }
    
    @isTest
    static void updateRemoteSiteSettingTest() {
        
        // Call the updateRemoteSiteSetting() function
        Test.startTest();
        SandboxPostRefreshController.updateRemoteSiteSetting(remoteSiteSetting.SandboxName__c);
        Test.stopTest();
    }

    @testVisible 
    static ParametragePostRefresh__mdt namedCredential { 
        get {
            if(namedCredential == null){
                namedCredential = [SELECT id, SandboxName__c
                                  FROM ParametragePostRefresh__mdt 
                                  LIMIT 1]; 
            }  
            return namedCredential;
        } set; 
    }

    @isTest
    static void updateNamedCredentialTest() {
        Test.startTest();
        SandboxPostRefreshController.updateNamedCredential(namedCredential.SandboxName__c);
        Test.stopTest();
    }
    @testVisible 
    static ParametragePostRefresh__mdt customMetadata { 
        get {
            if(customMetadata == null){
                customMetadata = [SELECT id, SandboxName__c
                                  FROM ParametragePostRefresh__mdt 
                                  LIMIT 1]; 
            }  
            return customMetadata;
        } set; 
    }

    @isTest
    static void updateCustomMetadataTest() {
        Test.startTest();
        SandboxPostRefreshController.updateCustomMetadata(customMetadata.SandboxName__c);
        Test.stopTest();
    }

    @testVisible 
    static ParametragePostRefresh__mdt CustomField { 
        get {
            if(CustomField == null){
                CustomField = [SELECT id, SandboxName__c
                                  FROM ParametragePostRefresh__mdt 
                                  LIMIT 1]; 
            }  
            return CustomField;
        } set; 
    }

    @isTest
    static void updateCustomFieldTest() {
        Test.startTest();
            SandboxPostRefreshController.updateCustomField(CustomField.SandboxName__c);
        Test.stopTest();
    }

    @testVisible 
    static ParametragePostRefresh__mdt userToDesactive { 
        get {
            if(userToDesactive == null){
                userToDesactive = [SELECT id,SandboxName__c
                                  FROM ParametragePostRefresh__mdt 
                                  LIMIT 1]; 
            }  
            return userToDesactive;
        } set; }

    @isTest
    static void DesactiveUserTest() {
        
        // Create a user
        User u = TestDataFactory.createAdminUser();
        u.profileId = [SELECT id FROM Profile WHERE Name = 'Agent'].id;
        insert u;
        
        Test.startTest();
        SandboxPostRefreshController.desactiveUsers(userToDesactive.SandboxName__c);
        Test.stopTest();
    }
    @isTest
    static void runApexClassTest() {
        Test.startTest();
        SandboxPostRefreshController handler = new SandboxPostRefreshController();
        handler.runPostRefreshAction(CustomField.SandboxName__c);
        Test.stopTest();
    }

    @isTest
    static void deleteUserOdigoIdentifiantTest(){
        Test.startTest();
        SandboxPostRefreshController.deleteUserOdigoIdentifiant();
        Test.stopTest();
    }

    @isTest
    static void majOdigoConfigurationTest(){
        Test.startTest();
        OdigoCti__Conf__c odigo = new OdigoCti__Conf__c();
        odigo.Name = 'Conf_Odigo';
        insert odigo;
        SandboxPostRefreshController.majOdigoConfiguration();
        Test.stopTest();
    }
}