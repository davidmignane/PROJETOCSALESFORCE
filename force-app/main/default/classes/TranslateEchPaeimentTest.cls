/**
 * @description       : 
 * @author            : siwar ben hamida
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public class TranslateEchPaeimentTest {

    @isTest
    public static void testTranslateEchPaiementCollection() {
        
        EcheancierPaimentCollection echeancierPaiement1 = new EcheancierPaimentCollection();
        echeancierPaiement1.dateEcheance = '10/02/2024';
        echeancierPaiement1.montantEcheance = '500';
        echeancierPaiement1.Type = 'Type1';

        EcheancierPaimentCollection echeancierPaiement2 = new EcheancierPaimentCollection();
        echeancierPaiement2.dateEcheance = '10/02/2024';
        echeancierPaiement2.montantEcheance = '1000';
        echeancierPaiement2.Type = null;


      
        TranslateEchPaiementToString.Requests request = new TranslateEchPaiementToString.Requests();
        request.echeancierPaiment = new List<EcheancierPaimentCollection>{echeancierPaiement1 , echeancierPaiement2};

        
        Test.startTest();
        List<TranslateEchPaiementToString.Results> resultList = TranslateEchPaiementToString.TranslateEchPaiementCollection(
            new List<TranslateEchPaiementToString.Requests>{request}
        );
        Test.stopTest();

       
    }


}