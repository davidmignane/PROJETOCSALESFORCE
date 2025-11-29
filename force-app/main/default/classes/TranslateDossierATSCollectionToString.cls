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
//ExternalService__EXTSRV008SicDemande_POSTx20x2fdemande_OUT_200_cmRcliSdc_output_objets_dossiers_ats
 
public with sharing class TranslateDossierATSCollectionToString {         // *** Apex Class Name ***
 
    // Attributes passed in from the Flow
    public class Requests {
     
        @InvocableVariable(label='Input Record String')
        public String inputString;
 
        @InvocableVariable(label='Facture Collection')
        public List<ExternalService.EXTSRV008SicDemande_POSTx20x2fdemande_OUT_200_cmRcliSdc_output_objets_dossiers_ats> ListFacture;     // *** Apex-Defined Class Descriptor Name ***
        
    }
 
    // Attributes passed back to the Flow
    public class Results {
 
        @InvocableVariable
        public String outputString;
 
        @InvocableVariable
        public List<ExternalService.EXTSRV008SicDemande_POSTx20x2fdemande_OUT_200_cmRcliSdc_output_objets_dossiers_ats> outputCollection = new List<ExternalService.EXTSRV008SicDemande_POSTx20x2fdemande_OUT_200_cmRcliSdc_output_objets_dossiers_ats>();    // *** Apex-Defined Class Descriptor Name ***
    }
 
    // Expose this Action to the Flow
    @InvocableMethod
    public static List<Results> translateADR(List<Requests> requestList) {
 
        // Instantiate the record collection
        List<ExternalService.EXTSRV008SicDemande_POSTx20x2fdemande_OUT_200_cmRcliSdc_output_objets_dossiers_ats> tcdList = new List<ExternalService.EXTSRV008SicDemande_POSTx20x2fdemande_OUT_200_cmRcliSdc_output_objets_dossiers_ats>() ;    // *** Apex-Defined Class Descriptor Name ***
 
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
            ExternalService.EXTSRV008SicDemande_POSTx20x2fdemande_OUT_200_cmRcliSdc_output_objets_dossiers_ats dossierAts = new ExternalService.EXTSRV008SicDemande_POSTx20x2fdemande_OUT_200_cmRcliSdc_output_objets_dossiers_ats();   // *** Apex-Defined Class Descriptor Name ***
            if (inputString != null && inputString.length() > 0) {
               // collectionOutput = (ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_ATs)System.JSON.deserialize(inputString, ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_ATs.class);    // *** Apex-Defined Class Descriptor Name ***
            }
        List<ExternalService.EXTSRV008SicDemande_POSTx20x2fdemande_OUT_200_cmRcliSdc_output_objets_dossiers_ats> atsList = new List<ExternalService.EXTSRV008SicDemande_POSTx20x2fdemande_OUT_200_cmRcliSdc_output_objets_dossiers_ats>() ;    // *** Apex-Defined Class Descriptor Name ***
 
            /*for(ExternalService.EXTSRV008SicDemande_POSTx20x2fdemande_OUT_200_cmRcliSdc_output_objets_dossiers_ats ats:tcdList){
                
            }*/
            // Convert Record Collection to Serialized String
            String stringOutput = JSON.serialize(tcdList);
            //String stringOutput = JSON.serialize(atsList);
 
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