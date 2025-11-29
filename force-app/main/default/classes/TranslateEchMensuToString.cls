/**
 * @description       : 
 * @author            : siwar ben hamida
 * @group             : 
 * @last modified on  : 02-26-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
public class TranslateEchMensuToString {
    
    // Attributes passed in from the Flow
    public class Requests {
        
        @InvocableVariable(label = 'Input Record String')
        public String inputString;
        
        @InvocableVariable(label = 'EcheancierMensu')
        public List<EcheancierMensuCollection> EcheancierMensu;
    }
    
    // Attributes passed back to the Flow
    public class Results {
        
        @InvocableVariable
        public String outputStringEchMensu;
    }
    
    @InvocableMethod
    public static List<Results> TranslateEchMensuCollection(List<Requests> requestList) {
        
        // Prepare the response to send back to the Flow
        Results response = new Results();
        List<Results> responseWrapper = new List<Results>();
        
        // Bulkify proccessing of multiple requests
        for (Requests req : requestList) {
            
            // Get Input Value(s)
            String inputString = req.inputString;
            List<EcheancierMensuCollection> EcheancierMensuCollection = req.EcheancierMensu;
            
            // Convert Record Collection to Serialized String
            String stringOutput = JSON.serialize(EcheancierMensuCollection);
            
            // Set Output Values
            response.outputStringEchMensu = stringOutput;
            responseWrapper.add(response);
        }
        
        // Return values back to the Flow
        return responseWrapper;
    } 
}