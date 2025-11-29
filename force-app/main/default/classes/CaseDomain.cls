/**
 * @description       : 
 * @author            : Khalidou I. Sow BA
 * @group             : 
 * @last modified on  : 12-05-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 * Modifications Log
 * Ver   Date         Author               Modification
 * 1.0   02-09-2023   Khalidou I. Sow BA   Initial Version
 * 1.2 27/09/2024 DD 366743  [Gestion de la demande] Création d'un champ "Email client" rollback
 * 12-05-2024 SBH - 380120 - Ajout de la dimelo Roumanie
**/
public with sharing class CaseDomain {
    
    private static final String STATUS_NEW = 'Nouvelle';
    private static final String PRIORITE_MOYENNE = 'Medium';
    private static final String NATURE_DEMANDE = 'Demande';
    private static final String ORIGIN_EMAIL = 'Email';
    
    public static List<Case> createDimeloTypeCase(String objet, String Marque, String destiMailAddress, String contactId, Date dateEmail, String emailContent) {
        
        RecordType caseRT = [select id, name 
                             from RecordType 
                             where SobjectType = 'Case' 
                             and DeveloperName ='Demande' 
                             limit 1];
        
        //Fetching the assignment rules on case
        AssignmentRule AR = new AssignmentRule();
        AR = [select id 
              from AssignmentRule 
              where SobjectType = 'Case' 
              and Active = true 
              limit 1];
        List<Case> cases = new List<Case>();
        
        //Creating the DMLOptions for "Assign using active assignment rules" checkbox
        Database.DMLOptions dmlOpts = new Database.DMLOptions();
        dmlOpts.assignmentRuleHeader.assignmentRuleId= AR.id;
        
        Case newCase = new Case();
        newCase.ssType__c ='';
        newCase.Nature__c = NATURE_DEMANDE;
        newCase.Status = STATUS_NEW;
        newCase.Subject = objet;
        newCase.Origin = ORIGIN_EMAIL;
        newCase.Priority = PRIORITE_MOYENNE ;
        newCase.ContactId = contactId;
        //newCase.OwnerId = ownerId;
        newCase.Marque__c = Marque;
        newCase.EmailSource__c = destiMailAddress;
        System.debug('newCase.EmailSource__c '+newCase.EmailSource__c);
        newCase.DateDeMail__c = dateEmail;
        
        if(emailContent != NULL && emailContent.length() > 32000) {
            newCase.Description = emailContent.substring(0, 32000);
        } else{
            newCase.Description = emailContent;
            
        }
        if (caseRT != null) {
            newCase.RecordTypeId = caseRT.Id;
        }
        
        //Setting the DMLOption on Case instance
        newCase.setOptions(dmlOpts);
        
        cases.add(newCase);
        
        try {
            insert cases;
        } catch (DmlException e) {
            System.debug(LoggingLevel.ERROR, ': ' + e.getMessage() );
            System.debug(LoggingLevel.ERROR, ': ' + e.getCause() );
            LogHandlerException.LogException(e,'');
        }
        
        return cases;
    }
    
     public static List<Case> createDimeloRoumanieCase(String objet, String Marque, String destiMailAddress, String ownerId,String contactId, Date dateEmail, String emailContent) {

        RecordType caseRT = [select id, name 
        from RecordType 
        where SobjectType = 'Case' 
        and DeveloperName ='Demande' 
        limit 1];
         
        List<Case> cases = new List<Case>();
        
        Case newCase = new Case();
        newCase.ssType__c ='';
        newCase.Nature__c = NATURE_DEMANDE;
        newCase.Status = STATUS_NEW;
        newCase.Subject = objet;
        newCase.Origin = ORIGIN_EMAIL;
        newCase.Priority = PRIORITE_MOYENNE ;
        newCase.ContactId = contactId;
        newCase.OwnerId = ownerId;
        newCase.Marque__c = Marque;
        newCase.EmailSource__c = destiMailAddress; // quel est l'email source 
        
        newCase.DateDeMail__c = dateEmail;
        if(emailContent != NULL && emailContent.length() > 32000) {
            newCase.Description = emailContent.substring(0, 32000);
            newCase.CommentaireInterne__c = emailContent.substring(0, 32000); // actuellement dimelo ne prend pas commentaireInterne A voir
        } else{
            newCase.Description = emailContent;
            newCase.CommentaireInterne__c = emailContent; // actuellement dimelo ne prend pas commentaireInterne A voir
        }
        if (caseRT != null) {
            newCase.RecordTypeId = caseRT.Id;
        }
        cases.add(newCase);
        
        try {
            insert cases;
        } catch (DmlException e) {
            System.debug(LoggingLevel.ERROR, ': ' + e.getMessage() );
            System.debug(LoggingLevel.ERROR, ': ' + e.getCause() );
            LogHandlerException.LogException(e,'');
        }
        
        return cases;
    }
}