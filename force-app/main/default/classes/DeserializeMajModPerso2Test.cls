/**
 * @description       : 
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public with sharing class DeserializeMajModPerso2Test {
    
    @isTest
    static void DeserializeOK() {
        
        DeserializeMajModPerso2.Requests inputs = new DeserializeMajModPerso2.Requests();
        ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fabonne_OUT_200_cmRcliMod2 client = 
            new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fabonne_OUT_200_cmRcliMod2(); 
        inputs.responseBodyApex = client;
        
        List<DeserializeMajModPerso2.Requests> inputList = new List<DeserializeMajModPerso2.Requests>();
        inputList.add(inputs);
        
        Test.startTest();
        DeserializeMajModPerso2.DeserializeClient(inputList);
        Test.stopTest();
    }
}