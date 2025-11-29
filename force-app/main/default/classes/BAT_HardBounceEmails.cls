/**
 * @description       :  
 * @author            : Imen JAOUADI
 * @group             : 
 * @last modified on  : 09/01/2025
 * @last modified by  : Imen JAOUADI
**/
public without sharing class BAT_HardBounceEmails implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{

    public List<String> csvData = new List<String>();
    public Set<String> emails;

    public BAT_HardBounceEmails() {
        
        StaticResource resource = [SELECT Body FROM StaticResource WHERE Name = 'EmailListCSV_Hardbounce' LIMIT 1];
        Blob csvBlob = resource.Body;
        String csvContent = csvBlob.toString();
        Set<String> emailSet = new Set<String>();
        for (String line : csvContent.split('\n')) {
            String email = line.trim();
            if (!String.isEmpty(email)) {
                emailSet.add(email);
            }
        }
        emails= emailSet;
        String header='Email;object_type;Id_ILLIADE;Id_Odyssee;Nom_Compte;Classe_Client_Compte;Adresse_Compte;'+
        'Adresse_facturation_EF;SIRET_comptePM;Civilite_ComptePP;Nom_Prenom_Interlocuteur;EF_inscrit_a_l_agence_en_ligne';
        csvData.add(header);

    }



    public Iterable<SObject> start(Database.BatchableContext BC) {

        List<Contact> contacts = [SELECT Id, Email,ODY_Acteur_ID__c,Account.Name,Account.ClasseClient__c,Account.ShippingCity,Account.ShippingStreet,Account.ShippingCountry,Account.ShippingPostalCode,Account.SIRET__c,Account.Civilite__c, Name,Account.RecordType.DeveloperName,Account.Id FROM Contact WHERE Email IN :emails];
        List<Account> accounts = [SELECT Id, Email__c,ODY_Acteur_ID__c,Name,ClasseClient__c,ShippingCity,ShippingStreet,ShippingCountry,ShippingPostalCode,SIRET__c,Civilite__c,RecordType.DeveloperName  FROM Account WHERE Email__c IN :emails];
        List<EntiteFacturation__c> efRecords = [SELECT Id, Mail__c,ODYCompteID__c,CompteClient__r.Name,CompteClient__r.ClasseClient__c,AdresseEntiteFacturation__c,CompteClient__r.SIRET__c,CompteClient__r.Civilite__c,InscritWeb__c,CompteClient__r.RecordType.DeveloperName  FROM EntiteFacturation__c WHERE Mail__c IN :emails];

        System.debug('start contacts SIZE: ' + contacts.size());
        System.debug('start accounts SIZE: ' + accounts.size());
        System.debug('start efRecords SIZE: ' + efRecords.size());

        List<SObject> combinedResults = new List<SObject>();
        combinedResults.addAll(contacts);
        combinedResults.addAll(accounts);
        combinedResults.addAll(efRecords);
        return combinedResults;

        
    }


    public void execute(Database.BatchableContext bc, List<SObject> scope){

        System.debug('execute scope size: ' + scope.size());

        String csvRow;
        for (SObject record : scope) {
            if (record instanceof Contact) {
                Contact contact = (Contact) record;
                if(contact.Account.RecordType.DeveloperName=='EntrepriseCollectivite'){
                    contact.Account.Civilite__c=null;
                }else if(contact.Account.RecordType.DeveloperName=='Foyer'){
                    contact.Account.SIRET__c=null;
                }
                List<EntiteFacturation__c> con_ef=[Select InscritWeb__c,CompteClient__c from EntiteFacturation__c where CompteClient__c=:contact.Account.Id And InscritWeb__c='O' Limit 2];
                String inscrit='';
                if(con_ef.size() >0){
                    inscrit='O';
                }

                csvRow=contact.Email+ ';'+'Interlocuteur' + ';'+ contact.Id+ ';'+ contact.ODY_Acteur_ID__c
                + ';'+ contact.Account.Name+ ';'+ contact.Account.ClasseClient__c+ ';'+ contact.Account.ShippingStreet +' '+contact.Account.ShippingCity+','+contact.Account.ShippingPostalCode+' '+contact.Account.ShippingCountry
                + ';'+''+ ';'+ contact.Account.SIRET__c + ';'+ contact.Account.Civilite__c+ ';'+ contact.Name+ ';'+inscrit; 

                csvData.add(csvRow );
            } else if (record instanceof Account) {
                Account account = (Account) record;
                if(account.RecordType.DeveloperName=='EntrepriseCollectivite'){
                    account.Civilite__c=null;
                }else if(account.RecordType.DeveloperName=='Foyer'){
                    account.SIRET__c=null;
                }
                List<EntiteFacturation__c> acc_ef=[Select InscritWeb__c,CompteClient__c from EntiteFacturation__c where CompteClient__c=:account.Id And InscritWeb__c='O' Limit 2];
                String inscrit='';
                if(acc_ef.size() >0){
                    inscrit='O';
                }
                csvRow=account.Email__c+ ';'+'Compte' + ';'+ account.Id+ ';'+ account.ODY_Acteur_ID__c 
                + ';'+ account.Name+ ';'+ account.ClasseClient__c+ ';'+ account.ShippingStreet +' '+account.ShippingCity+','+account.ShippingPostalCode+' '+account.ShippingCountry
                + ';'+''+ ';'+ account.SIRET__c + ';'+ account.Civilite__c+ ';'+ ''+ ';'+inscrit; 

                csvData.add(csvRow );
            } else if (record instanceof EntiteFacturation__c) {
                EntiteFacturation__c efRecord = (EntiteFacturation__c) record;
                if(efRecord.CompteClient__r.RecordType.DeveloperName=='EntrepriseCollectivite'){
                    efRecord.CompteClient__r.Civilite__c=null;
                }else if(efRecord.CompteClient__r.RecordType.DeveloperName=='Foyer'){
                    efRecord.CompteClient__r.SIRET__c=null;
                }
                csvRow=efRecord.Mail__c+ ';'+'Entite Facturation' + ';'+ efRecord.Id+ ';'+ efRecord.ODYCompteID__c 
                + ';'+ efRecord.CompteClient__r.Name+ ';'+ efRecord.CompteClient__r.ClasseClient__c+ ';'+ ''
                + ';'+efRecord.AdresseEntiteFacturation__c+ ';'+ efRecord.CompteClient__r.SIRET__c 
                + ';'+ efRecord.CompteClient__r.Civilite__c+
                ';'+ ''+ ';'+efRecord.InscritWeb__c; 

                csvData.add(csvRow );
            }
        }
        System.debug('execute end, csvData SIZE: ' + csvData.size());
    }
    
    public void finish(Database.BatchableContext bc){

        System.debug('finish csvData: ' + csvData);
        System.debug('finish csvData SIZE: ' + csvData.size());

        System.debug('finish emails: ' + emails);
        System.debug('finish emails SIZE: ' + emails.size());

        String csvContent = String.join(csvData, '\n');
        ContentVersion file = new ContentVersion();
        file.Title = 'HardBounceEmails_Processing_' + DateTime.now().format('yyyy-MM-dd_HH-mm-ss') + '.csv';
        file.PathOnClient = file.Title;
        file.VersionData = Blob.valueOf(csvContent);
        insert file;

    }
}