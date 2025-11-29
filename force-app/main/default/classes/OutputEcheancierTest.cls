/**
 * @description       : 
 * @author            : siwar ben hamida
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public class OutputEcheancierTest {
    
    @isTest
    public static void testOutputEcheancierEF() {
        
        // Créer des enregistrements fictifs pour les tests
        EcheancierMensuCollection echeancierMensu1 = new EcheancierMensuCollection();
        echeancierMensu1.dateEcheance = '10/02/2024';
        echeancierMensu1.montantEcheance = '300';
        
        EcheancierMensuCollection echeancierMensu2 = new EcheancierMensuCollection();
        echeancierMensu2.dateEcheance = '10/02/2024';
        echeancierMensu2.montantEcheance = '700';
        
        OutputEcheancier.Requests request = new OutputEcheancier.Requests();
        request.ListEcheancierMensu = new List<EcheancierMensuCollection>{echeancierMensu1, echeancierMensu2};
            
        Test.startTest();
        List<OutputEcheancier.Results> resultList = OutputEcheancier.OutputEcheancierEF(new List<OutputEcheancier.Requests>{request});
        Test.stopTest();
    }
    @isTest
    public static void testOutputEcheancierEFPaiement() {
        
        // Créer des enregistrements fictifs pour les tests
        EcheancierPaimentCollection echeancierPaiement1 = new EcheancierPaimentCollection();
        echeancierPaiement1.dateEcheance = '10/02/2024';
        echeancierPaiement1.montantEcheance = '500';
        echeancierPaiement1.Type = 'Type1';
        
        EcheancierPaimentCollection echeancierPaiement2 = new EcheancierPaimentCollection();
        echeancierPaiement2.dateEcheance = '10/02/2024';
        echeancierPaiement2.montantEcheance = '1000';
        echeancierPaiement2.Type = null;
        
        OutputEcheancier.Requests request = new OutputEcheancier.Requests();
        request.ListEcheancierPaiement = new List<EcheancierPaimentCollection>{echeancierPaiement1, echeancierPaiement2};
            
        Test.startTest();
        List<OutputEcheancier.Results> resultList = OutputEcheancier.OutputEcheancierEF(new List<OutputEcheancier.Requests>{request});
        Test.stopTest();
    }
}