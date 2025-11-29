/**
 * @description       :
 * @author            : David DIOP
 * @group             :
 * @last modified on  : 19/12/2024
 * @last modified by  : Ariane TANGUY - 367679 - Harmonisation des WSL
 **/
public with sharing class majSitePatrimoine {
    
    @InvocableMethod(label='MajSitePatrimoine' iconName='slds:standard:invocable_action')
    public static List<ReturnVariables> getinputsValue (List<InputVariables> inputs){
        
        List<ReturnVariables> response = new List<ReturnVariables>();
        For(InputVariables input:inputs){
            
            Map<String, String> inputMap = new Map<String, String>();
            inputMap.put('input_applicationSource', input.applicationSource);
            inputMap.put('input_codeSystem', input.codeSysteme);
            inputMap.put('input_origine', input.origine);
            inputMap.put('input_idPds', input.idPds);
            inputMap.put('input_detailsEmplacement', input.detailsEmplacement);
            inputMap.put('input_emplacementCompteur', input.emplacementCompteur);
            inputMap.put('input_idSite', input.idSite);
            inputMap.put('input_proprietaire', input.propietaire);
            inputMap.put('input_typeResidence', input.typeResidence);
            inputMap.put('input_typeSite', input.typeSite);
            inputMap.put('input_codeApe', input.codeApe);
            inputMap.put('input_IdRecordSite', input.recordId);
            ReturnVariables returnVaria = new ReturnVariables();
            callMajSitePatrimoineFlow(inputMap, input.RecordId);
            
            response.add(returnVaria);
        }
        return response;
    }
    
    @future
    public static void  callMajSitePatrimoineFlow(Map<String,String> inputMap, String idRecord){
        
        Flow.Interview.WS021_MajPatrimoine myFlow = new Flow.Interview.WS021_MajPatrimoine(inputMap);
        myFlow.start();
    }
    
    public class ReturnVariables{
        @InvocableVariable
        public String output_ResponseCode;
        @InvocableVariable
        public  String output_CodeRetour;
        @InvocableVariable
        public String output_errorMessage;
    }
    
    public class InputVariables{
        @InvocableVariable
        public  String applicationSource;
        @InvocableVariable
        public String codeSysteme;
        @InvocableVariable
        public String origine;
        @InvocableVariable
        public String idPds;
        @InvocableVariable
        public String detailsEmplacement;
        @InvocableVariable
        public String emplacementCompteur;
        @InvocableVariable
        public String idSite;
        @InvocableVariable
        public String propietaire;
        @InvocableVariable
        public String typeResidence;
        @InvocableVariable
        public String typeSite;
        @InvocableVariable
        public String codeApe;
        @InvocableVariable
        public String recordId;
    }
}