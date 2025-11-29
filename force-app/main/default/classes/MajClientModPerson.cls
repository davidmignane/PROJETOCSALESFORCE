/**
 * @description       :
 * @author            : David Mignane Diop
 * @group             :
 * @last modified on  : 11-27-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 *
 * 30/05/2024 adia ajoute de la client cleint dans les inputs de l'api
 * 03/07/2024 sbh ajout de 7 champ à synchroniser
 * 15/07/2024 ata Ajout de l'input CreatedBy
 * 03/09/2024 ata Reduction de la taille des body
 * 11/10/2024 ata Propagation en temps réel
 * DAVID DIOP - 366117 - Permettre la propagation en temps réel des EF vers ODY
 * 31/01/2025 - DD - Mutualiser  BAT_PropagationEF et MajClientModPerson
 * 18/02/2025 - ATA - 367679 : Harmonisation des WSL
 * DD - 23/04/2025 - 380056 - Inversion des données Iliade/Odyssée (Dupli0 et Dupli3)
 * DD -  03/10/2025 - 383490 - Eviter la perte de classe de recouvrement lors des modifications ILIADE vers Odyssée
 **/
public class MajClientModPerson {
    
    // Method to be called from any flow
    @InvocableMethod()
    public static void getinputsValue (List<InputVariables> inputs){
        
        List<EntiteFacturation__c> efList = new List<EntiteFacturation__c>();
        Map<String, String>  tvaList = new Map<String, String>();
        For(InputVariables input: inputs){
            
            EntiteFacturation__c e = new EntiteFacturation__c();
            e.ActeurEntreprise__c = input.Input_ActEnt;
            e.Civilite__c = input.Input_Civilite;
            e.ClasseClient__c = input.Input_ClasseClient;
            e.ClientGrandCompte__c = input.Input_client_GrandCompte;
            e.EntrepriseNationale__c = input.Input_ClientEntrepriseNationale;
            e.MatriculeVoieHexavia__c = input.Input_CodeHexavia;
            e.INSEE__c = input.Input_CodeInsee;
            e.CodeInterne1__c = input.Input_CodeInterne1;
            e.CodeInterne2__c = input.Input_CodeInterne2;
            e.CodeNAF__c = input.Input_CodeNaf;
            e.Pays__c = input.Input_CodePays;
            e.CodeService__c = input.Input_CodeService;
            e.SIRET__c = input.Input_CodeSiret;
            e.CodePostal__c = input.Input_CP;
            e.AdresseComplement2__c = input.Input_cpltNom;
            e.AdresseComplement4__c = input.Input_cpltVille;
            e.AdresseComplement3__c = input.Input_cpltVoie;
            e.CritereEnvoiCompteClient__c = input.Input_critereEnvoiCompte;
            e.Mail__c = input.Input_email;
            e.Emailduplicata1PDF__c = input.Input_emailDupli1;
            e.Emailduplicata2PDF__c = input.Input_emailDupli2;


            e.AdresseEmailFactureOriginalePDF__c = input.Input_emailDupliO;
            e.EmailPJPDF__c = input.Input_emailDupli3;

            //e.AdresseEmailFactureOriginalePDF__c = input.Input_emailDupli3;
            //e.EmailPJPDF__c = input.Input_emailDupliO;
            e.Id = input.RecordId;
            e.CodeAdresseRAP__c = input.Input_idRap;
            e.InscritWeb__c = input.Input_inscritEnligne;
            e.ModeContactPriviligie__c = input.Input_modeContact;
            e.Name = input.Input_nom;
            e.NomService__c = input.Input_NomService;
            e.Titulaire1Nom__c = input.Input_nomTitulaire1;
            e.Titulaire2Nom__c = input.Input_nomTitulaire2;
            e.Titulaire3Nom__c = input.Input_nomTitulaire3;
            e.Titulaire4Nom__c = input.Input_nomTitulaire4;
            e.NonEligibleALaCoupure__c = input.Input_nonEligibleCoupure;
            e.NumeroVoie__c = input.Input_numSeul;
            e.SiretPaiementCPP__c = input.Input_SiretPaiementCP;
            e.Statut_de_l_occupant__c = input.Input_statutOccupant;
            e.TECH_SynchroTelBureau__c = input.Input_supTel1;
            e.TECH_SynchroTelFixe__c = input.Input_supTel2;
            e.TECH_SynchroTelPortable__c = input.Input_supTel3;
            e.TECH_TelBureau__c = input.Input_telBureau;
            e.TECH_TelFixe__c = input.Input_telFixe;
            e.TECH_TelPortable__c = input.Input_telMob;
            e.TypePortail__c = input.Input_typePortail;
            e.Ville__c = input.Input_ville;
            e.NomVoie__c = input.Input_voieSeul;
            e.NumeroEngagement__c = input.InputNumeroEngagement;
            e.ODYCompteID__c =  input.Input_Id;
            e.ILI_TECH_IsChangedClasseClient__c = input.input_isChangedClassClient;

            //DFF FIELDS
            e.ReferenceAcheteur__c =  input.input_ReferenceAcheteur;
            e.ReferenceProjet__c =  input.input_ReferenceProjet;
            e.ReferenceContrat__c =  input.input_ReferenceContrat;
            e.TypeContrat__c =  input.input_TypeContrat;
            e.ReferenceBonCommande__c =  input.input_ReferenceBonCommande;
            e.NumeroOrdreVente__c =  input.input_NumeroOrdreVente;
            e.ReferenceAppelOffre__c =  input.input_ReferenceAppelOffresLot;
            e.IdentifiantObjetFacture__c =  input.input_IdentifiantObjetFacture; 
            e.ReferenceComptable__c =  input.input_ReferenceComptableAcheteur;
            e.CodeRoutagDeAcheteur__c =  input.input_CodeRoutageAcheteur;   
            e.IdentifiantAdressage__c =  input.input_IdentifiantAdressage;
            e.TypeEnvoiDFF__c =  input.input_TypeEnvoieDff;
            e.PresenceDansAnnuairePPF__c =  input.input_PresenceAnnuairePpf;
            e.MailingEinvoicing__c =  input.input_MailingEinvoicing;
            e.IdFiscal__c =  input.input_IdFiscal;
            e.SegmentClient__c =  input.input_SegmentClient;
            e.EnCoursImmatriculation__c =  input.input_ClientEnCoursImmatriculation;
            e.AdresseMailCommunicationFacture__c =  input.input_AdresseMailCommFacture;  
            e.EntrepriseSansSIRET__c =  input.input_EntrepriseSansSiret;
            e.ODYActeurAdresseAID__c =  input.input_ODYActeurAdresseA;
            e.ODYActeurPayeurID__c =  input.input_ODYActeurPayeur;
            e.Pays_de_l_acteur__c = input.input_PaysActeur;
            e.ODYActeurID__c = input.input_id_Acteur;
            
            tvaList.put(input.RecordId,input.input_NumeroTvaIntracommunautaire);
            
            efList.add(e);
        }
        
        Map<String, Map<String, Object>> mapMapMap = propagationEF(efList, tvaList,false);
        Map<String, Map<String, String>> inputMap = (Map<String, Map<String, String>>)mapMapMap.get('input');
        Map<String, String> errorMap = (Map<String, String>)mapMapMap.get('error');
        
        // Check whether the propagation can be made directly or through a batch
        List<SYNC_MDT001_ParametrageSynchro__mdt> metas = [SELECT Valeur__c, QualifiedApiName
                                                           FROM SYNC_MDT001_ParametrageSynchro__mdt  
                                                           WHERE QualifiedApiName in ('maxProcessedMajClient', 'maxRecordsForBatchProcessing')];
        Integer maxProcessedMajClient = 20;
        Integer maxRecordsForBatchProcessing = 50 ;
        if (metas.size() > 0) {
            for (SYNC_MDT001_ParametrageSynchro__mdt meta : metas) {
                if(meta.QualifiedApiName == 'maxProcessedMajClient'){
                    maxProcessedMajClient = Integer.ValueOf(meta.Valeur__c);
                }
                else if(meta.QualifiedApiName == 'maxRecordsForBatchProcessing'){
                    maxRecordsForBatchProcessing = Integer.ValueOf(meta.Valeur__c);
                }
            }
        }
        
        List<EntiteFacturation__c> efToUpdate = new List<EntiteFacturation__c>();
        if(inputMap.keySet().size() > maxRecordsForBatchProcessing){
            BAT_MajModPerso2 b = new BAT_MajModPerso2(inputMap, errorMap);
            Database.executeBatch(b, maxProcessedMajClient);
        } else {
            for(String s : inputMap.keySet()){
                if(system.isBatch()){
                    EntiteFacturation__c e = new EntiteFacturation__c(Id = s,
                                                                      TECH_Bypass__c = TRUE,
                                                                      TECH_SynchroStatus__c = 'A synchroniser');
                    efToUpdate.add(e);
                } else {
                    inputMap.get(s).put('callFromApexClass', '');
                    callModPersonFlow(inputMap.get(s), s);
                }
            }
        }
        
        // Handle the errors
        for(String s : errorMap.keySet()){
            EntiteFacturation__c e = new EntiteFacturation__c(Id = s,
                                                              TECH_SynchroStatus__c = 'KO',
                                                              TECH_SynchroErreur__c = errorMap.get(s));
            efToUpdate.add(e);
        }
        if(efToUpdate.size() > 0){
            update efToUpdate;
        }
    }
    
    // Method carrying the mapping logic
    public static Map<String, Map<String, Object>> propagationEF(List<EntiteFacturation__c> efList,map<String,String> tvaList,Boolean isFromBatch){
        
        Set<String> paysSet = new Set<String>();
        Set<String> statutSet = new Set<String>();
        for(EntiteFacturation__c e : efList){
            paysSet.add(e.Pays__c);
            statutSet.add(e.Statut_de_l_occupant__c);
        }
        
        // TRANSCO
        List<Transcodification__c> transcoCodePaysList = [SELECT input1__c, output1__c 
                                                          FROM Transcodification__c 
                                                          WHERE Type__c = 'EntiteFacturationCodePays'
                                                          AND input1__c IN: paysSet];
        Map<String, String> mapEntiteCodePays = new Map<String, String>();
        for(Transcodification__c t : transcoCodePaysList){
            mapEntiteCodePays.put(t.input1__c, t.output1__c);
        }
        
        List<Transcodification__c> transcoStatutOccupantList = [SELECT input1__c, output1__c 
                                                                FROM Transcodification__c 
                                                                WHERE Type__c = 'StatutOccupantEF'
                                                                AND input1__c IN: statutSet];
        Map<String, String> mapEntiteStatutOcc = new Map<String, String>();
        for(Transcodification__c t : transcoStatutOccupantList){
            mapEntiteStatutOcc.put(t.input1__c, t.output1__c);
        }
        
        List<Transcodification__c> transcoInscritList = [SELECT input1__c, output1__c 
                                                         FROM Transcodification__c 
                                                         WHERE Type__c = 'EntiteFacturationInscritEnLigne'];
        Map<String,String> mapEntiteInscrit = new Map<String,String>();
        for(Transcodification__c t : transcoInscritList){
            mapEntiteInscrit.put(t.input1__c, t.output1__c);
        }
        
        Map<String, Map<String, String>> mapMap = new Map<String, Map<String, String>>();
        Map<String, String> errorMap = new Map<String, String>();
        for(EntiteFacturation__c e : efList){
            
            Map<String, String> inputMap = new Map<String, String>();
            try{
                inputMap.put('callFromApexClass', 'Batch');
                
                inputMap.put('Input_ActEnt', e.ActeurEntreprise__c);
                inputMap.put('Input_Civilite', e.Civilite__c);
                inputMap.put('Input_ClasseClient', e.ClasseClient__c);
                inputMap.put('Input_ClientEntrepriseNationale', e.EntrepriseNationale__c);
                inputMap.put('Input_client_GrandCompte', e.ClientGrandCompte__c != null ? e.ClientGrandCompte__c : '');
                inputMap.put('Input_cmu', '');
                inputMap.put('Input_CodeAPE', '');
                inputMap.put('Input_CodeHexavia', e.MatriculeVoieHexavia__c);
                inputMap.put('Input_CodeInsee', e.INSEE__c);
                inputMap.put('Input_CodeInterne1', e.CodeInterne1__c);
                inputMap.put('Input_CodeInterne2', e.CodeInterne2__c);
                inputMap.put('Input_CodeNaf', e.CodeNAF__c);
                inputMap.put('Input_CodePays', mapEntiteCodePays.get(e.Pays__c) != null ? mapEntiteCodePays.get(e.Pays__c) : e.Pays__c);
                inputMap.put('Input_CodeRetour', '');
                inputMap.put('Input_CodeService', e.CodeService__c);
                inputMap.put('Input_CodeSiret', e.SIRET__c);
                inputMap.put('Input_CP', e.CodePostal__c);
                inputMap.put('Input_cpltNom', e.AdresseComplement2__c);
                inputMap.put('Input_cpltVille', e.AdresseComplement4__c);
                inputMap.put('Input_cpltVoie', e.AdresseComplement3__c);
                inputMap.put('Input_critereEnvoiCompte', e.CritereEnvoiCompteClient__c);
                inputMap.put('Input_dateNaissanceTitulaire1', '');
                inputMap.put('Input_dateNaissanceTitulaire2', '');
                inputMap.put('Input_dateNaissanceTitulaire3', '');
                inputMap.put('Input_dateNaissanceTitulaire4', '');
                
                if(e.NonEligibleALaCoupure__c == 'Y'){
                    inputMap.put('Input_descrNec', 'ND');
                }
                
                inputMap.put('Input_eFacture', '');
                inputMap.put('Input_email', e.Mail__c);
                inputMap.put('Input_emailDupli1', e.Emailduplicata1PDF__c);
                inputMap.put('Input_emailDupli2', e.Emailduplicata2PDF__c);
                inputMap.put('Input_emailDupli3', e.EmailPJPDF__c);
                inputMap.put('Input_emailDupliO', e.AdresseEmailFactureOriginalePDF__c);
                inputMap.put('Input_Id', (e.ODYCompteID__c != null && e.ODYCompteID__c != '')
                                                              ? '98' + e.ODYCompteID__c
                                                              : ''
                                                              );
                inputMap.put('Input_idRap', e.CodeAdresseRAP__c);
                inputMap.put('Input_inscritEnligne', mapEntiteInscrit.get(e.InscritWeb__c));
                inputMap.put('Input_lieuNaissanceTitulaire1', '');
                inputMap.put('Input_lieuNaissanceTitulaire2', '');
                inputMap.put('Input_lieuNaissanceTitulaire3', '');
                inputMap.put('Input_lieuNaissanceTitulaire4', '');
                
                inputMap.put('Input_majAdresse', 'O');
                if(String.isEmpty(e.NumeroVoie__c) && String.isEmpty(e.NomVoie__c)){
                    inputMap.put('Input_majAdresse', 'N');
                }
                inputMap.put('Input_modeContact', e.ModeContactPriviligie__c);
                inputMap.put('Input_NomService', e.NomService__c);
                inputMap.put('Input_nomTitulaire1', e.Titulaire1Nom__c);
                inputMap.put('Input_nomTitulaire2', e.Titulaire2Nom__c);
                inputMap.put('Input_nomTitulaire3', e.Titulaire3Nom__c);
                inputMap.put('Input_nomTitulaire4', e.Titulaire4Nom__c);
                inputMap.put('Input_nonEligibleCoupure', e.NonEligibleALaCoupure__c);
                inputMap.put('InputNumeroEngagement', e.NumeroEngagement__c);
                inputMap.put('Input_numSeul', e.NumeroVoie__c);
                inputMap.put('Input_origine', 'CRM');
                inputMap.put('Input_statutOccupant', mapEntiteStatutOcc.get(e.Statut_de_l_occupant__c));
                inputMap.put('Input_SiretPaiementCP', e.SiretPaiementCPP__c);
                inputMap.put('Input_supTel1', e.TECH_SynchroTelBureau__c);
                inputMap.put('Input_supTel2', e.TECH_SynchroTelFixe__c);
                inputMap.put('Input_supTel3', e.TECH_SynchroTelPortable__c);
                inputMap.put('Input_telBureau', e.TECH_TelBureau__c);
                inputMap.put('Input_telFixe', e.TECH_TelFixe__c);
                inputMap.put('Input_telMob', e.TECH_TelPortable__c);
                inputMap.put('Input_typeInscription', '');
                inputMap.put('Input_typePortail', e.TypePortail__c);
                inputMap.put('Input_typeResidence', '');
                inputMap.put('Input_typeSite', '');
                inputMap.put('Input_ville', e.Ville__c );
                inputMap.put('Input_voie', (e.NumeroVoie__c != null ? e.NumeroVoie__c : '') + 
                             (e.NumeroVoie__c != null && e.NomVoie__c != NULL ? ' ' : '') + 
                             (e.NomVoie__c != null ? e.NomVoie__c : ''));
                inputMap.put('Input_voieSeul', e.NomVoie__c);
                
                // vérification du type EF
                if(e.ActeurEntreprise__c == 'P'){
                    Map<String, String> inputMapFlow = new Map<String, String>();
                    inputMapFlow.put('FullName' , e.Name);
                    Flow.Interview.CUST_ALF005_ParseName myFlow = new Flow.Interview.CUST_ALF005_ParseName(inputMapFlow);
                    myFlow.start();
                    inputMap.put('Input_nom', String.valueOf(myFlow.getVariableValue('LastName')));
                    inputMap.put('Input_prenom', String.valueOf(myFlow.getVariableValue('FirstName')));
                } else {
                    inputMap.put('Input_nom', e.Name);
                    inputMap.put('Input_prenom', '');
                }


                // DFF Fields
                inputMap.put('input_ReferenceAcheteur', e.ReferenceAcheteur__c);
                inputMap.put('input_ReferenceProjet', e.ReferenceProjet__c);
                inputMap.put('input_ReferenceContrat', e.ReferenceContrat__c);
                inputMap.put('input_TypeContrat', e.TypeContrat__c);
                inputMap.put('input_ReferenceBonCommande', e.ReferenceBonCommande__c);
                inputMap.put('input_NumeroOrdreVente',  e.NumeroOrdreVente__c);
                inputMap.put('input_ReferenceAppelOffresLot', e.ReferenceAppelOffre__c);
                inputMap.put('input_IdentifiantObjetFacture', e.IdentifiantObjetFacture__c);
                inputMap.put('input_ReferenceComptableAcheteur', e.ReferenceComptable__c);
                inputMap.put('input_CodeRoutageAcheteur', e.CodeRoutagDeAcheteur__c);
                inputMap.put('input_IdentifiantAdressage', e.IdentifiantAdressage__c);
                inputMap.put('input_TypeEnvoieDff', e.TypeEnvoiDFF__c);
                inputMap.put('input_PresenceAnnuairePpf', String.valueOf(e.PresenceDansAnnuairePPF__c) );
                inputMap.put('input_MailingEinvoicing', String.valueOf(e.MailingEinvoicing__c));
                inputMap.put('input_IdFiscal', e.IdFiscal__c);
                inputMap.put('input_SegmentClient', e.SegmentClient__c);
                inputMap.put('input_ClientEnCoursImmatriculation', String.valueOf(e.EnCoursImmatriculation__c));
                inputMap.put('input_AdresseMailCommFacture', e.AdresseMailCommunicationFacture__c);
                inputMap.put('input_EntrepriseSansSiret', String.valueOf(e.EntrepriseSansSIRET__c) );
                inputMap.put('input_PaysActeur', e.Pays_de_l_acteur__c);
                
                
                if(isFromBatch){
                    inputMap.put('input_NumeroTvaIntracommunautaire', e.TVAIntracommunautaire__c);
                    inputMap.put('input_ODYActeurAdresseA', e.CompteAdresseA__r.ODY_Acteur_ID__c);
                    inputMap.put('input_ODYActeurPayeur', e.ComptePayeur__r.ODY_Acteur_ID__c);
                } else {
                    inputMap.put('input_ODYActeurAdresseA', e.ODYActeurAdresseAID__c);
                    inputMap.put('input_ODYActeurPayeur', e.ODYActeurPayeurID__c);
                    inputMap.put('input_NumeroTvaIntracommunautaire', tvaList.get(e.Id));
                    inputMap.put('Input_id_Acteur',e.ODYActeurID__c);
                }
                inputMap.put('input_IsChangedClasseClient',String.valueOf(e.ILI_TECH_IsChangedClasseClient__c));
                

                mapMap.put(e.Id,inputMap);
            }
            catch (Exception ex){
                errorMap.put(e.Id, ex.getMessage());
            }
        }
        
        Map<String, Map<String, Object>> mapMapMap = new Map<String, Map<String, Object>>();
        mapMapMap.put('input', mapMap);
        mapMapMap.put('error', errorMap);
        System.debug('mapMapMap'+mapMapMap);
        
        return mapMapMap;
    }
    
     // Future method to be called from flows
     @future
     public static void callModPersonFlow(Map<String, String> inputMap, String idRecord){
         
         if(system.isBatch()){
             creationLogEvent__e recordEvt = WS_CreateLogRecord.webServiceLogEvtCreate('', '','','','',idRecord,'','A synchroniser',false);
             SYNC_MDT001_ParametrageSynchro__mdt meta = [SELECT Label,Valeur__c 
                                                         FROM SYNC_MDT001_ParametrageSynchro__mdt 
                                                         WHERE Label = 'WSLogsActivation' 
                                                         LIMIT 1];
             if(meta != null && meta.Valeur__c == '1'){
                 EventBus.publish(recordEvt);
             }
         } else {
             Flow.Interview.WS008_MajClientModPerso2 myFlow = new Flow.Interview.WS008_MajClientModPerso2(inputMap);
             myFlow.start();
         }
     }
    
    public class InputVariables {
        @InvocableVariable
        public  String Input_ActEnt;
        @InvocableVariable
        public String Input_Civilite;
        @InvocableVariable
        public String Input_ClasseClient;
        @InvocableVariable
        public String Input_client_GrandCompte;
        @InvocableVariable
        public String Input_ClientEntrepriseNationale;
        @InvocableVariable
        public String Input_cmu;
        @InvocableVariable
        public String Input_CodeAPE;
        @InvocableVariable
        public String Input_CodeHexavia;
        @InvocableVariable
        public String Input_CodeInsee;
        @InvocableVariable
        public String Input_CodeInterne1;
        @InvocableVariable
        public String Input_CodeInterne2;
        @InvocableVariable
        public String Input_CodeNaf;
        @InvocableVariable
        public String Input_CodePays;
        @InvocableVariable
        public String Input_CodeRetour;
        @InvocableVariable
        public String Input_CodeService;
        @InvocableVariable
        public String Input_CodeSiret;
        @InvocableVariable
        public String Input_CP;
        @InvocableVariable
        public String Input_cpltNom;
        @InvocableVariable
        public String Input_cpltVille;
        @InvocableVariable
        public String Input_cpltVoie;
        @InvocableVariable
        public String Input_CreatedBy;
        @InvocableVariable
        public String Input_critereEnvoiCompte;
        @InvocableVariable
        public String Input_dateNaissanceTitulaire1;
        @InvocableVariable
        public String Input_dateNaissanceTitulaire3;
        @InvocableVariable
        public String Input_dateNaissanceTitulaire2;
        @InvocableVariable
        public String Input_dateNaissanceTitulaire4;
        @InvocableVariable
        public String Input_descrNec;
        @InvocableVariable
        public String Input_eFacture;
        @InvocableVariable
        public String Input_email;
        @InvocableVariable
        public String Input_emailDupli1;
        @InvocableVariable
        public String Input_emailDupli2;
        @InvocableVariable
        public String Input_emailDupli3;
        @InvocableVariable
        public String Input_emailDupliO;
        @InvocableVariable
        public String Input_Id;
        @InvocableVariable
        public String Input_idRap;
        @InvocableVariable
        public String Input_inscritEnligne;
        @InvocableVariable
        public String Input_lieuNaissanceTitulaire1;
        @InvocableVariable
        public String Input_lieuNaissanceTitulaire2;
        @InvocableVariable
        public String Input_lieuNaissanceTitulaire3;
        @InvocableVariable
        public String Input_lieuNaissanceTitulaire4;
        @InvocableVariable
        public String Input_majAdresse;
        @InvocableVariable
        public String Input_modeContact;
        @InvocableVariable
        public String Input_nom;
        @InvocableVariable
        public String Input_NomService;
        @InvocableVariable
        public String Input_nomTitulaire1;
        @InvocableVariable
        public String Input_nomTitulaire2;
        @InvocableVariable
        public String Input_nomTitulaire3;
        @InvocableVariable
        public String Input_nomTitulaire4;
        @InvocableVariable
        public String Input_nonEligibleCoupure;
        @InvocableVariable
        public String InputNumeroEngagement;
        @InvocableVariable
        public String Input_numSeul;
        @InvocableVariable
        public String Input_origine;
        @InvocableVariable
        public String Input_prenom;
        @InvocableVariable
        public String Input_SiretPaiementCP;
        @InvocableVariable
        public String Input_statutOccupant;
        @InvocableVariable
        public String Input_supTel1;
        @InvocableVariable
        public String Input_supTel2;
        @InvocableVariable
        public String Input_supTel3;
        @InvocableVariable
        public String Input_telBureau;
        @InvocableVariable
        public String Input_telFixe;
        @InvocableVariable
        public String Input_telMob;
        @InvocableVariable
        public String Input_typeInscription;
        @InvocableVariable
        public String Input_typePortail;
        @InvocableVariable
        public String Input_typeResidence;
        @InvocableVariable
        public String Input_typeSite;
        @InvocableVariable
        public String Input_ville;
        @InvocableVariable
        public String Input_voie;
        @InvocableVariable
        public String Input_voieSeul;
        @InvocableVariable
        public String RecordId;

        // DFF Fields
        @InvocableVariable
        public String input_ReferenceAcheteur;
        @InvocableVariable
        public String input_ReferenceProjet;
        @InvocableVariable
        public String input_ReferenceContrat;
        @InvocableVariable
        public String input_TypeContrat;
        @InvocableVariable
        public String input_ReferenceBonCommande;
        @InvocableVariable
        public String input_NumeroOrdreVente;
        @InvocableVariable
        public String input_ReferenceAppelOffresLot;
        @InvocableVariable
        public String input_IdentifiantObjetFacture;
        @InvocableVariable
        public String input_ReferenceComptableAcheteur;
        @InvocableVariable
        public String input_CodeRoutageAcheteur;
        @InvocableVariable
        public String input_IdentifiantAdressage;
        @InvocableVariable
        public String input_TypeEnvoieDff;
        @InvocableVariable
        public Boolean  input_PresenceAnnuairePpf; 
        @InvocableVariable
        public Boolean input_MailingEinvoicing;
        @InvocableVariable
        public String input_NumeroTvaIntracommunautaire;
        @InvocableVariable
        public String input_IdFiscal;
        @InvocableVariable
        public String input_SegmentClient;
        @InvocableVariable
        public Boolean input_ClientEnCoursImmatriculation;
        @InvocableVariable
        public String input_PaysActeur;
        @InvocableVariable
        public String input_AdresseMailCommFacture;
        @InvocableVariable
        public Boolean input_EntrepriseSansSiret;
        @InvocableVariable
        public String input_ODYActeurAdresseA;
        @InvocableVariable
        public String input_ODYActeurPayeur;
        @InvocableVariable
        public String Input_id_Acteur;
        @InvocableVariable
        public Boolean input_isChangedClassClient;
    }
}