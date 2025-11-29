/** 
 * 
 *  Sample Apex Class Template to get data from a Flow, 
 *  Process the data, and Send data back to the Flow
 * 
 *  This example translates an Apex-Defined Variable 
 *  between a Collection of Object Records and a Seraialized String
 * 
 *  Eric Smith - May 2020
 * 
 * 
**/
 
public with sharing class TranslateApexDefinedRecordsFactu {         // *** Apex Class Name ***
     public final Map<String, Type> mapRespClass = new Map<String,Type>
     {
        'test'=>ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_ATs.class
     };
    // Attributes passed in from the Flow
    public class Requests {
       //public  Map<String, Type> mapRespClass = new Map<String, Type>();
        //mapRespClass.put('ATS',ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_ATs.class);
        
        @InvocableVariable(label='Input Object Type')
        public String objectType;
     
        @InvocableVariable(label='Input Record String')
        public String inputString;
 
        @InvocableVariable(label='Input Record Collection')
        public List<Facture> inputCollection;  
        public List<Type> inputCollectionr;    // *** Apex-Defined Class Descriptor Name ***
        
        //@InvocableVariable(label='Input Record Collection')
        //public List<mapRespClass.get('test')> inputCollectionTest;   // *** Apex-Defined Class Descriptor Name ***
        
        
       ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_ATs TEST =New  ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_ATs();
 
    }
 
    // Attributes passed back to the Flow
    public class Results {
 
        @InvocableVariable
        public String outputString;
 
        @InvocableVariable
        public List<Facture> outputCollection;    // *** Apex-Defined Class Descriptor Name ***
    }
 
    // Expose this Action to the Flow
    @InvocableMethod
    public static List<Results> translateADR(List<Requests> requestList) {
 
        // Instantiate the record collection
        List<Facture> tcdList = new List<Facture>();    // *** Apex-Defined Class Descriptor Name ***
 
        // Prepare the response to send back to the Flow
        Results response = new Results();
        List<Results> responseWrapper = new List<Results>();
 
        // Bulkify proccessing of multiple requests
        for (Requests req : requestList) {
 
            // Get Input Value(s)
            String inputString = req.inputString;
            tcdList = req.inputCollection;
 
 
// BEGIN APEX ACTION PROCESSING LOGIC
 
            // Convert Serialized String to Record Collection
            List<Facture> collectionOutput = new List<Facture>();   // *** Apex-Defined Class Descriptor Name ***
            if (inputString != null && inputString.length() > 0) {
                collectionOutput = (List<Facture>)System.JSON.deserialize(inputString, List<Facture>.class);    // *** Apex-Defined Class Descriptor Name ***
            }
 
            // Convert Record Collection to Serialized String
            String stringOutput = JSON.serialize(tcdList);
 
// END APEX ACTION PROCESSING LOGIC
 
 
            // Set Output Values
            response.outputString = stringOutput;
            response.outputCollection = collectionOutput;
            responseWrapper.add(response);
 
        }
        // Return values back to the Flow
        return responseWrapper;
    }
}