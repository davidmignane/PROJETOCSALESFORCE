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

public with sharing class TranslateCollCertificatToString {
    

      // Attributes passed in from the Flow
      public class Requests {
     
        @InvocableVariable(label='Input Record String')
        public String inputString;
 
        @InvocableVariable(label='Certificat collection')
        public List<ExternalService.EXTSRV010SICBORDEREAUX_GETx20x2fBPUDetail_OUT_200> ListCertificat;     // *** Apex-Defined Class Descriptor Name ***
        
    }
 
    // Attributes passed back to the Flow
    public class Results {
 
        @InvocableVariable
        public String outputString;
 
        @InvocableVariable
        public List<ExternalService.EXTSRV010SICBORDEREAUX_GETx20x2fBPUDetail_OUT_200> outputCollection = new List<ExternalService.EXTSRV010SICBORDEREAUX_GETx20x2fBPUDetail_OUT_200>();    // *** Apex-Defined Class Descriptor Name ***
    }

    @InvocableMethod
    public static List<Results> translateColCertificat(List<Requests> requestList) {
 
        // Instantiate the record collection
        List<ExternalService.EXTSRV010SICBORDEREAUX_GETx20x2fBPUDetail_OUT_200> tcdList = new List<ExternalService.EXTSRV010SICBORDEREAUX_GETx20x2fBPUDetail_OUT_200>() ;    // *** Apex-Defined Class Descriptor Name ***
 
        // Prepare the response to send back to the Flow
        Results response = new Results();
        List<Results> responseWrapper = new List<Results>();
 
        // Bulkify proccessing of multiple requests
        for (Requests req : requestList) {
 
            // Get Input Value(s)
            String inputString = req.inputString;
            tcdList = req.ListCertificat;
 
            // BEGIN APEX ACTION PROCESSING LOGIC
 
            // Convert Serialized String to Record Collection
            ExternalService.EXTSRV010SICBORDEREAUX_GETx20x2fBPUDetail_OUT_200 collectionOutput = new ExternalService.EXTSRV010SICBORDEREAUX_GETx20x2fBPUDetail_OUT_200();   // *** Apex-Defined Class Descriptor Name ***
 
            // Convert Record Collection to Serialized String
            String stringOutput = JSON.serialize(tcdList);
 
            // END APEX ACTION PROCESSING LOGIC
 
            // Set Output Values
            response.outputString = stringOutput;
            //response.outputCollection = collectionOutput;
            responseWrapper.add(response);
 
        }
        // Return values back to the Flow
        return responseWrapper;
    }
 
}