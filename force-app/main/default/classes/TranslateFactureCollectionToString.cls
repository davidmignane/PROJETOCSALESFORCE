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
 
public with sharing class TranslateFactureCollectionToString {         // *** Apex Class Name ***
 
    // Attributes passed in from the Flow
    public class Requests {
     
        @InvocableVariable(label='Input Record String')
        public String inputString;
 
        @InvocableVariable(label='Facture Collection')
        public List<ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_OUT_200_CMx2dRCLIx2dFACT_output_factures> ListFacture;     // *** Apex-Defined Class Descriptor Name ***
        
    }
 
    // Attributes passed back to the Flow
    public class Results {
 
        @InvocableVariable
        public String outputString;
 
        @InvocableVariable
        public List<ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_OUT_200_CMx2dRCLIx2dFACT_output_factures> outputCollection = new List<ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_OUT_200_CMx2dRCLIx2dFACT_output_factures>();    // *** Apex-Defined Class Descriptor Name ***
    }
 
    // Expose this Action to the Flow
    @InvocableMethod
    public static List<Results> translateADR(List<Requests> requestList) {
 
        // Instantiate the record collection
        List<ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_OUT_200_CMx2dRCLIx2dFACT_output_factures> tcdList = new List<ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_OUT_200_CMx2dRCLIx2dFACT_output_factures>() ;    // *** Apex-Defined Class Descriptor Name ***
 
        // Prepare the response to send back to the Flow
        Results response = new Results();
        List<Results> responseWrapper = new List<Results>();
 
        // Bulkify proccessing of multiple requests
        for (Requests req : requestList) {
 
            // Get Input Value(s)
            String inputString = req.inputString;
            tcdList = req.ListFacture;
 
 
// BEGIN APEX ACTION PROCESSING LOGIC
 
            // Convert Serialized String to Record Collection
            ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_OUT_200_CMx2dRCLIx2dFACT_output_factures collectionOutput = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_OUT_200_CMx2dRCLIx2dFACT_output_factures();   // *** Apex-Defined Class Descriptor Name ***
            if (inputString != null && inputString.length() > 0) {
               // collectionOutput = (ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_ATs)System.JSON.deserialize(inputString, ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_ATs.class);    // *** Apex-Defined Class Descriptor Name ***
            }
 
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