/**
 * @description       : LWC controller class
 * @author            : Imen JAOUADI
 * @group             : 
 * @last modified on  : 06-09-2024
 * @last modified by  : Imen JAOUADI
 **/
@isTest public with sharing class CommunicationIncidentAle_Controller_Test {
    
    
    @TestSetup
    static void setup(){
        //Can't setup data since we can't insert custom metadata records
    }

    @IsTest
    static void getCommunicationIncidents_Test(){
        Test.startTest();
        
        Map<String,Object> res= CommunicationIncidentAlert_Controller.getCommunicationIncidents();
        MDT002_CommunicationIncident__mdt[] incidentsList =  [  SELECT Message__c, Start_Date__c,End_Date__c FROM MDT002_CommunicationIncident__mdt WHERE Start_Date__c <= TODAY And End_Date__c>TODAY];
       
        System.assertNotEquals(incidentsList.isEmpty(), res.get('showAlert'));

        Test.stopTest();
    }
}