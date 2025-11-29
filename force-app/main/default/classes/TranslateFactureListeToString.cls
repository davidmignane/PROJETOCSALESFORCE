/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 04-14-2023
 * @last modified by  : David Mignane Diop
**/
public with sharing class TranslateFactureListeToString {
    public class Requests {
     
        @InvocableVariable(label='Input Record String')
        public String inputString;
 
        @InvocableVariable(label='Facture Collection')
        public List<Facture> ListFacture;     // *** Apex-Defined Class Descriptor Name ***
        
    }
        // Attributes passed back to the Flow
        public class Results {
 
            @InvocableVariable
            public String outputString;
     
            @InvocableVariable
            public List<Facture> outputCollection = new List<Facture>();    // *** Apex-Defined Class Descriptor Name ***
        }

         // Expose this Action to the Flow
    @InvocableMethod
    public static List<Results> translateADR(List<Requests> requestList) {
 
        // Instantiate the record collection
        List<Facture> tcdList = new List<Facture>() ;    // *** Apex-Defined Class Descriptor Name ***
 
        // Prepare the response to send back to the Flow
        Results response = new Results();
        List<Results> responseWrapper = new List<Results>();
 
        // Bulkify proccessing of multiple requests
        for (Requests req : requestList) {
 
            // Get Input Value(s)
            String inputString = req.inputString;
            tcdList = req.ListFacture;
 
 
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