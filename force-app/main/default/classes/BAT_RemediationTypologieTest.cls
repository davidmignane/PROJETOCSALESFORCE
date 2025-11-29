/**
 * @description       : 
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public with sharing class BAT_RemediationTypologieTest {
    
    @testSetup
    static void setup(){
        
        // Create an account
        Account a = TestDataFactory.createAccount();
        a.Siret__c = '32894623100029';
        a.Categorie_juridique__c = NULL;
        a.RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'EntrepriseCollectivite'].id;
        insert a;
        
        // Create a typologie 
        TypeDemande__c t = new TypeDemande__c(Name = 'TypoTest', 
                                             NatureDemande__c = 'Demande', 
                                             ReclamationFPEE__c = false, 
                                             Categorie__c = 'Typologies restreintes');
        insert t;
        
        // Create a case
        Case c = TestDataFactory.createCase(a);
        c.Subject = 'DemandeNature';
        c.TypologieDemande__c = t.id;
        insert c;
        
        t.NatureDemande__c = 'Réclamation';
        t.ReclamationFPEE__c = true;
        update t;
    }
    
    @isTest
    static void executeTest(){
        
        Test.startTest();
        BAT_RemediationTypologie b = new BAT_RemediationTypologie();
        Database.executeBatch(b);
        Test.stopTest();
        
        Case c = [SELECT id, Nature__c, ReclamationFPEE__c
                  FROM Case];
        system.assertEquals('Réclamation', c.Nature__c, 
                            'Nature shouldve been updated - This is wrong');
    }
}