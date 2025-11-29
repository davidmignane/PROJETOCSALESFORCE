/**
 * @description       : Classe utilitaire pour générer les données de test utilisées dans les classes de test du module Facturation.
 * @author            : Amal Jridi
 * @group             : Portail Pro
 * @last modified on  : 16-09-2025
 * @last modified by  : Amal Jridi
 */
public class PPRO_TestDataFactory {

    // Crée un Account de test
    public static Account createTestAccount() {
        Account acc = new Account(
            Name = 'TEST, SFDC',
            Statut_SIRET__c = 'Siretisé',
            SIRET__c = '18003506500135',
            CodeNAF__c = '8430C'
        );
        insert acc;
        return acc;
    }

    // Crée un Contact lié à un Account
    public static Contact createContact(Account a) {
        Contact c = new Contact(
            FirstName = 'JOHN',
            LastName = 'TEST CONTACT',
            Email = 'testcontact@salesforce.com',
            AccountId = a.Id
            ,Salutation = 'Mr.'

        );
        insert c;
        return c;
    }

    // Crée un Site de test
    public static Site__c createTestSite() {
        Site__c site = new Site__c(
            Name = 'Test Site',
            MatriculeCompteurActif__c = 'MAT123'
        );
        insert site;
        return site;
    }

    // Crée une Entité de Facturation liée à un Account
    public static EntiteFacturation__c createEntiteFacturation(Id accountId) {
        Account acc = [SELECT Id, SIRET__c FROM Account WHERE Id = :accountId];
        EntiteFacturation__c ef = new EntiteFacturation__c(
            Name = 'TEST, SFDC',
            Mail__c = 'test@ef.com',
            ODYCompteID__c = 'ODY12345',
            CodeNAF__c = '6201Z',
            Pays__c = 'France',
            CompteClient__c = accountId,
            SIRET__c = acc.SIRET__c
        );
        insert ef;
        return ef;
    }

    // Crée une Entité de Facturation avec nom et ODY ID
    public static EntiteFacturation__c createTestEntiteFacturationWithName(Id accountId, String name, String odyId) {
        EntiteFacturation__c ef = new EntiteFacturation__c(
            Name = name,
            ODYCompteID__c = odyId,
            CompteClient__c = accountId
        );
        insert ef;
        return ef;
    }

    // Crée un Asset lié à EF, Site et Account
    public static Asset createTestAsset(Id efId, Id siteId, Id accountId) {
        Asset asset = new Asset(
            Name = 'Test Asset',
            EntiteFacturation__c = efId,
            Site__c = siteId,
            StatutService__c = 'Actif',
            ODYCompteID__c = 'ODY123',
            AccountId = accountId
        );
        insert asset;
        return asset;
    }
}