/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 09-30-2025
 * @last modified by  : David DIOP
 * Ajout input IdRecordCase 362350 [MCO - TECH] Correctif Recyclage Sycnhro Cases
 * DD Ajout input  IdFacture / IdPdsOdy 361834 pour le demande de type DEG
 * 15/11/2024 369309 ata Lancement d'un batch si le nombre de demande > X
 * 25/07/2025 - DD -  384643 : envoie du champ Tech_Source__c pour les demande PMA 
 * 30/09/2025 - DD - 383022 - MCO - EAU] - SF_USER dans le champ commentaire interne (MAj GR_MpaMensualisation)
**/
public class creactionDemande {
    
    public List<ReturnVariables> response1 = new List<ReturnVariables>();
    
    @InvocableMethod()
    public static List<ReturnVariables> getinputsValue (List<InputVariables> inputs){
        
        Integer maxDemande = 10;
        System.debug('inputs' + inputs);
        
        List<Map<String, String>> inputMapList = new List<Map<String, String>>();
        List<ReturnVariables> response = new List<ReturnVariables>();
        List<Case> casesList = new List<Case>();
        
        For(InputVariables input : inputs){
            Case caseRecord = new Case();
            caseRecord.Id = input.RecordId;
            caseRecord.CommentaireInterne__c = input.Commentaire;
            caseRecord.FactureSurconsommation__c = input.IdFacture;
            caseRecord.OdyPDSId__c = input.IdPdsOdy;
            caseRecord.ODYSiteID__c = input.IdSite;
            caseRecord.ODYCompteID__c = input.IdCompte;
            caseRecord.ODYActeurID__c = input.IdActeur;
            caseRecord.CommunicationsSortantesMail__c = input.Com1;
            caseRecord.CommunicationsSortantesCourrier__c = input.Com2;
            caseRecord.CommunicationsSortantesSMS__c = input.com3;
            caseRecord.Nature__c = input.Nature;
            caseRecord.Type = input.Niveau1;
            caseRecord.Soustype__c = input.Niveau2;
            caseRecord.ssType__c = input.Niveau3;
            caseRecord.Origin = input.origine;
            caseRecord.Subject = input.SujetMAJ;
            caseRecord.Tech_LastModifiedCommentByUserId__c = input.Utilisateur;
            if(input.DateDemEmm != null && input.DateDemEmm != ''){
                caseRecord.Date_ASI_DSI__c = Date.valueOf(input.DateDemEmm);
            }
            
            casesList.add(caseRecord);
            
            ReturnVariables returnVaria = new  ReturnVariables();         
            response.add(returnVaria);
        }
        
        Map<String, Map<String, Object>> mapMapMap = propagationCase(casesList, false);
        Map<String, Map<String, String>> inputMap = (Map<String, Map<String, String>>)mapMapMap.get('input');
        Map<String, String> errorMap = (Map<String, String>)mapMapMap.get('error');
        
        if(inputMap.keySet().size() > maxDemande){
            for(String s : inputMap.keySet()){
                inputMapList.add(inputMap.get(s));
            }
            BAT_CreationDemande d = new BAT_CreationDemande(inputMapList);
            database.executebatch(d, 1);
        } else {
            for(String s : inputMap.keySet()){
                inputMap.get(s).put('callFromApexClass', '');
                futureCreateDemande(inputMap.get(s), s);
            }
        }
        
        // Handle the errors
        List<Case> caseToUpdate = new List<Case>();
        for(String s : errorMap.keySet()){
            Case c = new Case(Id = s,
                              TECH_SynchroStatus__c = 'KO',
                              TECH_SynchroErreur__c = errorMap.get(s));
            caseToUpdate.add(c);
        }
        if(caseToUpdate.size() > 0){
            update caseToUpdate;
        }
        
        return response;
    }
    
    @future
    public static void futureCreateDemande(Map<String, String> inputMap, String idRecord){
        createDossierFlow(inputMap, idRecord);
    }
    
    public static void createDossierFlow(Map<String, String> inputMap, String idRecord){
        
        Flow.Interview.WS004_creation_dossier myFlow = new Flow.Interview.WS004_creation_dossier(inputMap);
        myFlow.start();
    }
    
    // Method carrying the mapping logic
    public static Map<String, Map<String, Object>> propagationCase(List<Case> demandesList, Boolean callFromBatch){
        
        Map<Id, User> userInfoMap = new Map<Id, User>();
        if(callFromBatch == true){
            Set<Id> userIds =  new Set<Id>();
            for(Case demande : demandesList){
                userIds.add(demande.Tech_LastModifiedCommentByUserId__c);
            }
            userInfoMap = new Map<Id, User>([SELECT Id, FederationIdentifier, UserRole.Name 
                                            FROM User 
                                            WHERE Id IN :userIds]);
        } 
        
        Map<String, Map<String, String>> mapMap = new Map<String, Map<String, String>>();
        Map<String, String> errorMap = new Map<String, String>();
        for(Case demande : demandesList){
            Map<String,String> inputMap = new Map<String,String>();
            try{
                inputMap.put('callFromApexClass', 'Batch');
                inputMap.put('CodeSysteme', '98');
                inputMap.put('MethodeContact', 'EM');
                inputMap.put('origine', demande.Origin);
                inputMap.put('RecordId', demande.Id);
                inputMap.put('IdRecordCase', demande.Id);
                inputMap.put('IdSite', demande.ODYSiteID__c);
                inputMap.put('IdPdsOdy', demande.OdyPDSId__c);
                inputMap.put('IdActeur', demande.ODYActeurID__c);
                inputMap.put('IdFacture', demande.FactureSurconsommation__c);
                inputMap.put('IdActeuraContacter', '');
                inputMap.put('Niveau1', demande.Type);
                inputMap.put('Niveau2', demande.Soustype__c);
                inputMap.put('Niveau3', demande.ssType__c);
                String description = '';
                
                if(callFromBatch == true){
                    Map<String, Case> params = new Map<String, Case>();
                    params.put('Input_Demande', demande);
                    Flow.Interview.CUST_ALF021_CretationDossierAvEtSansContactViaApex myFlow = new Flow.Interview.CUST_ALF021_CretationDossierAvEtSansContactViaApex(params);
                    myFlow.start();
                    User userInfo =  new User();
                    if(userInfoMap.containsKey(demande.Tech_LastModifiedCommentByUserId__c)){
                        userInfo = userInfoMap.get(demande.Tech_LastModifiedCommentByUserId__c);
                    }
                    
                    String Federation = userInfo.FederationIdentifier != null ? userInfo.FederationIdentifier : 'SF_USER';
                    String userRoleName = userInfo.UserRole != null ? userInfo.UserRole.Name : '';
                    if(demande.CommentaireInterne__c != null && demande.CommentaireInterne__c.toLowerCase().contains('demande iliade n°') && demande.CommentaireInterne__c.toLowerCase().contains(Federation.toLowerCase()) ){
                        description = demande.CommentaireInterne__c;
                    } else {
                        description = demande.CommentaireInterne__c +'\n'
                        +' Créé par : '+userRoleName + ' - ' + Federation + ' - Demande ILIADE n°' + demande.CaseNumber;
                    }
                    
                    inputMap.put('Com1', String.valueOf(myFlow.getVariableValue('VarCom1'))); 
                    inputMap.put('Com2', String.valueOf(myFlow.getVariableValue('VarCom2')));
                    inputMap.put('com3', String.valueOf(myFlow.getVariableValue('VarCom3')));
                    inputMap.put('Commentaire', description);                
                    inputMap.put('DateDemEmm', String.valueOf(myFlow.getVariableValue('DateEMDEM')));
                    
                    if ((!!demande.TypologieDemande__r.Demande_Client__c &&
                         (Demande.EntiteDeFacturationDemande__r.Client_Prospect__c =='Client Actif' || 
                          demande.EntiteDeFacturationDemande__r.Client_Prospect__c == 'Client Inactif' || 
                          demande.EntiteDeFacturationDemande__r.Client_Prospect__c == 'Client réactivé')) ||
                        demande.Type == 'ARR' || demande.Soustype__c == 'Mensualisation adhérer' || 
                        demande.Soustype__c == 'Prélèvement adhérer') {
                            inputMap.put('IdCompte', demande.EntiteDeFacturationDemande__r.ODYCompteID__c);
                        } else {
                            inputMap.put('IdCompte', '');
                        }
                    
                    inputMap.put('Nature', String.valueOf(myFlow.getVariableValue('VarNature')));
                    inputMap.put('SujetMAJ', String.valueOf(myFlow.getVariableValue('SujetDossierOdy')));
                    inputMap.put('Utilisateur', Federation);
                    inputMap.put('origine', 'CRM');
                    inputMap.put('Tech_Source', demande.TECH_Source__c);
                } else {
                    inputMap.put('Commentaire', demande.CommentaireInterne__c); 
                    inputMap.put('IdCompte', demande.ODYCompteID__c);
                    inputMap.put('Com1', demande.CommunicationsSortantesMail__c); 
                    inputMap.put('Com2', demande.CommunicationsSortantesCourrier__c);
                    inputMap.put('com3', demande.CommunicationsSortantesSMS__c);
                    inputMap.put('Utilisateur', demande.Tech_LastModifiedCommentByUserId__c);
                    inputMap.put('SujetMAJ', demande.Subject);
                    inputMap.put('Nature', demande.Nature__c);
                    if(demande.Date_ASI_DSI__c != null){
                        inputMap.put('DateDemEmm', demande.Date_ASI_DSI__c.format());
                    } else {
                        inputMap.put('DateDemEmm', '');
                    }
                }
                mapMap.put(demande.Id,inputMap);
            }
            catch (Exception ex){
                errorMap.put(demande.Id, ex.getMessage());
            }
        }
        
        Map<String, Map<String, Object>> mapMapMap = new Map<String, Map<String, Object>>(); 
        mapMapMap.put('input', mapMap);
        mapMapMap.put('error', errorMap);
        return mapMapMap;
    }
    
    public class ReturnVariables{
        @InvocableVariable
        public String responseCode;
        @InvocableVariable
        public  String codeRetour;
        @InvocableVariable
        public String messageRetour;
        @InvocableVariable
        public String IdDossier;
        @InvocableVariable
        public String httpStatus;
        @InvocableVariable
        public String problemInstance;
        @InvocableVariable
        public String stackTrace;
        @InvocableVariable
        public String detail;
        @InvocableVariable
        public String title;
        @InvocableVariable
        public String problemType;
        @InvocableVariable
        public String Message;
        @InvocableVariable
        public Boolean isFalseOutput4;
    }
    
    public class InputVariables{
        @InvocableVariable
        public  String CodeSysteme;
        @InvocableVariable
        public String Com1;
        @InvocableVariable
        public String Com2;
        @InvocableVariable
        public String com3;
        @InvocableVariable
        public String Commentaire;
        @InvocableVariable
        public String IdActeur;
        @InvocableVariable
        public String IdActeuraContacter;
        @InvocableVariable
        public String IdCompte;
        @InvocableVariable
        public String IdSite;
        @InvocableVariable
        public String MethodeContact;
        @InvocableVariable
        public String Nature;
        @InvocableVariable
        public String Niveau1;
        @InvocableVariable
        public String Niveau2;
        @InvocableVariable
        public String Niveau3;
        @InvocableVariable
        public String origine;
        @InvocableVariable
        public String SujetMAJ;
        @InvocableVariable
        public String Utilisateur; 
        @InvocableVariable
        public String RecordId;
        @InvocableVariable
        public String DateDemEmm;
        @InvocableVariable
        public String IdFacture;
        @InvocableVariable
        public String IdPdsOdy;
    }
}