/**
 * @description       : 
 * @author            : siwar ben hamida
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public class EcheancierMensuCollectionTest {
    
    @isTest
    public static void testEcheancierMensuCollection() {
        
        String montantEcheance = '500.0';
        String dateEcheance = Date.today().addDays(10).format();
        
        EcheancierMensuCollection echeancier = new EcheancierMensuCollection(montantEcheance, dateEcheance);
        EcheancierMensuCollection echeancier2 = new EcheancierMensuCollection();
    }
}