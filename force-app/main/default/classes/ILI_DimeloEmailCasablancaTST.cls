/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 11-04-2025
 * @last modified by  : David mignane DIOP 
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   11-04-2025   david.diop.ext@suez.com   Initial Version
**/
@isTest
public  class ILI_DimeloEmailCasablancaTST {
    @TestSetup
    static void makeData(){
        List<Contact> contacts = TestDataFactory.createContact(1);
        contacts[0].Email = 'test@test.com';
        contacts[0].FirstName = 'TEST';
        contacts[0].LastName = 'TEST';
        contacts[0].Salutation = 'MR.';

        insert contacts;
    
    
    }
   
    
    static testMethod void TestinBoundEmail(){
        User u = [SELECT id from User where Name like 'autoproc.suez%'];
        System.runAs(u){
          String emailContent =  'Bonjour,Mail de transfert'+
                                +' ---------- Message transféré ----------'+
                                +'De : Alexandre Boutin <alexandre.boutin@test.com<mailto:alexandre.boutin@test.com>>'+
                                +'Date : 2023-01-20 09:17:25 +0100\n'+
                                +'Object : SMACC - Test Transfert 4 \n'+
                                +'À : Foration Email Multicanal <formationmulticanal.suez-eau-france@serviceclient.toutsurmoneau.fr<mailto:formationmulticanal.suez-eau-france@serviceclient.toutsurmoneau.fr>>\n\n'+
                                +'Bonjour,+'
                                +'Mail de test+'
                                +'Cordialement,+'
                                +'Alexandre Boutin';

       Messaging.InboundEmail email = new Messaging.InboundEmail() ;
       Messaging.InboundEnvelope envelope = new Messaging.InboundEnvelope();
       
      email.subject = 'Inbound Email';
      email.fromAddress = 'test@suez.com';
      email.plainTextBody = emailContent;

      Messaging.InboundEmail.BinaryAttachment attachment = new Messaging.InboundEmail.BinaryAttachment();
      attachment.body = Blob.valueOf('test');
      email.binaryAttachments = new Messaging.inboundEmail.BinaryAttachment[] { attachment };
      System.Test.startTest();
        DimeloEmailCasablanca.handleInboundEmail(email, envelope);
        System.debug([SELECT Id,className__c,errormessage__c,linenumber__c,methodname__c FROM ErrorLog__c order by createddate desc limit 5]);

        Assert.areEqual(1, [SELECT Id FROM Contact].size(), 'Contact not found');
        Assert.areEqual(1, [SELECT Id FROM Case].size(), 'Case not created');
        Assert.areEqual(1, [SELECT Id FROM EmailMessage].size(), 'EmailMessage not created');

      System.Test.stopTest();
      }
     
   }
    static testMethod void TestinBoundEmailWithoutAttachment(){
       User u = [SELECT id from User where Name like 'autoproc.suez%'];
        System.runAs(u){
    String emailContent =  'Bonjour,Mail de transfert'+
                              +' ---------- Message transféré ----------'+
                              +'De : Alexandre Boutin <alexandre.boutin@test.com<mailto:alexandre.boutin@test.com>>'+
                              +'Date : 2023-01-20 09:17:25 +0100\n'+
                              +'Object : SMACC - Test Transfert 4 \n'+
                              +'À : Formation Email Multicanal <formationmulticanal.suez-eau-france@serviceclient.toutsurmoneau.fr<mailto:formationmulticanal.suez-eau-france@serviceclient.toutsurmoneau.fr>>\n\n'+
                              +'Bonjour,+'
                              +'Mail de test+'
                              +'Cordialement,+'
                              +'Alexandre Boutin';

     Messaging.InboundEmail email = new Messaging.InboundEmail() ;
     Messaging.InboundEnvelope envelope = new Messaging.InboundEnvelope();
    
    email.subject = 'Inbound Email';
    email.fromAddress = 'test@suez.com';
    email.plainTextBody = emailContent;

    System.Test.startTest();
      DimeloEmailCasablanca.handleInboundEmail(email, envelope);
      Assert.areEqual(1, [SELECT Id FROM Contact].size(), 'Contact not found');
      Assert.areEqual(1, [SELECT Id FROM Case].size(), 'Case not created');
      Assert.areEqual(1, [SELECT Id FROM EmailMessage].size(), 'EmailMessage not created');
    System.Test.stopTest();
        }
   
 }

    static testMethod void TestinBoundEmailKO(){
        User u = [SELECT id from User where Name like 'autoproc.suez%'];
        System.runAs(u){
       Messaging.InboundEmail email = new Messaging.InboundEmail() ;
       Messaging.InboundEnvelope envelope = new Messaging.InboundEnvelope();
      
      email.subject = 'Inbound Email';
      email.fromAddress = 'test@suez.com';

      Messaging.InboundEmail.BinaryAttachment attachment = new Messaging.InboundEmail.BinaryAttachment();
      attachment.body = Blob.valueOf('test');
      email.binaryAttachments = new Messaging.inboundEmail.BinaryAttachment[] { attachment };
      System.Test.startTest();
       DimeloEmailCasablanca.handleInboundEmail(email, envelope);
        Assert.areEqual(1, [SELECT Id FROM Case].size(), 'Case not created');
      System.Test.stopTest();
        }
   }
}