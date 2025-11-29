/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 09-10-2025
 * @last modified by  : David mignane DIOP 
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   09-10-2025   david.diop.ext@suez.com   Initial Version
**/
@isTest
public class ILI_SCH_Siret_Paiement_Verification_Test {
@isTest
    public static void test_ILI_SCH_Siret_Paiement_Verification() {        
        String cronExpression = '0 0 0 1 1 ? *'; 
        Test.startTest();
            system.schedule('test schedule',cronExpression ,new ILI_SCH_Siret_Paiement_Verification());
        Test.stopTest();
    }
}