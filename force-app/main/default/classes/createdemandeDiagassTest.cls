@isTest
public with sharing class createdemandeDiagassTest {
    @testSetup static void setup(){
        TypeDemande__c  typeDemande = new TypeDemande__c();
        typeDemande.DemandeUsager__c = true;
        typeDemande.SousType__c = 'Information';
        typeDemande.SsType__c =  'Abonnement';
        typeDemande.Type__c = 'ARR';
		typeDemande.EntiutFacturationObligatoire__c = false;
        typeDemande.NatureDemande__c = 'Demande';
        typeDemande.PDSObligatoire__c = false;
        typeDemande.ReclamationFPEE__c = false;
        typeDemande.SiteObligatoire__c = false;
        typeDemande.ReferenceExterne__c = 'ABCD';
        typeDemande.Categorie__c = 'Eau';
        typeDemande.Synchro_ODY__c = true;
        insert typeDemande;
        
        Site__c siteRecord = new Site__c(Name='ADRESSE DU SITE', AdresseComplement__c='Complement' , CodePostal__c='64000', MatriculeVoieHexavia__c='123456',NomVoie__c='RUE D ICI', NumVoie__c='5', Pays__c = 'FRA', TypeSite__c= 'MAISON',Ville__c='PAU',ODYSiteID__c='1234567890'  );
        insert siteRecord;
        
        Case caseRecord =  new Case(TypologieDemande__c = typeDemande.Id, Origin = 'Phone', ODYCompteID__c ='1234', Site__c= siteRecord.Id);
        insert caseRecord;
       
    }

    @isTest static void creationDemandeTest() {
        List<String> cases = new List<String>();
        Case caseRecord = [Select Id From Case Limit 1];
		cases.add(caseRecord.Id);
        String body = '{"CM-RCLI-CDOS":{"output": { "idDossier": "string","codeRetour": "0","messageRetour": "string"},"input": {"idActeur": "string","idCompte": "string","utilisateur": "string",\n'+
        '"idActeuraContacter": "string","idSite": "string","typeDossier": "string","origine": "string","codeSysteme": "string","etat": "string",\n'+
        '"methodeContact": "string","commentaire": "string","caracteristique": [{"valeurCaracteristique": "string","typeCaracteristique": "string"}]}}}';
        System.Test.startTest();
        SendAckMock mck = new SendAckMock(200, 'OK', body);
        System.Test.setMock(HttpCalloutMock.class, mck);
		createDemandeDiagass.getInputsValue(cases);
        System.Test.stopTest();
    }

}