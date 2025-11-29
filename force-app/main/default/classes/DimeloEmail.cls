/**
 * @description       : 
 * @author            : Khalidou I. Sow BA
 * @group             : 
 * @last modified on  : 11-12-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 * Modifications Log
 * Ver   Date         Author               Modification
 * 1.0   02-09-2023   Khalidou I. Sow BA   Initial Version
 * 1.2 27/09/2024 DD 366743  [Gestion de la demande] Création d'un champ "Email client" rollback
**/
global with sharing class DimeloEmail implements Messaging.InboundEmailHandler{

    global static Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {

        Messaging.InboundEmailResult result = new Messaging.InboundEmailresult();
        Savepoint savepoint = Database.setSavepoint();
        
        String emailContent = email.plainTextBody;
        String mailAddress= getMailPart(emailContent,'De : ', 'Date');
        String destiMailAddress= getMailPart(emailContent,'À :','\n\n');
        String subject = emailContent?.trim().substringBetween('Object :', 'À') != null ? emailContent?.trim().substringBetween('Object :', 'À') : email.subject;                   
        String[] emailDateInfo = new List<String>();
        List<Case> createdCase = new List<Case>() ;  
         
        try {
            //GET QUEUE ID
            String queueName = DimeloService.getRoutingTranco(destiMailAddress);
            String Marque = DimeloService.getMarqueTranco(destiMailAddress);
            List<Contact> contacts = ContactSelector.findContactByEmail(mailAddress); 
            if (emailContent != null) {
                emailDateInfo = emailContent.substringBetween('Date :', 'Object')?.trim().split(' ');
            }
            Date emailDate = emailDateInfo?.size() > 0 ? Date.valueOf(emailDateInfo[0]) : Date.today();
            String queueId =  DimeloService.getQueueIdByName(queueName);
            createdCase  =  CaseDomain.createDimeloTypeCase(   
                                                            subject, 
                                                            Marque != null  ? Marque : '' ,
                                                            destiMailAddress,
                                                            /*queueId != null  ? queueId : UserInfo.getUserId() ,*/ 
                                                            contacts.size() == 1 ? contacts[0].Id : null ,
                                                            emailDate,
                                                            emailContent
                                                            );
            System.debug('createdCase '+createdCase);
            if (createdCase.size() > 0) {
                alertOnCaseCreated(createdCase[0]);
                saveAttachments(email.binaryAttachments, createdCase[0].Id);
                List<Task>  createdTask     =   DimeloService.createTask(
                                                                        createdCase[0].Id, 
                                                                        emailDate, 
                                                                        contacts.size() == 1 ? contacts[0].Id : null,
                                                                        subject
                                                                        );               
            }
        } catch (Exception e) {
            Database.rollback(savepoint);
            LogHandlerException.LogException(e,'');
        }finally{

            List<EmailMessage>  emailMessages   =   DimeloService.createEmailMessageRecord(
                                                                                            createdCase.size() == 1 ? createdCase[0]?.Id : null, 
                                                                                            mailAddress,
                                                                                            subject, 
                                                                                            emailContent
                                                                                        );
        }
        


        return result;
    }

    private static String getMailPart(String emailContent, String startBlock, String endBlock) {
        String emailPart;
        String email;
        
        try {
            Integer startIdx = emailContent.indexOf(startBlock);
            Integer endIdx = emailContent.indexOf(endBlock, startIdx + startBlock.length());
            
            if (startIdx >= 0 && endIdx >= 0) {
                emailPart = emailContent.substring(startIdx + startBlock.length(), endIdx);
            }
            
            if (emailPart != null) {
                emailPart = emailPart.replaceAll('[\\n\\r\\s]+', '');
                
                Pattern emailPattern = Pattern.compile('[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}');
                Matcher emailMatcher = emailPattern.matcher(emailPart);
                if (emailMatcher.find()) {
                    email = emailMatcher.group(0);
                }
            }
        } catch (Exception e) {
            LogHandlerException.LogException(e,'');
        }
        
        return email;
    }

    private static void saveAttachments(List<Messaging.InboundEmail.BinaryAttachment> attachments, String linkedEntityId){
        if (attachments != null && attachments.size() > 0) {
            List<ContentVersion> contentVersions = new List<ContentVersion>();
            for (Messaging.InboundEmail.BinaryAttachment binAttachment : attachments) {
                ContentVersion contentVersionObj = new ContentVersion();
                contentVersionObj.title = binAttachment.fileName;
                contentVersionObj.VersionData = binAttachment.body;
                contentVersionObj.PathOnClient = '/'+ binAttachment.fileName;
                contentVersions.add(contentVersionObj);
            }
            insert contentVersions;
    
            List<ContentDocumentLink> contentDocumentLinks = new List<ContentDocumentLink>();
            contentVersions = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id IN :contentVersions WITH SECURITY_ENFORCED];
            for(ContentVersion contentVersion : contentVersions){
                ContentDocumentLink contentDocumentLink = new ContentDocumentLink();
                contentDocumentLink.ContentDocumentId = contentVersion.ContentDocumentId;
                contentDocumentLink.LinkedEntityId = linkedEntityId;
                contentDocumentLink.ShareType = 'I';
                contentDocumentLinks.add(contentDocumentLink);
            }
            insert contentDocumentLinks;
        }
    }

    private static void alertOnCaseCreated(Sobject tagetObject){
        CustomNotificationType notificationType = [ SELECT Id, DeveloperName 
                                                    FROM CustomNotificationType 
                                                    WHERE DeveloperName='Bell_Alert' WITH SECURITY_ENFORCED];

        Messaging.CustomNotification notification = new Messaging.CustomNotification();
        notification.setTitle('Nouvelle Demande');
        notification.setBody('Vous avez une nouvelle demande de Dimelo.');
        notification.setNotificationTypeId(notificationType.Id);
        notification.setTargetId(tagetObject.Id);

        Set<String> addresses = new Set<String>();
        addresses.add(String.valueOf(tagetObject.get('OwnerId')));

        try {
            notification.send(addresses);
        }
        catch (Exception e) {
            System.debug('Problem sending notification: ' + e.getMessage());
        }
    }
    
}