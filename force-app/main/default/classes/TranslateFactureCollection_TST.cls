/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 03-23-2023
 * @last modified by  : David Mignane Diop
**/
@isTest
public with sharing class TranslateFactureCollection_TST {
    @testSetup 
    static void setup(){
    }
    @isTest
     static void translateOK() {
        List<ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_OUT_200_CMx2dRCLIx2dFACT_output_factures> collectionInput =  new List<ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_OUT_200_CMx2dRCLIx2dFACT_output_factures>();
        ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_OUT_200_CMx2dRCLIx2dFACT_output_factures aTSRecord =  new ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_OUT_200_CMx2dRCLIx2dFACT_output_factures(); 
        collectionInput.add(aTSRecord);
        TranslateFactureCollectionToString.Requests inputs  = new TranslateFactureCollectionToString.Requests();
        inputs.inputString = '';
        inputs.ListFacture = collectionInput;
        List<TranslateFactureCollectionToString.Requests> inputList  = new List<TranslateFactureCollectionToString.Requests>();
        inputList.add(inputs);
        Test.startTest();
        TranslateFactureCollectionToString.translateADR(inputList);
        Test.stopTest();
    }
}