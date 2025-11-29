/**
 * @description       : 
 * @author            : siwar ben hamida
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public class EcheancierPaimCollectionTest {
    
    @isTest
    public static void testEcheancierPaimuCollection() {
        
        String montantEcheance = '500.0';
        String dateEcheance = Date.today().addDays(10).format();
        String  type = 'PVLT';
        
        EcheancierPaimentCollection echeancier = new EcheancierPaimentCollection(montantEcheance,dateEcheance,type);
        EcheancierPaimentCollection echeancier2 = new EcheancierPaimentCollection();
    }
}