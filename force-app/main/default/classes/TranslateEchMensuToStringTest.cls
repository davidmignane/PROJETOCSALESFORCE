/**
 * @description       : 
 * @author            : siwar ben hamida
 * @group             : 
 * @last modified on  : 02-26-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@isTest
public class TranslateEchMensuToStringTest {
    
    @isTest
    public static void testTranslateEchMensuCollection() {
        
        EcheancierMensuCollection echeancierMensu1 = new EcheancierMensuCollection();
        echeancierMensu1.dateEcheance = '10/02/2024';
        echeancierMensu1.montantEcheance = '300';
        
        EcheancierMensuCollection echeancierMensu2 = new EcheancierMensuCollection();
        echeancierMensu2.dateEcheance = '10/02/2024';
        echeancierMensu2.montantEcheance = '700';
        
        TranslateEchMensuToString.Requests request = new TranslateEchMensuToString.Requests();
        request.EcheancierMensu = new List<EcheancierMensuCollection>{echeancierMensu1, echeancierMensu2};
        Test.startTest();
        List<TranslateEchMensuToString.Results> resultList = TranslateEchMensuToString.TranslateEchMensuCollection(
            new List<TranslateEchMensuToString.Requests>{request}
        );
        Test.stopTest();
    }
}