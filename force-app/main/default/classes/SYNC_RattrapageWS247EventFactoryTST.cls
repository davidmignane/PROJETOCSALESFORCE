/**
 * @description       :
 * @author            : david.diop.ext@suez.com
 * @group             :
 * @last modified on  : 09-05-2025
 * @last modified by  : David mignane DIOP
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   09-05-2025   david.diop.ext@suez.com   Initial Version
 **/
@isTest
public with sharing class SYNC_RattrapageWS247EventFactoryTST {
    @isTest
    static  void testExecutePublishEvent() {
        System.Test.startTest();
            SYNC_RattrapageWS247EventFactory eventFactory = new SYNC_RattrapageWS247EventFactory();
                eventFactory.execute(null);
        System.Test.stopTest();
    }
}