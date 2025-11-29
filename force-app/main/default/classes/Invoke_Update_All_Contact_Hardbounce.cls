public with sharing class Invoke_Update_All_Contact_Hardbounce {
    
    private static Boolean isRunning = false;

    @InvocableMethod(label='Marquer Hardbounce')
    public static void updateContacts(List<String> mobilePhones) {
        if (isRunning) return;
        if (mobilePhones == null || mobilePhones.isEmpty()) return;

        isRunning = true;
        try {
            List<Contact> contactsToUpdate = [
                SELECT Id, MobilePhone, StatutNumeroTelephone__c
                FROM Contact
                WHERE MobilePhone IN :mobilePhones
                AND (StatutNumeroTelephone__c != '🔴' OR StatutNumeroTelephone__c = NULL)
            ];

            for (Contact c : contactsToUpdate) {
                c.StatutNumeroTelephone__c = '🔴';
            }

            if (!contactsToUpdate.isEmpty()) {
                update contactsToUpdate;
            }

        } finally {
            isRunning = false;
        }
    }
}