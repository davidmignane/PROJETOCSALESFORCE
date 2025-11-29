/**
 * @description       : 
 * @author            : Khalidou I. Sow BA
 * @group             : 
 * @last modified on  : 10-30-2024
 * @last modified by  : Abdourahmane Ndiaye
 * Modifications Log
 * Ver   Date         Author               Modification
 * 1.0   02-09-2023   Khalidou I. Sow BA   Initial Version
**/
public with sharing class DimeloService {
    

    public static List<Task> createTask(String caseId,Date dateEmail, String contactId,String subject) {

        List<Task> taskList = new List<Task>();
        Task newTask = new Task();
        newTask.Status = 'Terminé';
        newTask.WhatId = caseId;
        newTask.Priority = '🔵 Moyenne';   
        newTask.OrigineContact__c = 'Email';
        newTask.DateReception__c = dateEmail;
        newTask.WhoId = contactId;   
        newTask.TypeContact__c = 'Entrant';
        newTask.Subject = subject;
        newTask.DateDeLenvoiDuMail__c = dateEmail;
        
        taskList.add(newTask);

        try {
            insert taskList;
        } catch (DmlException e) {
            System.debug(LoggingLevel.ERROR, ': ' + e.getMessage() );
            System.debug(LoggingLevel.ERROR, ': ' + e.getCause() );
            LogHandlerException.LogException(e,'');
        }
        return taskList;
    }

    public static String getQueueIdByName(String queueName) {
        List<Group> queues = [SELECT Id, Name, DeveloperName FROM Group WHERE Type = 'Queue' AND DeveloperName = :queueName WITH SECURITY_ENFORCED];
        return queues.isEmpty() ? null : queues[0].Id;
    }

    public static List<EmailMessage> createEmailMessageRecord(String caseId,String fromAddress, String subject,String body) {
        EmailMessage curEmailMessage = New EmailMessage(Subject = subject,
                                                        TextBody = body,
                                                        ParentId = caseId,
                                                        FromAddress = fromAddress,
                                                        Incoming = true);

        List<EmailMessage> emails = new List<EmailMessage>{curEmailMessage}; 
        try {
            insert emails;
        } catch (DmlException e) {
            System.debug(LoggingLevel.ERROR, ': ' + e.getMessage() );
            System.debug(LoggingLevel.ERROR, ': ' + e.getCause() );
            LogHandlerException.LogException(e,'');
        }

        return emails;
    }
    public static string getMarqueTranco (String key){
        String output = '';
        try{
            Transcodification__c transco =  [   SELECT input1__c,output1__c  
                                                FROM Transcodification__c 
                                                WHERE Type__c = 'DimeloMarque' AND input1__c = :key 
                                                WITH SECURITY_ENFORCED LIMIT 1 ];
                if (transco != null) {
                output = transco.output1__c;
                System.debug('transco.output1__c '+transco.output1__c);
            }   
            
         } catch (Exception e) {
            System.debug(e.getMessage());
        }
        return output;


    }
    public  static String getRoutingTranco(String key) {
        String output = '';
        System.debug('key '+key);

        try {
            Transcodification__c transco =  [   SELECT input1__c,output1__c 
                                                FROM Transcodification__c 
                                                WHERE Type__c = 'DimeloEmailRouting' AND input1__c = :key 
                                                WITH SECURITY_ENFORCED LIMIT 1 ];

            if (transco != null) {
                output = transco.output1__c;
                System.debug('transco.output1__c '+transco.output1__c);
            }          
        } catch (Exception e) {
            System.debug(e.getMessage());
        }
       return output;
    }
    



}