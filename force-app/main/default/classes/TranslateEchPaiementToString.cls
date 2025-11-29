/**
 * @description       : 
 * @author            : siwar ben hamida
 * @group             : 
 * @last modified on  : 
 * @last modified by  : siwar ben hamida
**/
public class TranslateEchPaiementToString {
    
    // Attributes passed in from the Flow
    public class Requests {
        
        @InvocableVariable(label = 'Input Record String')
        public String inputString;
        
        @InvocableVariable(label = 'EcheancPaiment')
        public List<EcheancierPaimentCollection> echeancierPaiment;
    }
    
    // Attributes passed back to the Flow
    public class Results {
        
        @InvocableVariable
        public String outputStringEchPaeim;
    }
    
    @InvocableMethod
    public static List<Results> TranslateEchPaiementCollection(List<Requests> requestList) {
        
        // Prepare the response to send back to the Flow
        Results response = new Results();
        List<Results> responseWrapper = new List<Results>();
        
        // Bulkify proccessing of multiple requests
        for (Requests req : requestList) {
            
            // Get Input Value(s)
            String inputString = req.inputString;
            List<EcheancierPaimentCollection>  EcheancPaimentCollection = req.echeancierPaiment;
            
            // Convert Record Collection to Serialized String
            String stringOutput = JSON.serialize(EcheancPaimentCollection);
            
            // Set Output Values
            response.outputStringEchPaeim = stringOutput;
            responseWrapper.add(response);
        }
        
        // Return values back to the Flow
        return responseWrapper;
    } 
}