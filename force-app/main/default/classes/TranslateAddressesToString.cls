/**
 * @description       : 
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
public with sharing class TranslateAddressesToString {
    
    // Attributes passed in from the Flow
    public class Requests {
        
        @InvocableVariable(label = 'Input Record String')
        public String inputString;
        
        @InvocableVariable(label = 'Addresses')
        public ExternalService.EXTSRV010RAP_GetAddresses_OUT_200_addresses Addresses; 
    }
    
    // Attributes passed back to the Flow
    public class Results {
        
        @InvocableVariable
        public String outputString;
    }

    @InvocableMethod
    public static List<Results> translateAddCollection(List<Requests> requestList) {
 
        // Prepare the response to send back to the Flow
        Results response = new Results();
        List<Results> responseWrapper = new List<Results>();
 
        // Bulkify proccessing of multiple requests
        for (Requests req : requestList) {
 
            // Get Input Value(s)
            String inputString = req.inputString;
            ExternalService.EXTSRV010RAP_GetAddresses_OUT_200_addresses e = req.Addresses;
 
            // Convert Record Collection to Serialized String
            String stringOutput = JSON.serialize(e);
 
            // Set Output Values
            response.outputString = stringOutput;
            responseWrapper.add(response);
        }
        
        // Return values back to the Flow
        return responseWrapper;
    } 
}