/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 02-02-2023
 * @last modified by  : David Mignane Diop
**/
@isTest
public with sharing class TranslateCompteurCollectionToString_TST {
    @testSetup 
    static void setup(){
    }
    @isTest
     static void translateOK() {
        List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_compteurs> collectionInput =  new List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_compteurs>();
        ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_compteurs aTSRecord =  new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_compteurs(); 
        
        collectionInput.add(aTSRecord);
        TranslateCompteurCollectionToString.Requests inputs  = new TranslateCompteurCollectionToString.Requests();
        inputs.inputString = '';
        inputs.ListCompteur = collectionInput;
        List<TranslateCompteurCollectionToString.Requests> inputList  = new List<TranslateCompteurCollectionToString.Requests>();
        inputList.add(inputs);
        Test.startTest();
        TranslateCompteurCollectionToString.translateADR(inputList);
        Test.stopTest();
    }
}