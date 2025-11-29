/**
 * @description       : 
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public with sharing class BAT_SiretisationTest {
    
    @testSetup
    static void setup(){
        
        // Create two accounts
        List<Account> accList = TestDataFactory.createAccount(2);
        accList[1].ODY_Acteur_ID__c = '0123456789';
        insert accList;
        
        // AccountId ClasseClient
        String s = 'AccountId,ClasseClient\n';
        s += accList[0].id + ',ADM';
        String name = 'AccIdClasseClient';
        ContentVersion accIdClasseClient = new ContentVersion();
        accIdClasseClient.Title = name; 
        accIdClasseClient.PathOnClient = name + '.csv';
        accIdClasseClient.VersionData = Blob.valueOf(s);
        insert accIdClasseClient;
        
        // AccountId ClasseClient
        s = 'IdCompteODY,Siret\n';
        s += accList[1].ODY_Acteur_ID__c +  ',42053460400012';
        name = 'IdCompteODYSiret';
        ContentVersion idCompteODYSiret = new ContentVersion();
        idCompteODYSiret.Title = name; 
        idCompteODYSiret.PathOnClient = name + '.csv';
        idCompteODYSiret.VersionData = Blob.valueOf(s);
        insert idCompteODYSiret;
        
        // Transco
        Transcodification__c t = new Transcodification__c(input1__c = '8110Z', 
                                                          output2__c = 'N_Activités combinées de soutien lié aux bâtiments', 
                                                          Type__c = 'SegmentationCodeNaf');
        insert t;
    }
    
    @isTest
    static void executeTest(){
        
        Bat_Siretisation b = new Bat_Siretisation();
        Database.executeBatch(b, 10);
    }
}