/**
 * @description       : 
 * @author            : Imen JAOUADI
 * @group             : 
 * @last modified on  : 03-31-2025
 * @last modified by  :  
**/
public with sharing class BAT_HardbounceEmail_Partie2 implements Database.Batchable<sObject>, Database.Stateful {

    public class RecordToDelete {
        public String objectType;
        public String id;
        public RecordToDelete(String objectType, String id) {
            this.objectType = objectType;
            this.id = id;
        }
    }

    List<RecordToDelete> targets = new List<RecordToDelete>();
    List<String> errorLog = new List<String>();

    public BAT_HardbounceEmail_Partie2() {
        StaticResource resource = [SELECT Body FROM StaticResource WHERE Name = 'HardbounceEmailsPurge' LIMIT 1]; 
        Blob csvBlob = resource.Body;
        String csvContent = csvBlob.toString();
        List<String> lines = csvContent.split('\n');

        for (Integer i = 1; i < lines.size(); i++) { 
            List<String> columns = lines[i].split(';');
            if (columns.size() > 2) {
                String objectType = columns[1].trim();
                String recordId = columns[2].trim();
                if (!String.isBlank(objectType) && !String.isBlank(recordId)) {
                    targets.add(new RecordToDelete(objectType, recordId));
                }
            }
        }

        errorLog.add('SalesforceId;ObjectType;ErrorMessage');
    }

    public BAT_HardbounceEmail_Partie2(String testingCsvContent) {
        List<String> lines = testingCsvContent.split('\n');

        for (Integer i = 1; i < lines.size(); i++) { 
            List<String> columns = lines[i].split(';');
            if (columns.size() > 2) {
                String objectType = columns[1].trim();
                String recordId = columns[2].trim();
                if (!String.isBlank(objectType) && !String.isBlank(recordId)) {
                    targets.add(new RecordToDelete(objectType, recordId));
                }
            }
        }

        errorLog.add('SalesforceId;ObjectType;ErrorMessage');
    }

    public Iterable<sObject> start(Database.BatchableContext BC) {
        List<sObject> result = new List<sObject>();
        List<Id> contactIds = new List<Id>();
        List<Id> accountIds = new List<Id>();
        List<Id> efIds = new List<Id>();

        for (RecordToDelete entry : targets) {
            if (entry.objectType == 'Interlocuteur') contactIds.add(entry.id);
            else if (entry.objectType == 'Compte') accountIds.add(entry.id);
            else if (entry.objectType == 'Entite Facturation') efIds.add(entry.id);
        }

        result.addAll([SELECT Id, Email FROM Contact WHERE Id IN :contactIds]);
        result.addAll([SELECT Id, Email__c FROM Account WHERE Id IN :accountIds]);
        result.addAll([SELECT Id, Mail__c FROM EntiteFacturation__c WHERE Id IN :efIds]);

        return result;
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        List<SObject> recordsToUpdate = new List<SObject>();
        Map<Id, String> typeMap = new Map<Id, String>();
        for (RecordToDelete entry : targets) {
            typeMap.put(entry.id, entry.objectType);
        }

        for (SObject record : scope) {
            if (record instanceof Contact) {
                Contact c = (Contact)record;
                if (!String.isBlank(c.Email)) {
                    c.Email = null;
                    recordsToUpdate.add(c);
                }
            } else if (record instanceof Account) {
                Account a = (Account)record;
                if (!String.isBlank(a.Email__c)) {
                    a.Email__c = null;
                    recordsToUpdate.add(a);
                }
            } else if (record instanceof EntiteFacturation__c) {
                EntiteFacturation__c ef = (EntiteFacturation__c)record;
                if (!String.isBlank(ef.Mail__c)) {
                    ef.Mail__c = null;
                    recordsToUpdate.add(ef);
                }
            }
        }

        if (!recordsToUpdate.isEmpty()) {
            Database.SaveResult[] results = Database.update(recordsToUpdate, false); // False = collect errors
            for (Integer i = 0; i < results.size(); i++) {
                if (!results[i].isSuccess()) {
                    SObject failedRecord = recordsToUpdate[i];
                    String id = (String)failedRecord.get('Id');
                    String type = typeMap.get(id);
                    String message = results[i].getErrors()[0].getMessage();
                    errorLog.add(id + ';' + type + ';' + message);
                }
            }
        }
    }

    public void finish(Database.BatchableContext bc) {
        if (errorLog.size() > 1) {
            String csvContent = String.join(errorLog, '\n');
            ContentVersion file = new ContentVersion();
            file.Title = 'HardbounceEmailPurgeErrors_' + DateTime.now().format('yyyy-MM-dd_HH-mm-ss') + '.csv';
            file.PathOnClient = file.Title;
            file.VersionData = Blob.valueOf(csvContent);
            insert file;
        }
    }
}