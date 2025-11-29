public with sharing class Bat_UpdateHardbounce_MobilePhone implements Database.Batchable<SObject>, Database.Stateful, Database.AllowsCallouts {

    // EXECUTION : 
    // Bat_UpdateHardbounce_MobilePhone b = new Bat_UpdateHardbounce_MobilePhone();
    // Database.executeBatch(b, 200);
    public Bat_UpdateHardbounce_MobilePhone() {}

    public Database.QueryLocator start(Database.BatchableContext bc) {
        String query = 
            'SELECT Id, Email, MobilePhone, MC_hardbounce__c, MC_Code_erreur_SMS__c ' +
            'FROM Contact ' +
            'WHERE MC_Code_erreur_SMS__c IN (\'2502\', \'4504\', \'4505\')';
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<Contact> contacts) {
        
        Set<String> phones = new Set<String>();
        Map<String, String> phoneToErrorCode = new Map<String, String>();

       
        for (Contact c : contacts) {
           if (c.MobilePhone != null) {
                phones.add(c.MobilePhone);
                if (c.MC_Code_erreur_SMS__c != null) {
                    phoneToErrorCode.put(c.MobilePhone, c.MC_Code_erreur_SMS__c);
                }
            }
        }

       
        List<Contact> relatedContacts = [
            SELECT Id, Email, MobilePhone, ILI_StatutEmail__c, StatutNumeroTelephone__c, 
                   MC_hardbounce__c, MC_Code_erreur_SMS__c
            FROM Contact
            WHERE ( MobilePhone IN :phones)
        ];

        List<Contact> contactsToUpdate = new List<Contact>();

        for (Contact c : relatedContacts) {
            Boolean updated = false;  
            if (phones.contains(c.MobilePhone)) {
                c.StatutNumeroTelephone__c = '🔴';
                if (phoneToErrorCode.containsKey(c.MobilePhone)) {
                    c.MC_Code_erreur_SMS__c = phoneToErrorCode.get(c.MobilePhone);
                }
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