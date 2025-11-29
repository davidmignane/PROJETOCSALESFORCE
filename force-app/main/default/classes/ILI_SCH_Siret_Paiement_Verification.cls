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
public with sharing class ILI_SCH_Siret_Paiement_Verification implements Schedulable{
 public void execute(SchedulableContext sc){
        Database.executeBatch(new ILI_Batch_Siret_Paiement_Verification(), 10);
    }
}