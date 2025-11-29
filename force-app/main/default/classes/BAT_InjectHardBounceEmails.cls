/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 22-05-2025
 * @last modified by  : Imen JAOUADI 
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   02-05-2025   david.diop.ext@suez.com   Initial Version
 * 2.0   22-05-2025   imen.jaouadi.ext@suez.com   correction for bug 380969
**/
public with sharing class BAT_InjectHardBounceEmails implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts {
    public List<RecordData> records = new List<RecordData>();
    public List<String> csvDataContact = new List<String>();
    public List<String> csvDataAccount = new List<String>();
    public List<String> csvDataEntiteFacturation = new List<String>();
    public Map<string,string> mapContacts = new Map<string,string>();
    public Map<string,string> mapAccounts = new Map<string,string>();
    public Map<string,string> mapEntiteFacts = new Map<string,string>();

    public BAT_InjectHardBounceEmails() {
        StaticResource resource = [SELECT Body FROM StaticResource WHERE Name = 'EmailListCSV_HardbounceInject' LIMIT 1];
        Blob csvBlob = resource.Body;
        String csvContent = csvBlob.toString();
        List<String> lines = csvContent.split('\n');
        for(Integer i=1;i<lines.size();i++){
            List<String> values = lines[i].split(';');
            if(values.size() == 3){
                records.add(new RecordData(values[0].trim(),values[1].trim(),values[2].trim()));
            }
        }
        String header='object_type;Id_ILLIADE;Email;Statut;Message';
        csvDataContact.add(header);
        csvDataAccount.add(header);
        csvDataEntiteFacturation.add(header);
    }
    public class RecordData{
        public string Id;
        public string objectType;
        public string Email;
        public RecordData(String objectType,string Id,string Email ){
            this.objectType = objectType;
            this.Id = Id;
            this.Email = Email;
        }
    }
    public Iterable<SObject> start(Database.BatchableContext BC) {
        List<SObject> combinedResults = new List<SObject>();
        List<String> contactIds = new List<String>();
        List<String> accountIds = new List<String>();
        List<String> entiteFactIds = new List<String>();
        for(RecordData record : records){
           if(record.objectType == 'Interlocuteur'){
            contactIds.add(record.Id);
            mapContacts.put(record.Id,record.Email);
            } 
            else if(record.objectType == 'Compte'){
                accountIds.add(record.Id);
                mapAccounts.put(record.Id,record.Email);
            } 
            else if(record.objectType == 'Entite Facturation'){
                entiteFactIds.add(record.Id);
                mapEntiteFacts.put(record.Id,record.Email);
            }
        }
        List<Contact> contacts = [SELECT Id, Email FROM Contact WHERE Id IN :contactIds];
        List<Account> accounts = [SELECT Id, Email__c FROM Account WHERE Id IN :accountIds];
        List<EntiteFacturation__c> efRecords = [SELECT Id, Mail__c FROM EntiteFacturation__c WHERE Id IN :entiteFactIds];

        combinedResults.addAll(contacts);
        combinedResults.addAll(accounts);
        combinedResults.addAll(efRecords);
        return combinedResults;
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope){
        String csvRow;
        List<Contact> contactToUpdate = new List<Contact>();
        List<Account> accountsToUpdate = new List<Account>();
        List<EntiteFacturation__c> efToUpdate = new List<EntiteFacturation__c>();
        String status = '';
        String message = '';
        String messageMajOk = 'mise à jour éffectuée';
        String messageMajKo = 'erreur de format de mail';
        String messageko = 'Adresse mail déjà renseignée';

        try{
            for (SObject record : scope) {                
                if (record instanceof Contact) {
                    Contact contact = (Contact) record;
                    
                    if(contact.Email != null){
                        status = 'KO';
                        message = messageko;
                    }else if(checkEmail(mapContacts.get(contact.Id))){
                        contact.Email = mapContacts.get(contact.Id);
                        contactToUpdate.add(contact);
                        status = 'OK';
                        message = messageMajOk;
                    }else{
                        status = 'KO';
                        message = messageMajKo;
                    }
                    csvRow='Interlocuteur' + ';'+ contact.Id+ ';'+ mapContacts.get(contact.Id)+ ';'+ status+';'+message;
                    csvDataContact.add(csvRow);
                }

                if (record instanceof Account) {
                    Account account = (Account) record;
                    if(account.Email__c != null){
                        status = 'KO';
                        message = messageko;
                    }else if(checkEmail(mapAccounts.get(account.Id))){
                        account.Email__c = mapAccounts.get(account.Id);
                        accountsToUpdate.add(account);
                        status = 'OK';
                        message = messageMajOk;
                    }else{
                        status = 'KO';
                        message = messageMajKo;
                    }
                    csvRow='Account' + ';'+ account.Id+ ';'+ account.Email__c+ ';'+ status+';'+message;
                    csvDataAccount.add(csvRow);
                }

                if (record instanceof EntiteFacturation__c) {
                    EntiteFacturation__c ef = (EntiteFacturation__c) record;
                    if(ef.Mail__c != null){
                        status = 'KO';
                        message = messageko;
                    }else if(checkEmail(mapEntiteFacts.get(ef.Id))){
                        ef.Mail__c = mapEntiteFacts.get(ef.Id);
                        efToUpdate.add(ef);
                        status = 'OK';
                        message = messageMajOk;
                    }else{
                        status = 'KO';
                        message = messageMajKo;
                    }
                    csvRow='EntiteFacturation' + ';'+ ef.Id + ';'+ ef.Mail__c + ';' + status + ';' + message;
                    csvDataEntiteFacturation.add(csvRow);
                }
            }

            if(efToUpdate.size() > 0){
                update efToUpdate;
            }
            if(accountsToUpdate.size() > 0){
                update accountsToUpdate;
            }
            if(contactToUpdate.size() > 0){
                update contactToUpdate;
            }

        }catch(Exception e){
            System.debug('Error cought is execute method: ' + e.getMessage());
        }
    }

    public void finish(Database.BatchableContext bc){

        try{
            if(csvDataContact.size() > 1) {
                String csvContent = String.join(csvDataContact, '\n');
                ContentVersion file = new ContentVersion();
                file.Title = 'HardBounceEmails_Inject_Interlocuteur' + DateTime.now().format('yyyy-MM-dd_HH-mm-ss') + '.csv';
                file.PathOnClient = file.Title;
                file.VersionData = Blob.valueOf(csvContent);
                insert file;
            }
            if(csvDataAccount.size() > 1) {
                String csvContent = String.join(csvDataAccount, '\n');
                ContentVersion file = new ContentVersion();
                file.Title = 'HardBounceEmails_Inject_Compte' + DateTime.now().format('yyyy-MM-dd_HH-mm-ss') + '.csv';
                file.PathOnClient = file.Title;
                file.VersionData = Blob.valueOf(csvContent);
                insert file;
            }
            if(csvDataEntiteFacturation.size() > 1) {
                String csvContent = String.join(csvDataEntiteFacturation, '\n');
                ContentVersion file = new ContentVersion();
                file.Title = 'HardBounceEmails_Inject_EntiteFacturation' + DateTime.now().format('yyyy-MM-dd_HH-mm-ss') + '.csv';
                file.PathOnClient = file.Title;
                file.VersionData = Blob.valueOf(csvContent);
                insert file;
            }
        }catch(Exception e){
            System.debug('Error cought is finish method: ' + e.getMessage());
        }
    }


    public boolean checkEmail(string email){
        if(email == null || email == ''){
            return false;
        }else if(email.length() > 80){
            return false;
        }
        else {
            String regex = '^[a-zA-Z0-9]+(?:\\.[a-zA-Z0-9]+)*@[a-zA-Z0-9]+(?:\\.[a-zA-Z0-9]+)*\\.[a-zA-Z]{2,4}$';
            Pattern emailPattern = Pattern.compile(regex);
            return emailPattern.matcher(email).matches();
        }
    }
}