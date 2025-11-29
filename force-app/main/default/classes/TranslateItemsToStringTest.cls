/**
 * @description       : 
 * @author            : Siwar ben hamida
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public class TranslateItemsToStringTest {
 @isTest
    static void translateOK() {
        
        TranslateItemsToString.Requests inputs  = new TranslateItemsToString.Requests();
        //inputs.inputString = '';
        
        List<ExternalService.EXTSRV015MARKETINGCLOUD_getDataExtensionRows_OUT_200_items> ItemsCollection = 
            new List<ExternalService.EXTSRV015MARKETINGCLOUD_getDataExtensionRows_OUT_200_items>(); 
        inputs.Items = ItemsCollection;
        
        List<TranslateItemsToString.Requests> inputList = new List<TranslateItemsToString.Requests>();
        inputList.add(inputs);
        
        Test.startTest();
        TranslateItemsToString.translateItemsCollection(inputList);
        Test.stopTest();
    }
}