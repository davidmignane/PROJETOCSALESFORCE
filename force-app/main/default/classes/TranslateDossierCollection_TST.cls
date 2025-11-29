/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 02-03-2023
 * @last modified by  : David Mignane Diop
**/
@isTest
public with sharing class TranslateDossierCollection_TST {
    @testSetup 
    static void setup(){
    }
    @isTest
     static void translateOK() {
        List<Dossier> collectionInput =  new List<Dossier>();
        Dossier aTSRecord =  new Dossier(); 
        collectionInput.add(aTSRecord);
        TranslateDossierCollectionToString.Requests inputs  = new TranslateDossierCollectionToString.Requests();
        inputs.inputString = '';
        inputs.ListDossiers = collectionInput;
        List<TranslateDossierCollectionToString.Requests> inputList  = new List<TranslateDossierCollectionToString.Requests>();
        inputList.add(inputs);
        Test.startTest();
        TranslateDossierCollectionToString.translateADR(inputList);
        Test.stopTest();
    }
}