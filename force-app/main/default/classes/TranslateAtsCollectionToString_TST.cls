/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 02-02-2023
 * @last modified by  : David Mignane Diop
**/
@isTest
public with sharing class TranslateAtsCollectionToString_TST {
    @testSetup 
    static void setup(){
    }
    @isTest
     static void translateOK() {
        List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_ATs> collectionInput =  new List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_ATs>();
        ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_ATs aTSRecord =  new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_ATs(); 
        
        collectionInput.add(aTSRecord);
        TranslateATsCollectionToString.Requests inputs  = new TranslateATsCollectionToString.Requests();
        inputs.inputString = '';
        inputs.ListATs = collectionInput;
        List<TranslateATsCollectionToString.Requests> inputList  = new List<TranslateATsCollectionToString.Requests>();
        inputList.add(inputs);
        Test.startTest();
        TranslateATsCollectionToString.translateADR(inputList);
        Test.stopTest();
    }
}