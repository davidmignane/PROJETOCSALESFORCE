/**
 * @description       : 
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
public with sharing class DeserializeMajModPerso2 {
    
    // Attributes passed in from the Flow
    public class Requests {
        
        @InvocableVariable(label = 'Response Body')
        public ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fabonne_OUT_200_cmRcliMod2 responseBodyApex;
    }
    
    // Attributes passed back to the Flow
    public class Results {
        
        @InvocableVariable
        public String codeRetour;
    }

    @InvocableMethod
    public static List<Results> DeserializeClient(List<Requests> requestList) {
 
        // Prepare the response to send back to the Flow
        Results response = new Results();
        List<Results> responseWrapper = new List<Results>();
 
        // Bulkify proccessing of multiple requests
        for (Requests req : requestList) {
 
            // Get Input Value(s)
            ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fabonne_OUT_200_cmRcliMod2 e = req.responseBodyApex;
 
            // Convert Record Collection to Serialized String
            String reponseString = JSON.serialize(e);
            Map<String, Object> m = (Map<String, Object>)JSON.deserializeUntyped(reponseString);
            String codeRetour = '1';
            if(m.keySet().contains('codeRetour')){
                codeRetour = (String)m.get('codeRetour');
            }
 
            // Set Output Values
            response.codeRetour = codeRetour;
            responseWrapper.add(response);
        }
        
        // Return values back to the Flow
        return responseWrapper;
    } 
}