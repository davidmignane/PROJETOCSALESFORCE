/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 02-03-2023
 * @last modified by  : David Mignane Diop
**/
@isTest
public with sharing class TranslateRelevesCollection_TST {
    @testSetup 
    static void setup(){
    }
    @isTest
     static void translateOK() {
        List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves> collectionInput =  new List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves>();
        ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves aTSRecord =  new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves(); 
        aTSRecord.horodateReleve = '02-24-2023 13:15:30';
        collectionInput.add(aTSRecord);
        TranslateRelevesCollectionToString.Requests inputs  = new TranslateRelevesCollectionToString.Requests();
        inputs.inputString = '';
        inputs.ListCompteur = collectionInput;
        List<TranslateRelevesCollectionToString.Requests> inputList  = new List<TranslateRelevesCollectionToString.Requests>();
        inputList.add(inputs);
        Test.startTest();
        TranslateRelevesCollectionToString.translateADR(inputList);
        Test.stopTest();
    }
}