/**
 * @description       : 
 * @author            : Siwar ben hamdia
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
public class Bat_RD_EmailTSMEcompte implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{	
    
      public Map<Id, String> contactIdToNewEmail;
    
      public Database.querylocator start(Database.BatchableContext bc){
        
      
        String query = 'SELECT ContactId, OldValue, NewValue, CreatedBy.Name '+
                       'FROM ContactHistory '+ 
                       'where field = \'Email\' and CreatedBy.Name like \'%APIM%\' and Contact.Email = null and CreatedDate >2025-06-23T11:37:35.686+02:00';


        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<ContactHistory> ContHisList){
        
            Map<Id, String> contactIdToNewEmail = new Map<Id, String>();

        for (ContactHistory ch : ContHisList) {
            if (ch.ContactId != null && ch.NewValue != null) {
                contactIdToNewEmail.put(ch.ContactId, (String)ch.NewValue);
            }
        }

        // Récupérer les contacts à mettre à jour
        List<Contact> contactsToUpdate = [SELECT Id, Email FROM Contact WHERE Id IN :contactIdToNewEmail.keySet()];

        for (Contact c : contactsToUpdate) {
            c.Email = contactIdToNewEmail.get(c.Id);
        }

        if (!contactsToUpdate.isEmpty()) {
            update contactsToUpdate;
        }
    }

    public void finish(Database.BatchableContext bc) {
        
    }
}