/**
 * @description       : 
 * @author            : siwar ben hamida
 * @group             : 
 * @last modified on  : 18-11-2025
 * @last modified by  : siwar ben hamida
**/

public class Values {
    @AuraEnabled    @InvocableVariable
    public  String  webviewurl;
    @AuraEnabled    @InvocableVariable
    public  String  emailname;
    @AuraEnabled    @InvocableVariable
    public  String  emailsubject;
    @AuraEnabled    @InvocableVariable
    public  Boolean fromname ;
    @AuraEnabled    @InvocableVariable
    public  String  fromemail;
     @AuraEnabled    @InvocableVariable
    public  String   dynamicemailsubject;
     @AuraEnabled    @InvocableVariable
    public  String   caseid;
     @AuraEnabled    @InvocableVariable
    public  String   ownerid;
     @AuraEnabled    @InvocableVariable
    public  String   casenumber;
  
    public Values(){}
}