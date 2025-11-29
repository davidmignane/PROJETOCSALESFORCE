/**
 * @description       :Parcours DéposeIndex - lecture / ecriture des données WS
 * @author            : David DIOP
 * @group             :
 * @last modified on  : 08-01-2024
 * @last modified by  : David DIOP
 * 24/07/2024 DD [24/7] 364420 Parcours Dépose d'index
 **/
public class DeposeIndex247 {
    @InvocableMethod()
    public static List<FlowVariables> DeposeIndex247 (List<FlowVariables> inputList){
        
        Set<id> donneesParcoursIdSet = new Set<id>();
        for(FlowVariables i : inputList){
            donneesParcoursIdSet.add(i.donneesParcoursId);
        }
        List<DonneeParcours__c> dpToUpsert = new List<DonneeParcours__c>();
        List<FlowVariables> outputList = new List<FlowVariables>();
        
        Map<id, DonneeParcours__c> donneesParcoursMap = new Map<id, DonneeParcours__c>([SELECT id, DonneesParcours__c, Etape__c, Statut__c
                                                                                        FROM DonneeParcours__c 
                                                                                        WHERE id IN: donneesParcoursIdSet]);
        for(FlowVariables i : inputList){
            
            FlowVariables f = new FlowVariables();
            // GET
            if(i.isGet && i.donneesParcoursId != NULL){
                Map<String, Object> dpMap = (Map<String, Object>)JSON.deserializeUntyped(donneesParcoursMap.get(i.donneesParcoursId).DonneesParcours__c);
                f.etape = donneesParcoursMap.get(i.donneesParcoursId).Etape__c;
                // Données communes
                f.input_DescriptionDemande = (String)dpMap.get('input_DescriptionDemande');
                String inputDateString = (String)dpMap.get('input_AutomationDate_HeureDemande');
                inputDateString = inputDateString.replace(' ','');
                inputDateString = inputDateString.replace('T',' ');
                inputDateString = inputDateString.replace('Z','');
                if(inputDateString != NULL){
                    f.input_AutomationDate_HeureDemande = DateTime.valueOf(inputDateString);
                }
                
                f.input_IdRecordCase = (String)dpMap.get('input_IdRecordCase');
                f.input_NatureDemande = (String)dpMap.get('input_NatureDemande');
                f.input_PriorityDemande = (String)dpMap.get('input_PriorityDemande');
                f.input_SousTypeDemande = (String)dpMap.get('input_SousTypeDemande');
                f.input_StatusDemande = (String)dpMap.get('input_StatusDemande');
                f.input_SubjectDemande = (String)dpMap.get('input_SubjectDemande');
                f.input_TypologieDemande = (String)dpMap.get('input_TypologieDemande');
                
                // WS004
                f.input_WS004_CodeSysteme = (String)dpMap.get('input_WS004_CodeSysteme');
                f.input_WS004_Com1 = (String)dpMap.get('input_WS004_Com1');
                f.input_WS004_Com2 = (String)dpMap.get('input_WS004_Com2');
                f.input_WS004_Com3 = (String)dpMap.get('input_WS004_Com3');
                f.input_WS004_Commentaire = (String)dpMap.get('input_WS004_Commentaire');
                f.input_WS004_IdActeur = (String)dpMap.get('input_WS004_IdActeur');
                f.input_WS004_IdActeuraContacter = (String)dpMap.get('input_WS004_IdActeuraContacter');
                f.input_WS004_IdCompte = (String)dpMap.get('input_WS004_IdCompte');
                f.input_WS004_IdSite = (String)dpMap.get('input_WS004_IdSite');
                f.input_WS004_MethodeContact = (String)dpMap.get('input_WS004_MethodeContact');
                f.input_WS004_Niveau1 = (String)dpMap.get('input_WS004_Niveau1');
                f.input_WS004_Origine = (String)dpMap.get('input_WS004_Origine');
                f.input_WS004_Utilisateur = (String)dpMap.get('input_WS004_Utilisateur');
                
                // WS009
                f.input_WS009_CodeSysteme = (String)dpMap.get('input_WS009_CodeSysteme');
                f.input_WS009_HorodateReleve = (String)dpMap.get('input_WS009_HorodateReleve');
                f.input_WS009_IdCompteur = (String)dpMap.get('input_WS009_IdCompteur');
                f.input_WS009_IdPds = (String)dpMap.get('input_WS009_IdPds');
                f.input_WS009_Index = (Integer)dpMap.get('input_WS009_Index');
                f.input_WS009_Origine = (String)dpMap.get('input_WS009_Origine');
                f.input_WS009_SourceReleve = (String)dpMap.get('input_WS009_SourceReleve');
                f.input_WS009_TypeReleve = (String)dpMap.get('input_WS009_TypeReleve');
            } else {
                // SET - Update / Create a Donnee Parcours record
                DonneeParcours__c d;
                Map<String, Object> dpMap = new Map<String, Object>();
                if(i.donneesParcoursId != NULL){
                    d = donneesParcoursMap.get(i.donneesParcoursId);
                    dpMap = (Map<String, Object>)JSON.deserializeUntyped(d.DonneesParcours__c);
                } else {
                    d = new DonneeParcours__c();
                }
                d.Etape__c = i.etape;
                d.Statut__c = i.statut;
                d.Parcours__c = i.parcours;
                d.RecordId__c = i.input_IdRecordCase;
                
                // Données communes
                if(i.input_DescriptionDemande != NULL){
                    dpMap.put('input_DescriptionDemande', i.input_DescriptionDemande);
                }
                
                if(i.input_AutomationDate_HeureDemande != NULL){
                    dpMap.put('input_AutomationDate_HeureDemande', i.input_AutomationDate_HeureDemande);
                }
                
                if(i.input_IdRecordCase != NULL){
                    dpMap.put('input_IdRecordCase', i.input_IdRecordCase);
                }
                
                if(i.input_NatureDemande != NULL){
                    dpMap.put('input_NatureDemande', i.input_NatureDemande);
                }
                
                if(i.input_PriorityDemande != NULL){
                    dpMap.put('input_PriorityDemande', i.input_PriorityDemande);
                }
                
                if(i.input_SousTypeDemande != NULL){
                    dpMap.put('input_SousTypeDemande', i.input_SousTypeDemande);
                }
                
                if(i.input_StatusDemande != NULL){
                    dpMap.put('input_StatusDemande', i.input_StatusDemande);
                }
                
                if(i.input_SubjectDemande != NULL){
                    dpMap.put('input_SubjectDemande', i.input_SubjectDemande);
                }
                
                if(i.input_TypeDemande != NULL){
                    dpMap.put('input_TypeDemande', i.input_TypeDemande);
                }
                
                if(i.input_TypeDemande != NULL){
                    dpMap.put('input_TypologieDemande', i.input_TypologieDemande);
                }
                
                // WS004
                if(i.input_WS004_CodeSysteme != NULL){
                    dpMap.put('input_WS004_CodeSysteme', i.input_WS004_CodeSysteme);
                }
                if(i.input_WS004_Com1 != NULL){
                    dpMap.put('input_WS004_Com1', i.input_WS004_Com1);
                }
                if(i.input_WS004_Com2 != NULL){
                    dpMap.put('input_WS004_Com2', i.input_WS004_Com2);
                }
                if(i.input_WS004_Com3 != NULL){
                    dpMap.put('input_WS004_Com3', i.input_WS004_Com3);
                }
                if(i.input_WS004_Commentaire != NULL){
                    dpMap.put('input_WS004_Commentaire', i.input_WS004_Commentaire);
                }
                if(i.input_WS004_IdActeur != NULL){
                    dpMap.put('input_WS004_IdActeur', i.input_WS004_IdActeur);
                }
                if(i.input_WS004_IdActeuraContacter != NULL){
                    dpMap.put('input_WS004_IdActeuraContacter', i.input_WS004_IdActeuraContacter);
                }
                if(i.input_WS004_IdCompte != NULL){
                    dpMap.put('input_WS004_IdCompte', i.input_WS004_IdCompte);
                }
                if(i.input_WS004_IdSite != NULL){
                    dpMap.put('input_WS004_IdSite', i.input_WS004_IdSite);
                }
                if(i.input_WS004_MethodeContact != NULL){
                    dpMap.put('input_WS004_MethodeContact', i.input_WS004_MethodeContact);
                }
                if(i.input_WS004_Niveau1 != NULL){
                    dpMap.put('input_WS004_Niveau1', i.input_WS004_Niveau1);
                }
                if(i.input_WS004_Origine != NULL){
                    dpMap.put('input_WS004_Origine', i.input_WS004_Origine);
                }
                if(i.input_WS004_Utilisateur != NULL){
                    dpMap.put('input_WS004_Utilisateur', i.input_WS004_Utilisateur);
                }
                
                // WS008
                if(i.input_WS009_CodeSysteme != NULL){
                    dpMap.put('input_WS009_CodeSysteme', i.input_WS009_CodeSysteme);
                }
                if(i.input_WS009_HorodateReleve != NULL){
                    dpMap.put('input_WS009_HorodateReleve', i.input_WS009_HorodateReleve);
                }
                if(i.input_WS009_IdCompteur != NULL){
                    dpMap.put('input_WS009_IdCompteur', i.input_WS009_IdCompteur);
                }
                if(i.input_WS009_IdPds != NULL){
                    dpMap.put('input_WS009_IdPds', i.input_WS009_IdPds);
                }
                if(i.input_WS009_Index != NULL){
                    dpMap.put('input_WS009_Index', i.input_WS009_Index);
                }
                if(i.input_WS009_Origine != NULL){
                    dpMap.put('input_WS009_Origine', i.input_WS009_Origine);
                }
                if(i.input_WS009_SourceReleve != NULL){
                    dpMap.put('input_WS009_SourceReleve', i.input_WS009_SourceReleve);
                }
                if(i.input_WS009_TypeReleve != NULL){
                    dpMap.put('input_WS009_TypeReleve', i.input_WS009_TypeReleve);
                }
                
                d.DonneesParcours__c = (String)JSON.serialize(dpMap);
                
                insert d;
                f.donneesParcoursId = d.id;
            }
            outputList.add(f);
        }
        return outputList;
    }
    
    public class FlowVariables {
        
        // --------- Variables globales
        @InvocableVariable
        public String donneesParcoursId;
        
        @InvocableVariable
        public Boolean isGet;
        
        @InvocableVariable
        public String etape;
        
        @InvocableVariable
        public String statut;
        
        @InvocableVariable
        public String parcours;
        
        // --------- Variables communes
        
        @InvocableVariable
        public String input_DescriptionDemande;
        
        @InvocableVariable
        public DateTime input_AutomationDate_HeureDemande;
        
        @InvocableVariable
        public String input_IdRecordCase;
        
        @InvocableVariable
        public String input_NatureDemande;
        
        @InvocableVariable
        public String input_PriorityDemande;
        
        @InvocableVariable
        public String input_SousTypeDemande;
        
        @InvocableVariable
        public String input_StatusDemande;
        
        @InvocableVariable
        public String input_SubjectDemande;
        
        @InvocableVariable
        public String input_TypeDemande;
        
        @InvocableVariable
        public String input_TypologieDemande;
        
        
        
        // --------- Variables WS004
        
        @InvocableVariable
        public String input_WS004_CodeSysteme;
        
        @InvocableVariable
        public String input_WS004_Com1;
        
        @InvocableVariable
        public String input_WS004_Com2;
        
        @InvocableVariable
        public String input_WS004_Com3;
        
        @InvocableVariable
        public String input_WS004_Commentaire;
        
        @InvocableVariable
        public String input_WS004_IdActeur;
        
        @InvocableVariable
        public String input_WS004_IdActeuraContacter;
        
        @InvocableVariable
        public String input_WS004_IdCompte;
        
        @InvocableVariable
        public String input_WS004_IdSite;
        
        @InvocableVariable
        public String input_WS004_MethodeContact;
        
        @InvocableVariable
        public String input_WS004_Niveau1;
        
        @InvocableVariable
        public String input_WS004_Origine;
        
        @InvocableVariable
        public String input_WS004_Utilisateur;
        
        // --------- Variables WS009
        
        @InvocableVariable
        public String input_WS009_CodeSysteme;
        
        @InvocableVariable
        public String input_WS009_HorodateReleve;
        
        @InvocableVariable
        public String input_WS009_IdCompteur;
        
        @InvocableVariable
        public String input_WS009_IdPds;
        
        @InvocableVariable
        public Integer input_WS009_Index;
        
        @InvocableVariable
        public String input_WS009_Origine;
        
        @InvocableVariable
        public String input_WS009_SourceReleve;
        
        @InvocableVariable
        public String input_WS009_TypeReleve;
    }
}