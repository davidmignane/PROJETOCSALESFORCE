/** 
 *  Sample Apex Class Template to get data from a Flow, 
 *  Process the data, and Send data back to the Flow
 * 
 *  This example translates an Apex-Defined Variable 
 *  between a Collection of Object Records and a Seraialized String
 * 
 *  Eric Smith - May 2020
**/

public with sharing class TranslateCompteurCollectionToString {
    
    // Attributes passed in from the Flow
    public class Requests {
        
        @InvocableVariable(label='Input Record String')
        public String inputString;
        
        @InvocableVariable(label='Compteur Webservice')
        public List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_compteurs> ListCompteur;
    }
    
    // Attributes passed back to the Flow
    public class Results {
        
        @InvocableVariable
        public String outputString;
        
        @InvocableVariable
        public String compteur;
    }
    
    // Expose this Action to the Flow
    @InvocableMethod
    public static List<Results> translateADR(List<Requests> requestList) {
        
        // Instantiate the record collection
        List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_compteurs> tcdList = 
            new List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_compteurs>() ;
        
        // Prepare the response to send back to the Flow
        Results response = new Results();
        List<Results> responseWrapper = new List<Results>();
        
        // Bulkify proccessing of multiple requests
        for (Requests req : requestList) {
            
            // Get Input Value(s)
            String inputString = req.inputString;
            tcdList = req.ListCompteur;
            
            if(tcdList != null){
                if(tcdList.size() > 0){
                    String numSerie = tcdList[0].numSerie;
                    response.compteur = numSerie;
                }
            }
            
            // Convert Record Collection to Serialized String
            String stringOutput = JSON.serialize(tcdList);
            
            // Set Output Values
            response.outputString = stringOutput;
            responseWrapper.add(response);
        }
        
        // Return values back to the Flow
        return responseWrapper;
    }
}