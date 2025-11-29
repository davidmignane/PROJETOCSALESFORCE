/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 02-07-2025
 * @last modified by  : David Mignane Diop
**/
@isTest
private class TestTranslateDossierATSListeToString{
    
    @isTest
    static void translateOK() {
        List<ATS> collectionInput =  new List<ATS>();
        ATS aTSRecord =  new ATS('idRap','idPds','typeAt','codeHexavia','dateHeurePrevisionnelleAt','dateHeureFinRdzVs',
                                 'dateHeureDebutRdzVs','codeInsee','idRdzVs','idAt','urlAts','idDossier'); 
        collectionInput.add(aTSRecord);
        TranslateDossierATSListeToString.Requests inputs  = new TranslateDossierATSListeToString.Requests();
        inputs.inputString = '';
        inputs.ListATS = collectionInput;
        List<TranslateDossierATSListeToString.Requests> inputList  = new List<TranslateDossierATSListeToString.Requests>();
        inputList.add(inputs);
        Test.startTest();
        TranslateDossierATSListeToString.translateADR(inputList);
        Test.stopTest();
    }
}