/**
 * @description       : LWC controller class
 * @author            : Imen JAOUADI
 * @group             : 
 * @last modified on  : 06-09-2024
 * @last modified by  : Imen JAOUADI
 **/
public with sharing class CommunicationIncidentAlert_Controller {
    
    @AuraEnabled(cacheable=true)
    public static  Map<String,Object>  getCommunicationIncidents() {

        MDT002_CommunicationIncident__mdt[] incidentsList =  [ 
            SELECT Message__c, Start_Date__c,End_Date__c
            FROM MDT002_CommunicationIncident__mdt 
            WHERE Start_Date__c <= TODAY And End_Date__c>TODAY];

        //response map
        Map<String,Object> response = new Map<String,Object>();
        response.put('showAlert',(Boolean)false);
        if(incidentsList.isEmpty()){
            return response;
        }else{
            response.put('showAlert',(Boolean)true);
            response.put('alert',(String) incidentsList[0].Message__c );
            return response;
        }
    }

    
}