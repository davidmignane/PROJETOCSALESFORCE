/**
 * @description       : 
 * @author            : Maissa Seck
 * @group             : 
 * @last modified on  : 04-05-2023
 * @last modified by  : Maissa Seck
**/
@isTest
public class creationDossierEvt_TRG_Test {
    @isTest static void test1() {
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
        
        Case Demande = new Case(
            Status='Nouvelle',
            TypologieDemande__c = typeDemande.Id,
            Origin='Email'
        );
        insert Demande;
        // ajout d'un evenement creationDossierEvent__e
        creationDossierEvent__e Dossier = new creationDossierEvent__e(
            dossierId__c='Evt_TRG_Test',
            recordId__c=Demande.Id
        );
        
        System.Test.startTest();
        // publication :
        Database.SaveResult sr = EventBus.publish(Dossier);
        System.Test.stopTest();
        System.assertEquals(true, sr.isSuccess());
        // Vérif
        List<Case> cases = [SELECT Id FROM Case where OdyDossierId__c = 'Evt_TRG_Test'];
        System.assertEquals(1, cases.size());
    }
}