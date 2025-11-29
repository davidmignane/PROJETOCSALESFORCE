/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 11-06-2024
 * @last modified by  : David mignane DIOP 
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   11-06-2024   david.diop.ext@suez.com   Initial Version
**/
@isTest
public with sharing class BAT_DesactivateUsers_Test {
    @testSetup static void setup(){
        User u = TestDataFactory.createAdminUser();
            u.IsActive = true;
        insert u;
    }

    @isTest 
    static void desactivateUsersTest() {
        Map<String, String> profileMap =  new Map<String, String> ();
        profileMap.put('System Administrator','');
        System.Test.startTest();
        BAT_DeactivateUsers bPro = new BAT_DeactivateUsers(1,profileMap);   
        database.executebatch(bPro);
        System.Test.stopTest();
    }
    
}