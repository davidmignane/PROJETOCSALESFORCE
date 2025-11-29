/**
 * @description       : 
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public with sharing class TranslateATsToStringTest {
    
    @isTest
    static void translateOK() {
        
        TranslateATsToString.Requests inputs  = new TranslateATsToString.Requests();
        inputs.inputString = '';
        
        List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_ATs> ATCollection = 
            new List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_ATs>(); 
        inputs.ATs = ATCollection;
        
        List<TranslateATsToString.Requests> inputList = new List<TranslateATsToString.Requests>();
        inputList.add(inputs);
        
        Test.startTest();
        TranslateATsToString.translateATCollection(inputList);
        Test.stopTest();
    }
}