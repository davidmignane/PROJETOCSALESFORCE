/**
 * @description       :
 * @author            : David DIOP
 * @group             :
 * @last modified on  : 19/12/2024
 * @last modified by  : Ariane TANGUY
 * DD 363501 Synchronisation des commentaires de Demande Iliade > Ody
 * 19/11/2024 - ATA - 367679 - Harmonisation des WSL
 **/
public with sharing class majDemande {
    
    @InvocableMethod()
    public static List<ReturnVariables> getinputsValue(List<InputVariables> inputs){
        
        List<ReturnVariables> response = new List<ReturnVariables>();
        
        For(InputVariables input : inputs){
            Map<String,String> inputMap = new Map<String,String>();
            inputMap.put('input_codeSysteme', input.CodeSysteme);
            inputMap.put('input_commentaire', input.Commentaire);
            inputMap.put('input_idDossier', input.IdDossier);
            inputMap.put('input_origin', input.origine);
            inputMap.put('input_utilisateur', input.Utilisateur);
            inputMap.put('IdRecordCase', input.RecordId);
            
            ReturnVariables r = new  ReturnVariables();
            callMajDossierFlow(inputMap, input.RecordId, input.IdDossier, input.LastModifiedCommentByUserId);
            response.add(r);
        }
        
        return response;
    }
    
    @future
    public static void callMajDossierFlow(Map<String, String> inputMap, String idRecord, String idDossier, String LastModifiedCommentByUserId){
        
        Flow.Interview.WS020_MajDemande myFlow = new Flow.Interview.WS020_MajDemande(inputMap);
        myFlow.start();
    }
    
    public class ReturnVariables{
        @InvocableVariable
        public String responseCode;
        @InvocableVariable
        public  String codeRetour;
        @InvocableVariable
        public String messageRetour;
    }
    
    public class InputVariables{
        @InvocableVariable
        public  String CodeSysteme;
        @InvocableVariable
        public String Commentaire;
        @InvocableVariable
        public String IdDossier;
        @InvocableVariable
        public String origine;
        @InvocableVariable
        public String Utilisateur;
        @InvocableVariable
        public String RecordId;
        @InvocableVariable
        public String LastModifiedCommentByUserId;
    }
}