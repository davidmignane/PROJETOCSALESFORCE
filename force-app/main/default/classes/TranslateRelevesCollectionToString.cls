public with sharing class TranslateRelevesCollectionToString {
    
    public class Requests {
        
        @InvocableVariable(label='Input Record String')
        public String inputString;
        
        @InvocableVariable(label='Collection Releves')
        public List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves> ListCompteur;
    }
    
    public class Results {
        
        @InvocableVariable
        public String outputString;
        
        @InvocableVariable
        public List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves> outputCollection;
        
        @InvocableVariable
        public String outputIndex;
        
        @InvocableVariable
        public String outputDate;
        
        @InvocableVariable
        public String outputsourceReleve;
    }
    
    @InvocableMethod
    public static List<Results> translateADR(List<Requests> requestList) {
        
        List<Results> responseWrapper = new List<Results>();
        
        for (Requests req : requestList) {
            String inputString = req.inputString;
            List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves> tcdList = req.ListCompteur;
            
            ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves collectionOutput = 
                new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves();
            
            if (inputString != null && inputString.length() > 0) {
                // Deserialize the inputString into collectionOutput
                collectionOutput = (ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves)
                    System.JSON.deserialize(inputString, ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves.class);
            }
            
            Results response = new Results(); // Create a new Results object for each request.
            
            if (tcdList != null && tcdList.size() > 0) {
                DateTime validDatetime = null;
                String indexLast = null;
                String localSourceReleve = null; // Change the variable name here
                
                
                for (ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves releve : tcdList) {
                    String horodateReleve = releve.horodateReleve;
                    String testRecord = horodateReleve.substring(6, 10) + '-' + 
                        horodateReleve.substring(3, 5) + '-' + horodateReleve.substring(0, 2) + ' ' + 
                        horodateReleve.substring(11, 19);
                    DateTime dateRecord = DateTime.valueOf(testRecord);
                    if (validDatetime == null || dateRecord > validDatetime) {
                        validDatetime = dateRecord;
                        indexLast = releve.index;
                        localSourceReleve = releve.sourceReleve; 
                    }
                }
                response.outputIndex = indexLast;
                response.outputsourceReleve = localSourceReleve; 
                response.outputDate = String.valueOfGmt(validDatetime);
            }
            
            // Serialize the tcdList into stringOutput
            String stringOutput = JSON.serialize(tcdList);
            
            response.outputString = stringOutput;
            response.outputCollection = new List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves>();
            response.outputCollection.add(collectionOutput);
            responseWrapper.add(response);
        }
        return responseWrapper;
    }
   
}