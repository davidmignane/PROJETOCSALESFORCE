public with sharing class Bat_UpdateHardbounce_Email_SMS implements Database.Batchable<SObject>, Database.Stateful, Database.AllowsCallouts {

    // EXECUTION : 
    // Bat_UpdateHardbounce_Email_SMS b = new Bat_UpdateHardbounce_Email_SMS();
    // Database.executeBatch(b, 200);
    public Bat_UpdateHardbounce_Email_SMS() {}

    public Database.QueryLocator start(Database.BatchableContext bc) {
        String query = 
            'SELECT Id, Email, MobilePhone, MC_hardbounce__c, MC_Code_erreur_SMS__c ' +
            'FROM Contact ' +
            'WHERE MC_hardbounce__c = true '; 
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<Contact> contacts) {
        Set<String> emails = new Set<String>();
       
        for (Contact c : contacts) {
            if (c.Email != null) emails.add(c.Email);
        }

        List<Contact> relatedContacts = [
            SELECT Id, Email, MobilePhone, ILI_StatutEmail__c , StatutNumeroTelephone__c, 
                   MC_hardbounce__c, MC_Code_erreur_SMS__c
            FROM Contact
            WHERE (Email IN :emails) 
        ];

        List<Contact> contactsToUpdate = new List<Contact>();

        for (Contact c : relatedContacts) {
            Boolean updated = false;

            
            if (emails.contains(c.Email)) {
                c.MC_hardbounce__c = true;
                updated = true;
            }


            if (updated) contactsToUpdate.add(c);
        }

        if (!contactsToUpdate.isEmpty()) {
            update contactsToUpdate;
        }
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('##### BATCH DONE EXECUTING #####');
    }
}