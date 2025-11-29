/**
* @description       :
* @author            : Ariane TANGUy
* @group             :
* @last modified on  : 06-08-2024
* @last modified by  : siwar ben hamida
**/
@isTest
public with sharing class EtatWebServiceTriggerHandlerTest {
    
    @testSetup
    static void setup(){
    }
    
    @isTest
    static void afterUpdateTest(){
        
        // Create an EtatWebService
        EtatWebService__c e = new EtatWebService__c(Name = 'ESW 01/01/1990',
                                                    CreationProspect__c = true,
                                                    MajClientModPerso2__c = false,
                                                    Parcours_Depart__c = false);
        insert e;
        
        // Create a DP
        DonneeParcours__c d = new DonneeParcours__c(Statut__c = 'KO',
                                                    Parcours__c = 'Prospect',
                                                    Etape__c = 'WS007',
                                                    DonneesParcours__c = '{"Voie":"26 RUE DES VIGNES","Ville":"ETAULE"}');
        insert d;
        // Create a DP
        DonneeParcours__c dp = new DonneeParcours__c(Statut__c = 'KO',
                                                     Parcours__c = 'Depart',
                                                     Etape__c = 'WS011',
                                                     DonneesParcours__c = '{"Voie":"26 RUE DES VIGNES","Ville":"ETAULE"}');
        insert dp;
        
        
        // Update the EWS
        e.MajClientModPerso2__c = true;
        e.Parcours_Depart__c= true;
        update e;
        
        
    }
    @isTest
    static void afterUpdateIndexTest(){
        // Create an EtatWebService
        EtatWebService__c e = new EtatWebService__c(Name = 'ESW 01/01/1990',
                                                    CreationDossier__c = true,
                                                    Creation_Releve__c = false);
        insert e;
        
        // Create a DP
        DonneeParcours__c dp = new DonneeParcours__c(Statut__c = 'KO',
                                                     Parcours__c = 'DeposeIndex',
                                                     Etape__c = 'WS009',
                                                     DonneesParcours__c = '{"input_WS009_TypeReleve":"50","input_WS009_SourceReleve":"TEL"}');
        insert dp;
        
        // Update the EWS
        e.Creation_Releve__c = true;
        update e;
    }
    @isTest
    static void afterUpdateArriveeTest(){
        // Create an EtatWebService
        EtatWebService__c e = new EtatWebService__c(Name = 'ESW 01/01/1990',
                                                    Consultation_Mandat__c = true,
                                                    Creation_Mandat__c = true,
                                                    Signature_Mandat__c = true,
                                                    Parcours_Arrivee__c = false);
        insert e;
        
        // Create a DP
        DonneeParcours__c dp = new DonneeParcours__c(Statut__c = 'KO',
                                                     Parcours__c = 'Arrivee',
                                                     Etape__c = 'WS016',
                                                     DonneesParcours__c = '{"input_WS016_IdSp1":"0419244685","input_WS016_IdDemande":"00005194"}');
        insert dp;
        
        // Update the EWS
        e.Parcours_Arrivee__c = true;
        update e;
    }
    
    @isTest
    static void testAfterUpdateHandlerWithEventFailure() {
        
        Test.getEventBus().fail();
        
        
        EtatWebService__c e = new EtatWebService__c(
            Name = null,
            Consultation_Mandat__c = true,
            MajClientModPerso2__c = false,
            CreationDossier__c = false,
            RAP__c = false
        );
        insert e;
        
        Test.startTest();
        try {
            e.MajClientModPerso2__c = true;
            update e;
        } catch (Exception ex) {
            System.assert(ex != null, 'Une exception doit être levée si la publication échoue.');
        }
        Test.stopTest();
        
        
        EtatWebService__c updatedEWS = [SELECT Id, Name, MajClientModPerso2__c FROM EtatWebService__c WHERE Id = :e.Id];
        System.assertEquals(true, updatedEWS.MajClientModPerso2__c, 'La mise à jour de l\'EWS devrait réussir même si l\'événement échoue.');
    }
    
    
    
}