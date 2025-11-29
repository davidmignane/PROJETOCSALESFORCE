/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 02-03-2023
 * @last modified by  : David Mignane Diop
**/
@isTest
public with sharing class TranslateDossierATSCollection_TST {
    @testSetup 
    static void setup(){
    }
    @isTest
     static void translateOK() {
        List<ExternalService.EXTSRV008SicDemande_POSTx20x2fdemande_OUT_200_cmRcliSdc_output_objets_dossiers_ats> collectionInput =  new List<ExternalService.EXTSRV008SicDemande_POSTx20x2fdemande_OUT_200_cmRcliSdc_output_objets_dossiers_ats>();
        ExternalService.EXTSRV008SicDemande_POSTx20x2fdemande_OUT_200_cmRcliSdc_output_objets_dossiers_ats aTSRecord =  new ExternalService.EXTSRV008SicDemande_POSTx20x2fdemande_OUT_200_cmRcliSdc_output_objets_dossiers_ats(); 
        
        collectionInput.add(aTSRecord);
        TranslateDossierATSCollectionToString.Requests inputs  = new TranslateDossierATSCollectionToString.Requests();
        inputs.inputString = '';
        inputs.ListFacture = collectionInput;
        List<TranslateDossierATSCollectionToString.Requests> inputList  = new List<TranslateDossierATSCollectionToString.Requests>();
        inputList.add(inputs);
        Test.startTest();
        TranslateDossierATSCollectionToString.translateADR(inputList);
        Test.stopTest();
    }
}