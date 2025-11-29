/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 05-17-2023
 * @last modified by  : David Mignane Diop
**/
public with sharing class TranslateDossierATSListeToString {
    public class Requests {
     
        @InvocableVariable(label='Input Record String')
        public String inputString;
 
        @InvocableVariable(label='Facture Collection')
        public List<ATS> ListATS;     // *** Apex-Defined Class Descriptor Name ***
        
    }
        // Attributes passed back to the Flow
        public class Results {
 
            @InvocableVariable
            public String outputString;
     
            @InvocableVariable
            public List<ATS> outputCollection = new List<ATS>();    // *** Apex-Defined Class Descriptor Name ***
        }

         // Expose this Action to the Flow
    @InvocableMethod
    public static List<Results> translateADR(List<Requests> requestList) {
 
        // Instantiate the record collection
        List<ATS> tcdList = new List<ATS>() ;    // *** Apex-Defined Class Descriptor Name ***
 
        // Prepare the response to send back to the Flow
        Results response = new Results();
        List<Results> responseWrapper = new List<Results>();
 
        // Bulkify proccessing of multiple requests
        for (Requests req : requestList) {
 
            // Get Input Value(s)
            String inputString = req.inputString;
            tcdList = req.ListATS;
 
 
// BEGIN APEX ACTION PROCESSING LOGIC
            // Convert Record Collection to Serialized String
            String stringOutput = JSON.serialize(tcdList);
// END APEX ACTION PROCESSING LOGIC
            // Set Output Values
            response.outputString = stringOutput;
            responseWrapper.add(response);
        }
        // Return values back to the Flow
        return responseWrapper;
    }
}