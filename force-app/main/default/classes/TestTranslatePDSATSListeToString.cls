/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 05-19-2023
 * @last modified by  : David Mignane Diop
**/
@isTest
private class TestTranslatePDSATSListeToString{
    
    @isTest
    static void translateOK() {
        List<ATSCollectionPDS> collectionInput =  new List<ATSCollectionPDS>();
        ATSCollectionPDS aTSRecord =  new ATSCollectionPDS('typeAT','horodateCreationAT','consigne','horodateRDVfin','ATrequalifiee',
                                                           'horodateRealisation','horodateRDVdebut','urlG2','etatAT','typeAction','commentaire',
                                                           'idAT','urlAts', 'idPds', TRUE, TRUE); 
        
        collectionInput.add(aTSRecord);
        TranslatePDSATSListeToString.Requests inputs  = new TranslatePDSATSListeToString.Requests();
        inputs.inputString = '';
        inputs.ListATS = collectionInput;
        List<TranslatePDSATSListeToString.Requests> inputList  = new List<TranslatePDSATSListeToString.Requests>();
        inputList.add(inputs);
        Test.startTest();
        TranslatePDSATSListeToString.translateADR(inputList);
        Test.stopTest();
    }
}