/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 04-14-2023
 * @last modified by  : David Mignane Diop
**/
@isTest
public with sharing class TestTranslateFactureListeToString{

	@testSetup static void setup(){

		
	}
    @isTest
     static void translateOK() {
        List<Facture> collectionInput =  new List<Facture>();
        Facture aTSRecord =  new Facture('123456','','2349494','test','100','100','','','',''); 
        collectionInput.add(aTSRecord);
        TranslateFactureListeToString.Requests inputs  = new TranslateFactureListeToString.Requests();
        inputs.inputString = '';
        inputs.ListFacture = collectionInput;
        List<TranslateFactureListeToString.Requests> inputList  = new List<TranslateFactureListeToString.Requests>();
        inputList.add(inputs);
        Test.startTest();
        TranslateFactureListeToString.translateADR(inputList);
        Test.stopTest();
    }
}