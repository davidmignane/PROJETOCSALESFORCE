/**
 * @description       : 
 * @author            : Siwar Ben Hamida
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
public with sharing class TranslateItemsToString {
    
    // Attributes passed in from the Flow
    public class Requests {
        
        @InvocableVariable(label = 'Items')
        public List<ExternalService.EXTSRV015MARKETINGCLOUD_getDataExtensionRows_OUT_200_items> Items;
    }
    
    // Attributes passed back to the Flow
    public class Results {
        
        @InvocableVariable
        public String outputString;
    }

    @InvocableMethod
    public static List<Results> translateItemsCollection(List<Requests> requestList) {
 
        // Prepare the response to send back to the Flow
        Results response = new Results();
        List<Results> responseWrapper = new List<Results>();
 
        // Bulkify proccessing of multiple requests
        for (Requests req : requestList) {
 
          
            List<ExternalService.EXTSRV015MARKETINGCLOUD_getDataExtensionRows_OUT_200_items> ItemsCollection = req.Items;
 
            // Convert Record Collection to Serialized String
            String stringOutput = JSON.serialize(ItemsCollection);
 
            // Set Output Values
            response.outputString = stringOutput;
            responseWrapper.add(response);
        }
        
        // Return values back to the Flow
        return responseWrapper;
    } 
}