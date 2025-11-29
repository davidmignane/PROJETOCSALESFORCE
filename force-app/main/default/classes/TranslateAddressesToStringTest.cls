/**
 * @description       : 
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public with sharing class TranslateAddressesToStringTest {
    
    @isTest
    static void translateOK() {
        
        TranslateAddressesToString.Requests inputs = new TranslateAddressesToString.Requests();
        inputs.inputString = '';
        ExternalService.EXTSRV010RAP_GetAddresses_OUT_200_addresses addressRecord = new ExternalService.EXTSRV010RAP_GetAddresses_OUT_200_addresses(); 
        inputs.Addresses = addressRecord;
        
        List<TranslateAddressesToString.Requests> inputList = new List<TranslateAddressesToString.Requests>();
        inputList.add(inputs);
        
        Test.startTest();
        TranslateAddressesToString.translateAddCollection(inputList);
        Test.stopTest();
    }
}