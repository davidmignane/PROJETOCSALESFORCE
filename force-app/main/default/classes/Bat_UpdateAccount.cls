/**
 * @description       : 
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 23/12/24
 * @last modified by  : Imen JAOUADI
**/
public without sharing class Bat_UpdateAccount implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    
    // EXECUTION : 
    // Bat_UpdateAccount b = new Bat_UpdateAccount();
    // Database.executeBatch(b);
    
    private List<String> csvData = new List<String>();

    public Database.querylocator start(Database.BatchableContext bc){
        
        String listAccount = 'SELECT Id,VerificationSiretisation__c, Statut_SIRET__c,ClasseClient__c, Copropriete__c  FROM Account WHERE RecordType.DeveloperName = \'EntrepriseCollectivite\' and Statut_SIRET__c =null';
        return Database.getQueryLocator(listAccount);
    }

    public void execute(Database.BatchableContext bc, List<Account> accountList){

        for (Account acc : accountList) {
            

            if ( acc.VerificationSiretisation__c == 'oui' &&  acc.ClasseClient__c != 'PART' && !acc.Copropriete__c  ) {
                acc.Statut_SIRET__c= 'Siretisé';
            } 
            else if ( acc.ClasseClient__c == 'SYNDIC' && acc.Copropriete__c ) {
                acc.Statut_SIRET__c= '';
            }
            else if (acc.ClasseClient__c == 'CLIPAS' && acc.Statut_SIRET__c != 'Siretisé') {
                acc.Statut_SIRET__c= '';
            } else if (
                acc.ClasseClient__c != 'PART' && !acc.Copropriete__c && String.isBlank(acc.Statut_SIRET__c) &&  acc.VerificationSiretisation__c != 'oui') {
                acc.Statut_SIRET__c= 'A siretiser';
            } else {
                acc.Statut_SIRET__c= '';
            }
            
            csvData.add(acc.Id + ',' + acc.Statut_SIRET__c );
        }
        update accountList;
    }
    
    public void finish(Database.BatchableContext bc){
        csvData.add(0, 'Id,Statut_SIRET__c');
        String csvContent = String.join(csvData, '\n');
        ContentVersion file = new ContentVersion();
        file.Title = 'UpdatedAccounts_Status_Siret' + DateTime.now().format('yyyyMMddHHmmss') + '.csv';
        file.PathOnClient = file.Title;
        file.VersionData = Blob.valueOf(csvContent);
        insert file;

    }
}