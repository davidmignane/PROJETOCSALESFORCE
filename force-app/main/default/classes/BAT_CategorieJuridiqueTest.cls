/**
 * @description       : 
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public with sharing class BAT_CategorieJuridiqueTest {
    
    @testSetup
    static void setup(){
        
        // Create an account
        Account a = TestDataFactory.createAccount();
        a.Siret__c = '32894623100029';
        a.Categorie_juridique__c = NULL;
        a.RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'EntrepriseCollectivite'].id;
        insert a;
        
        // Transco
        Transcodification__c t1 = new Transcodification__c(input1__c = '7355', 
                                                           output1__c = 'Syndicat mixte ouvert', 
                                                           output2__c = 'Public - Collectivité', 
                                                           Type__c = 'CatJuridiquePublicPrive');
        Transcodification__c t2 = new Transcodification__c(input1__c = '2740Z', 
                                                           output1__c = 'Administrations', 
                                                           Type__c = 'NafPmSegmentationGc');
        insert t1;
        insert t2;
    }
    
    @isTest
    static void executeTest(){
        
        Test.startTest();
        BAT_CategorieJuridique b = new BAT_CategorieJuridique();
        Database.executeBatch(b, 10);
        Test.stopTest();
        
        Account a = [SELECT id, Categorie_juridique__c
                     FROM Account
                     WHERE Siret__c = '32894623100029'];
        system.assertEquals('Syndicat mixte ouvert', a.Categorie_juridique__c, 
                            'Categorie juridique shouldve been updated - This is wrong');
    }
}