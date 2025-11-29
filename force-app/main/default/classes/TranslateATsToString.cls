/**
 * @description       : 
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
public with sharing class TranslateATsToString {
    
    // Attributes passed in from the Flow
    public class Requests {
        
        @InvocableVariable(label = 'Input Record String')
        public String inputString;
        
        @InvocableVariable(label = 'ATs')
        public List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_ATs> ATs;
    }
    
    // Attributes passed back to the Flow
    public class Results {
        
        @InvocableVariable
        public String outputString;
    }

    @InvocableMethod
    public static List<Results> translateATCollection(List<Requests> requestList) {
 
        // Prepare the response to send back to the Flow
        Results response = new Results();
        List<Results> responseWrapper = new List<Results>();
 
        // Bulkify proccessing of multiple requests
        for (Requests req : requestList) {
 
            // Get Input Value(s)
            String inputString = req.inputString;
            List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_ATs> ATCollection = req.ATs;
 
            // Convert Record Collection to Serialized String
            String stringOutput = JSON.serialize(ATCollection);
 
            // Set Output Values
            response.outputString = stringOutput;
            responseWrapper.add(response);
        }
        
        // Return values back to the Flow
        return responseWrapper;
    } 
}