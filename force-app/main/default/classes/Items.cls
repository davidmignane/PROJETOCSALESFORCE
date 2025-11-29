/**
 * @description       : 
 * @author            : siwar ben hamida
 * @group             : 
 * @last modified on  : 18-11-2025
 * @last modified by  : siwar ben hamida
**/

public class Items {
    @AuraEnabled    @InvocableVariable
    public  String  subscriberkey;
    @AuraEnabled    @InvocableVariable
    public  String  jobid;
    @AuraEnabled    @InvocableVariable
    public  String  listid;
    @AuraEnabled    @InvocableVariable
    public  Boolean batchid ;
    @AuraEnabled    @InvocableVariable
    public  String  senddate;
    @AuraEnabled    @InvocableVariable
    public  List<Values>  Values;
  
    public Items(){}
}