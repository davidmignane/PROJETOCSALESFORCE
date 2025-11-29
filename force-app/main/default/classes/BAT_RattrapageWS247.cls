/**
 * @description       :
 * @author            : Ariane TANGUY
 * @group             :
 * @last modified on  : 10-14-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 * 24/10/2024 - sbh - 367676 [TECH] Retravailler les flow autour de la création d'un dossier
 * 29/10/2024 - ATA - 368421 - Doublon de dossiers dûs au 24/7
 * 10/12/2024 - DD - 374557 - Synchroniser les demandes une fois que le batch de rattrapage a rejoué les EF
 * 03/02/2025 - IJA - 364424/374654 - Parcours Siret 24/7
 * DD - 17/04/2025 - 380361  - Fiabilisation 24/7 Parcours Prospect
 * 30/04/2025 - DD - 374898 - Contourner le RAP lorsque indisponible
 * 02/09/2025 - DD - 385579 - Améliorer la robustesse du batch de rattrapage
 * 02/09/2025 - DD - 385211 -  Evol parcours souscption Demande MPA
 **/
public without sharing class BAT_RattrapageWS247 implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    
    public String parcours;
    
    public Map<String, String> nafMap;
    public Map<String, String> CatgJuridiqueMap;
    public Map<String, String> segmentationMap;
    public Map<String, Map<String, String>> SegmentationGCMap;
    public Map<String, String> PublicPriveMap;
    
    public BAT_RattrapageWS247(String p) {
        parcours = p;
    }
    
    public Database.querylocator start(Database.BatchableContext bc){
        System.debug(' ### parcours' +parcours);
        // Check whether there's already a similar batch running 
        List<AsyncApexJob> processingJobList = [SELECT Id
                                                FROM AsyncApexJob 
                                                WHERE Status = 'Processing' 
                                                AND ApexClass.Name = 'BAT_RattrapageWS247' 
                                                AND JobType = 'BatchApex'];
        
        //Sirene
        if(parcours == 'Sirene'){
            
            nafMap = new Map<String, String>();
            segmentationMap = new Map<String, String>();
            CatgJuridiqueMap = new Map<String, String>();
            PublicPriveMap = new Map<String, String>();
            SegmentationGCMap = new Map<String, Map<String, String>>();
            
            List<Transcodification__c> transcoList = [SELECT id, input1__c, output1__c, output2__c
                                                      FROM Transcodification__c 
                                                      WHERE Type__c = 'SegmentationCodeNaf'];
            
            List<Transcodification__c> transcoListJuridique = [SELECT id, input1__c,output1__c, output2__c
                                                               FROM Transcodification__c 
                                                               WHERE Type__c = 'CatJuridiquePublicPrive'];
            
            List<Transcodification__c> transcoListSegmentation = [SELECT id, input1__c,input2__c,output1__c, output2__c
                                                                  FROM Transcodification__c 
                                                                  WHERE Type__c = 'NafPmSegmentationGc'];
            
            for(Transcodification__c t : transcoList){
                nafMap.put(t.input1__c, t.output2__c);
                segmentationMap.put(t.input1__c, t.output1__c);
            }
            for(Transcodification__c t : transcoListJuridique){
                CatgJuridiqueMap.put(t.input1__c, t.output1__c);
                PublicPriveMap.put(t.input1__c, t.output2__c);
            }
            for (Transcodification__c t : transcoListSegmentation) {
                String input1 = t.input1__c;
                String input2 = t.input2__c;
                String output1 = t.output1__c;
                if (!SegmentationGCMap.containsKey(input1)) {
                    SegmentationGCMap.put(input1, new Map<String, String>());
                }
                SegmentationGCMap.get(input1).put(input2, output1);
            }
        }
        
        String query = 'SELECT id, DonneesParcours__c, Etape__c, Statut__c,RecordId__c'+
            ' FROM DonneeParcours__c' +
            ' WHERE Statut__c = \'KO\'' +
            ' AND Parcours__c = \'' + parcours + '\'  ORDER BY CreatedDate desc';
        DonneeParcours__c[] dpc = [SELECT Statut__c FROM DonneeParcours__c WHERE Parcours__c=: parcours];
        System.debug('###### dpc '+dpc);
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<DonneeParcours__c> dpList){
        System.debug('############# execute test '+dpList);
        // Prospect
        List<EntiteFacturation__c> EFToUpdateList = new List<EntiteFacturation__c>();
        List<Site__c> siteToUpsertList = new List<Site__c>();
        
        // Index
        List<Case> caseListToUpdate =  new List<Case>();
        
        // DiagAss
        Case caseRecordDiagAss =  new Case();
        
        // Shared variables
        EtatWebService__c EWSToUpdate = new EtatWebService__c();
        Boolean outputEWSChanged = FALSE;
        // diagass
        Boolean DiagAssNewEF = FALSE;
        OrgWideEmailAddress wideAdress =  [SELECT Id, Address, DisplayName FROM OrgWideEmailAddress WHERE  DisplayName = 'Votre service assainissement' limit 1];
        
        //Sirene
        Map<Id, Account> accountsToUpdateMap = new Map<Id, Account>();
        
        // Loop through the DP
        for(DonneeParcours__c d : dpList){
            // Get the saved data
            Map<String, Object> dpMap = (Map<String, Object>)JSON.deserializeUntyped(d.DonneesParcours__c);
            dpMap.put('callFromBatch', TRUE);
            
            // PROSPECT
            if(parcours == 'Prospect'){
                
                // TODO - REWORK
                dpMap.put('Etape', d.Etape__c);
                dpMap.put('CallFromApex', 'BATCH247');
                
                Flow.Interview.CUST_ALF028_WSParcoursProspect f = new Flow.Interview.CUST_ALF028_WSParcoursProspect(dpMap);
                f.start();
                if(String.valueOf(f.getVariableValue('Statut')) == 'OK' &&
                String.valueOf(f.getVariableValue('RetourWS007')) == NULL){
                    if(String.valueOf(dpMap.get('CreationCompte')) == 'N'){
                        Site__c siteRecordUpdate = [SELECT Id
                                                    FROM Site__c
                                                    WHERE CompteClient__c =: String.valueOf(dpMap.get('AccountId'))
                                                    AND   ODYSiteID__c  = null
                                                    AND   TECH_SynchroStatus__c = 'CallRap247'
                                                    LIMIT 1
                                                    ];
                        if(siteRecordUpdate != null){
                            siteRecordUpdate.Tech_SynchroStatus__c = 'OK';
                            siteRecordUpdate.ODYSiteID__c = String.valueOf(f.getVariableValue('IdSite'));
                            siteRecordUpdate.CodeAdresseRAP__c = String.valueOf(f.getVariableValue('IdRapSite'));
                            siteToUpsertList.add(siteRecordUpdate);
                        }
                    }
                    else {
                        
                        // Update the EF ODYActeurID__c = NULL
                        List<EntiteFacturation__c> efList = [SELECT id,CodeAdresseRAP__c
                                                            FROM EntiteFacturation__c
                                                            WHERE  ODYCompteID__c =: String.valueOf(dpMap.get('IdCompte'))
                                                            AND CompteClient__c =: String.valueOf(dpMap.get('AccountId'))];
                        if(efList.size() > 1 || efList.size() == 0){
                            continue;
                        }
                        efList[0].ODYActeurID__c = String.valueOf(f.getVariableValue('IdActeur'));
                        efList[0].ODYCompteID__c = String.valueOf(f.getVariableValue('IdCompte'));
                        efList[0].TECH_Bypass__c = true;
                            if(efList[0].CodeAdresseRAP__c == null){
                                efList[0].CodeAdresseRAP__c = String.valueOf(f.getVariableValue('IdRapEF'));
                            }
                            Try{
                                Site__c siteRecord = [SELECT Id
                                                FROM Site__c
                                                WHERE CompteClient__c =: String.valueOf(dpMap.get('AccountId'))
                                                AND   ODYSiteID__c  = null
                                                AND   TECH_SynchroStatus__c = 'CallRap247'
                                                LIMIT 1
                                            ];
                                if(siteRecord != null){
                                    siteRecord.Tech_SynchroStatus__c = 'OK';
                                    siteRecord.ODYSiteID__c = String.valueOf(f.getVariableValue('IdSite'));
                                    siteRecord.CodeAdresseRAP__c = String.valueOf(f.getVariableValue('IdRapSite'));
                                    siteToUpsertList.add(siteRecord);
                                }
                            } catch( Exception e){
                                
                            }
                            
                        EFToUpdateList.add(efList[0]);
                        
                        List<Case> casesToUpdate =  [SELECT Id,ODYActeurID__c,ODYCompteID__c,EntiteDeFacturationDemande__c,Tech_SynchroStatus__c 
                                            FROM Case
                                            WHERE ODYActeurID__c = null
                                            AND ODYCompteID__c = null
                                            AND EntiteDeFacturationDemande__c =: efList[0].Id ];
                        if(casesToUpdate.size() > 0){
                            for(Case c : casesToUpdate){
                                c.ODYActeurID__c = String.valueOf(f.getVariableValue('IdActeur'));
                                c.ODYCompteID__c = String.valueOf(f.getVariableValue('IdCompte'));
                                if(c.Tech_SynchroStatus__c == 'KO'){
                                    c.Tech_SynchroStatus__c = 'A synchroniser';
                                }
                                caseListToUpdate.add(c);
                            }
                        }
                    }
                    d.Statut__c = 'OK';
                } else {
                    if(d.Etape__c == 'WS007' && String.valueOf(f.getVariableValue('Etape')) == 'WS008'){
                        List<EntiteFacturation__c> efList2 = [SELECT id,CodeAdresseRAP__c
                                                            FROM EntiteFacturation__c
                                                            WHERE  ODYCompteID__c =: String.valueOf(dpMap.get('IdCompte'))
                                                            AND CompteClient__c =: String.valueOf(dpMap.get('AccountId'))];
                        if(efList2.size() > 1 || efList2.size() == 0){
                            continue;
                        }
                        efList2[0].ODYActeurID__c = String.valueOf(f.getVariableValue('IdActeur'));
                        efList2[0].ODYCompteID__c = String.valueOf(f.getVariableValue('IdCompte'));
                        efList2[0].TECH_Bypass__c = true;
                        EFToUpdateList.add(efList2[0]);

                         Try{
                                Site__c siteRecord = [SELECT Id
                                                FROM Site__c
                                                WHERE CompteClient__c =: String.valueOf(dpMap.get('AccountId'))
                                                AND   ODYSiteID__c  = null
                                                AND   TECH_SynchroStatus__c = 'CallRap247'
                                                LIMIT 1
                                            ];
                                if(siteRecord != null){
                                    siteRecord.Tech_SynchroStatus__c = 'OK';
                                    siteRecord.ODYSiteID__c = String.valueOf(f.getVariableValue('IdSite'));
                                    siteRecord.CodeAdresseRAP__c = String.valueOf(f.getVariableValue('IdRapSite'));
                                    siteToUpsertList.add(siteRecord);
                                }
                            } catch( Exception e){
                                
                            }

                        d.put('Etape__c','WS008');
                        dpMap.put('IdCompte',String.valueOf(f.getVariableValue('IdCompte')));
                        dpMap.put('IdActeur',String.valueOf(f.getVariableValue('IdActeur')));
                        dpMap.put('IdSite',String.valueOf(f.getVariableValue('IdSite')));
                        d.DonneesParcours__c = JSON.serialize(dpMap);
                    } if(d.Etape__c == 'RAP' && String.valueOf(f.getVariableValue('Etape')) == 'RAP') {
                        if(String.valueOf(dpMap.get('NewAdresseEF')) == 'false' && String.valueOf(dpMap.get('CallCapAdresseEF')) == 'true' && String.valueOf(f.getVariableValue('OutputRapEF')) == 'OK' ){
                            List<String> EFKeys = new List<String>{
                                    'IdRapEF','VilleEF','ComplementNomEF','ComplementVilleEF',
                                    'ComplementVoieEF','CodePostalEF','InseeEF','MatriculeHexaviaEF'
                                };
                                for (String key : EFKeys) {
                                    dpMap.put(key, String.valueOf(f.getVariableValue(key)));
                                }
                                dpMap.put('NewAdresseEF','true');
                            d.DonneesParcours__c = JSON.serialize(dpMap);
                        }
                        // add Etape Rap
                    } if (d.Etape__c == 'RAP' && String.valueOf(f.getVariableValue('Etape')) == 'WS007'){
                        // add Etape WS007

                        if(String.valueOf(dpMap.get('NewAdresseEF')) == 'false' && String.valueOf(dpMap.get('CallCapAdresseEF')) == 'true' ){
                            dpMap.put('NewAdresseEF','true');
                            dpMap.put('IdRapEF',String.valueOf(f.getVariableValue('IdRapEF')));
                            dpMap.put('VilleEF',String.valueOf(f.getVariableValue('VilleEF')));
                            dpMap.put('ComplementNomEF',String.valueOf(f.getVariableValue('ComplementNomEF')));
                            dpMap.put('ComplementVilleEF',String.valueOf(f.getVariableValue('ComplementVilleEF')));
                            dpMap.put('ComplementVoieEF',String.valueOf(f.getVariableValue('ComplementVoieEF')));
                            dpMap.put('CodePostalEF',String.valueOf(f.getVariableValue('CodePostalEF')));
                            dpMap.put('InseeEF',String.valueOf(f.getVariableValue('InseeEF')));
                            dpMap.put('MatriculeHexaviaEF',String.valueOf(f.getVariableValue('MatriculeHexaviaEF')));
                        }
                        if(String.valueOf(dpMap.get('NewAdresseSite')) == 'false' && String.valueOf(dpMap.get('CallCapAdresseSite')) == 'true' ){
                            dpMap.put('NewAdresseSite','true');
                            dpMap.put('IdRapSite',String.valueOf(f.getVariableValue('IdRapSite')));
                            dpMap.put('VilleSite',String.valueOf(f.getVariableValue('VilleSite')));
                            dpMap.put('ComplementNomSite',String.valueOf(f.getVariableValue('ComplementNomSite')));
                            dpMap.put('ComplementVilleSite',String.valueOf(f.getVariableValue('ComplementVilleSite')));
                            dpMap.put('ComplementVoieSite',String.valueOf(f.getVariableValue('ComplementVoieSite')));
                            dpMap.put('CodePostalSite',String.valueOf(f.getVariableValue('CodePostalSite')));
                            dpMap.put('InseeSite',String.valueOf(f.getVariableValue('InseeSite')));
                            dpMap.put('MatriculeHexaviaSite',String.valueOf(f.getVariableValue('MatriculeHexaviaSite')));
                        }
                        d.put('Etape__c','WS007');
                        d.DonneesParcours__c = JSON.serialize(dpMap);
                    }
                }
                
                // Get flow outputs
                EWSToUpdate = (EtatWebService__c)(f.getVariableValue('EtatWebService'));
                outputEWSChanged  = (Boolean)(f.getVariableValue('isEWSUpdated'));
            }
            
            if(parcours == 'Depart'){
                // TODO - REWORK
                dpMap.put('Etape', d.Etape__c);
                Flow.Interview.CUST_ALF031_WS_ParcoursDepart f = new Flow.Interview.CUST_ALF031_WS_ParcoursDepart(dpMap);
                f.start();
                if(String.valueOf(f.getVariableValue('output_Etape')) == 'WS011'){
                    if(String.valueOf(f.getVariableValue('output_StatusWS')) == 'OK'){
                        if(!! ((Boolean)f.getVariableValue('Is_update_EF')) ){
                            // update an EF
                            EFToUpdateList.add(updateEF(dpMap, f));
                        }
                        
                        // Update a case
                        caseListToUpdate.add(UpdateCase(dpMap,'Depart','',''));
                        //Maj DP
                        d.Statut__c = 'OK';
                    }
                }
                
                // Get flow outputs
                EWSToUpdate = (EtatWebService__c)(f.getVariableValue('output_EWS_Record'));
                if( f.getVariableValue('output_EWS_Record') != null) {
                    outputEWSChanged  = (Boolean)(f.getVariableValue('output_IsChangedEWS'));
                }
            }
            
            // DEPOSE D'INDEX
            if(parcours == 'DeposeIndex'){
                
                dpMap.put('input_Etape', d.Etape__c);
                Flow.Interview.CUST_ALF030_WSParcoursD_poseIndex myFlow = new Flow.Interview.CUST_ALF030_WSParcoursD_poseIndex(dpMap);
                myFlow.start();
                if(String.valueOf(myFlow.getVariableValue('output_Etape')) == 'WS004'){
                    if(String.valueOf(myFlow.getVariableValue('output_StatusWS')) == 'OK' && String.valueOf(myFlow.getVariableValue('output_techCodeRetour')) == '1'){
                        if(String.valueOf(myFlow.getVariableValue('output_TechSynchroStatus')) == 'OK'){
                            caseListToUpdate.add(createCase(dpMap, myFlow));
                            //Maj DP
                            d.Statut__c = 'OK';
                        } else {
                            if(String.valueOf(myFlow.getVariableValue('output_Etape')) == 'WS004' && d.Etape__c == 'WS009'){
                                d.put('Etape__c','WS004');
                            }
                            caseListToUpdate.add(UpdateCase(dpMap,
                            'DeposeIndex',
                            '',
                            String.valueOf(myFlow.getVariableValue('output_log_message_retour'))));
                        }
                        
                    } else {
                        if(String.valueOf(myFlow.getVariableValue('output_Etape')) == 'WS004' && d.Etape__c == 'WS009'){
                            d.put('Etape__c','WS004');
                        }
                        Case caseRecord =  UpdateCase(dpMap,
                        'DeposeIndex',
                        '',
                        String.valueOf(myFlow.getVariableValue('output_log_message_retour')));
                        caseRecord.Tech_SynchroStatus247__c = TRUE;
                        caseListToUpdate.add(caseRecord);
                    }
                }
                if(String.valueOf(myFlow.getVariableValue('output_Etape')) == 'WS009'){
                    System.debug('testt etawebservice'+(EtatWebService__c)(myFlow.getVariableValue('output_EWS_Record')));
                }
                EWSToUpdate = (EtatWebService__c)(myFlow.getVariableValue('output_EWS_Record'));
                outputEWSChanged  = (Boolean)(myFlow.getVariableValue('output_IsChangedEWS'));
            }
            
            // Parcours Arrivée
            if(parcours == 'Arrivee'){
                dpMap.put('input_Etape', d.Etape__c);
                
                Flow.Interview.CUST_ALF032_ParcoursArriveeClient myFlow = new Flow.Interview.CUST_ALF032_ParcoursArriveeClient(dpMap);
                myFlow.start();
                Site__c siteRecord = new Site__c();
                String techSource = '';
                if(String.valueOf(myFlow.getVariableValue('output_Etape')) == 'WS016'){
                    if(String.valueOf(myFlow.getVariableValue('output_StatusWS')) == 'OK'){
                        // Update case
                        caseListToUpdate.add(UpdateCase(dpMap,'Arrivee','',''));
                        // Update Site
                        siteToUpsertList.add(updateSite(dpMap,'Arrivee'));
                        
                        if((String)dpMap.get('input_ModeDePaiementChoix') == (String)dpMap.get('input_PrelevementAEcheance')){
                            techSource = 'PE';
                        }
                        else if((String)dpMap.get('input_ModeDePaiementChoix') == (String)dpMap.get('input_PrelevementMensuel')){
                            techSource = 'PM';
                        }
                        System.debug('techSource'+techSource);
                        if(!String.isBlank(techSource)){
                            caseListToUpdate.add(createCaseArrivee(dpMap, myFlow,techSource));
                        }
                        //Maj DP
                        d.Statut__c = 'OK';
                        
                        System.debug('Arrivée');
                        System.debug(' d.Statut__c'+ d.Statut__c);
                    }
                    else {
                        if(d.Etape__c == 'WS017'){
                            dpMap.put('input_WS016_Rum',String.valueOf(myFlow.getVariableValue('input_WS019_Rum')));
                            d.put('Etape__c','WS016');
                        }
                        if(d.Etape__c == 'WS018'){
                            dpMap.put('input_WS016_Rum',String.valueOf(myFlow.getVariableValue('input_WS019_Rum')));
                            d.put('Etape__c','WS016');
                        }
                        if(d.Etape__c == 'WS019' ){
                            dpMap.put('input_WS016_Rum',String.valueOf(myFlow.getVariableValue('input_WS019_Rum')));
                            d.put('Etape__c','WS016');
                        }
                        dpMap.put('input_WS016_IdCompte',String.valueOf(myFlow.getVariableValue('input_WS016_IdCompte')));
                        dpMap.put('input_WS017_OdyCompteIdMandat',String.valueOf(myFlow.getVariableValue('input_WS017_OdyCompteIdMandat')));
                        dpMap.put('input_WS018_OdyCompteIdMandat',String.valueOf(myFlow.getVariableValue('input_WS018_OdyCompteIdMandat')));
                        dpMap.put('input_WS019_IdCompte',String.valueOf(myFlow.getVariableValue('input_WS019_Ruminput_WS019_IdCompte')));
                        d.DonneesParcours__c = JSON.serialize(dpMap);
                    }
                }
                if(d.Etape__c == 'WS017' && (String.valueOf(myFlow.getVariableValue('output_Etape')) == 'WS018' || String.valueOf(myFlow.getVariableValue('output_Etape')) == 'WS019')){
                    if(String.valueOf(myFlow.getVariableValue('output_Etape')) == 'WS018'){
                        d.put('Etape__c','WS018');
                    }
                    if(String.valueOf(myFlow.getVariableValue('output_Etape')) == 'WS019'){
                        dpMap.put('input_WS019_Rum',String.valueOf(myFlow.getVariableValue('input_WS019_Rum')));
                        d.put('Etape__c','WS019');
                    }
                        dpMap.put('input_WS016_IdCompte',String.valueOf(myFlow.getVariableValue('input_WS016_IdCompte')));
                        dpMap.put('input_WS017_OdyCompteIdMandat',String.valueOf(myFlow.getVariableValue('input_WS017_OdyCompteIdMandat')));
                        dpMap.put('input_WS018_OdyCompteIdMandat',String.valueOf(myFlow.getVariableValue('input_WS018_OdyCompteIdMandat')));
                        dpMap.put('input_WS019_IdCompte',String.valueOf(myFlow.getVariableValue('input_WS019_Ruminput_WS019_IdCompte')));
                    d.DonneesParcours__c = JSON.serialize(dpMap);
                }
                if(d.Etape__c == 'WS018' && String.valueOf(myFlow.getVariableValue('output_Etape')) == 'WS019'){
                    dpMap.put('input_WS019_Rum',String.valueOf(myFlow.getVariableValue('input_WS019_Rum')));
                    d.put('Etape__c','WS019');
                    dpMap.put('input_WS016_IdCompte',String.valueOf(myFlow.getVariableValue('input_WS016_IdCompte')));
                    dpMap.put('input_WS017_OdyCompteIdMandat',String.valueOf(myFlow.getVariableValue('input_WS017_OdyCompteIdMandat')));
                    dpMap.put('input_WS018_OdyCompteIdMandat',String.valueOf(myFlow.getVariableValue('input_WS018_OdyCompteIdMandat')));
                    dpMap.put('input_WS019_IdCompte',String.valueOf(myFlow.getVariableValue('input_WS019_Ruminput_WS019_IdCompte')));
                    d.DonneesParcours__c = JSON.serialize(dpMap);
                }
                EWSToUpdate = (EtatWebService__c)(myFlow.getVariableValue('output_EWS_Record'));
                outputEWSChanged  = (Boolean)(myFlow.getVariableValue('output_IsChangedEWS'));
            }
            
            //DiagAss
            if(parcours == 'DiagAss'){
                dpMap.put('InputEtape', d.Etape__c);
                
                Flow.Interview.CUST_ALF033_WSParcoursDiagAss myFlow = new Flow.Interview.CUST_ALF033_WSParcoursDiagAss(dpMap);
                myFlow.start();
                if(String.valueOf(myFlow.getVariableValue('output_Etape')) == 'WS004'){
                    if(String.valueOf(myFlow.getVariableValue('output_StatusWS')) == 'OK'){
                        if(String.valueOf(myFlow.getVariableValue('output_TechSynchroStatu')) == 'OK'){
                            Case demande = [SELECT id, 
                                            Account.ODY_Acteur_ID__c, 
                                            CodeTypeInterventionG2__c, CommentaireInterne__c, 
                                            Contact.Account.Id, Contact.Email, Contact.FirstName, Contact.Phone, Contact.LastName, 
                                            Contact.Name, Contact.Salutation, Contact.TelephoneEtranger__c,
                                            CreatedDate, DateDebutPeriodeTarifaire__c, DateActualisationTarifaire__c, Description, 
                                            EntiteDeFacturationDemande__r.ODYActeurID__c, EntiteDeFacturationDemande__r.ODYCompteID__c,
                                            LibelleCertificat__c, LogementAlimenteEnEau__c, Nature__c, 
                                            ODYActeurID__c, ODYCompteID__c, ODYDossierID__c, ODYSiteID__c, PrixHTCertificat__c, PrixTTCCertificat__c, Site__c, 
                                            Site__r.AdresseComplement__c, Site__r.AdresseComplement2__c, Site__r.AdresseComplement3__c, Site__r.AdresseComplement4__c, 
                                            Site__r.CodeAdresseRAP__c, Site__r.CodePostal__c, Site__r.CodeInsee__c, Site__r.EtageAppartement__c, 
                                            Site__r.JardinPiscine__c, Site__r.MatriculeVoieHexavia__c, Site__r.NombrePiecesEau__c, 
                                            Site__r.ODYSiteID__c, Site__r.Name, Site__r.NomVoie__c, Site__r.NumVoie__c, Site__r.Pays__c, 
                                            Site__r.SurfaceLogement__c, Site__r.TypeSite__c, Site__r.Ville__c,
                                            Soustype__c, ssType__c, Type, TypeDemandeur__c, 
                                            TypologieDemande__r.Type__c, TypologieDemande__r.SousType__c, TypologieDemande__r.SsType__c
                                            FROM Case 
                                            WHERE id  =: (String)dpMap.get('InputDemande_Id') ];
                            
                            // maj site
                            if((Boolean)(myFlow.getVariableValue('Input_EF_Compte'))){
                                //maj EF
                                EFToUpdateList.add(createEF(dpMap, myFlow,demande));
                            }
                            if((Boolean)(myFlow.getVariableValue('Input_IdSiteOdyConnu')) == false){
                                // maj site
                                Site__c siteRecord = new Site__c();
                                siteRecord.Id = demande.Site__r.Id;
                                siteRecord.CodeAdresseRAP__c = String.valueOf(myFlow.getVariableValue('output_IdRapOdyRAP'));
                                siteRecord.CodeInsee__c = (String)dpMap.get('InputCodeInsee_WS008');
                                siteRecord.Name = (String)dpMap.get('Input_SiteName');
                                siteRecord.ODYSiteID__c = String.valueOf(myFlow.getVariableValue('Input_ODYSITEId_MajSite'));
                                siteToUpsertList.add(siteRecord);
                            }
                            //Maj demande
                            caseRecordDiagAss.ODYDossierID__c = String.valueOf(myFlow.getVariableValue('output_OdyDossie'));
                            caseRecordDiagAss.Id = demande.Id;
                            caseRecordDiagAss.Tech_SynchroStatus__c = String.valueOf(myFlow.getVariableValue('output_TechSynchroStatu'));
                            
                            if((Boolean)(myFlow.getVariableValue('Input_IdSiteOdyConnu'))){
                                caseRecordDiagAss.ODYSiteID__c = demande.Site__r.ODYSiteID__c;
                            } else {
                                caseRecordDiagAss.ODYSiteID__c = String.valueOf(myFlow.getVariableValue('Input_ODYSITEId_MajSite'));
                            }
                            if((Boolean)(myFlow.getVariableValue('Input_EF_Compte'))){
                                caseRecordDiagAss.ODYActeurID__c = String.valueOf(myFlow.getVariableValue('Input_EFODYActeur'));
                                caseRecordDiagAss.ODYCompteID__c = String.valueOf(myFlow.getVariableValue('Input_EFODYCompte'));
                                DiagAssNewEF = true;
                            } else {
                                caseRecordDiagAss.ODYActeurID__c = (String)dpMap.get('Input_EFODYActeur');
                                caseRecordDiagAss.ODYCompteID__c = (String)dpMap.get('Input_EFODYCompte');
                            }
                            d.Statut__c = 'OK';
                            sendEmailDiagAss(demande,String.valueOf(myFlow.getVariableValue('output_OdyDossie')),wideAdress);
                        }else {
                            
                            if(d.Etape__c == 'RAP' || d.Etape__c == 'WS007' || d.Etape__c == 'WS008'){
                                d.put('Etape__c', 'WS004');
                                List<String> commonKeys = new List<String>{
                                    'InputCmpVoie_WS007','InputVille_WS007','InputIdRap_WS007','InputCodeInsee_WS008',
                                    'InputRUE_WS007','Input_cpltVoie_WS008','InputIdRap_WS008','output_IdRapOdyRAP',
                                    'Input_EFODYActeur','Input_EFODYCompte','Input_ODYSITEId_MajSite',
                                    'output_IdCompteOdyWS007','output_IdActeurOdyWS007'
                                };
                                for (String key : commonKeys) {
                                    dpMap.put(key, String.valueOf(myFlow.getVariableValue(key)));
                                }
                                d.DonneesParcours__c = JSON.serialize(dpMap);
                            }
                            // Update case
                            caseListToUpdate.add(UpdateCase(dpMap,
                            'DiagAss',
                            '',
                            String.valueOf(myFlow.getVariableValue('output_messageSynchro'))));
                        }
                        
                    } else {
                        if(d.Etape__c == 'RAP' || d.Etape__c == 'WS007' || d.Etape__c == 'WS008'){
                            d.put('Etape__c', 'WS004');
                            List<String> commonKeys = new List<String>{
                                'InputCmpVoie_WS007','InputVille_WS007','InputIdRap_WS007','InputCodeInsee_WS008',
                                'InputRUE_WS007','Input_cpltVoie_WS008','InputIdRap_WS008','output_IdRapOdyRAP',
                                'Input_EFODYActeur','Input_EFODYCompte','Input_ODYSITEId_MajSite',
                                'output_IdCompteOdyWS007','output_IdActeurOdyWS007'
                            };
                            for (String key : commonKeys) {
                                dpMap.put(key, String.valueOf(myFlow.getVariableValue(key)));
                            }
                            d.DonneesParcours__c = JSON.serialize(dpMap);
                        }
                        caseListToUpdate.add(UpdateCase(dpMap,
                        'DiagAss',
                        '',
                        String.valueOf(myFlow.getVariableValue('output_messageSynchro'))));
                    }
                }
                else {
                    // add change RAP
                    if(d.Etape__c == 'RAP'){
                        String outputEtape = String.valueOf(myFlow.getVariableValue('output_Etape'));
                        if (outputEtape == 'WS007' || outputEtape == 'WS008') {
                            // Variables communes aux deux étapes
                            List<String> commonKeys = new List<String>{
                                'InputCmpVoie_WS007','InputVille_WS007','InputIdRap_WS007','InputCodeInsee_WS008',
                                'InputRUE_WS007','Input_cpltVoie_WS008','InputIdRap_WS008','output_IdRapOdyRAP'
                            };
                            
                            for (String key : commonKeys) {
                                dpMap.put(key, String.valueOf(myFlow.getVariableValue(key)));
                            }
                            
                            if (outputEtape == 'WS007') {
                                d.put('Etape__c', 'WS007');
                                d.DonneesParcours__c = JSON.serialize(dpMap);
                            }
                            else
                            if (outputEtape == 'WS008') {
                                // Variables spécifiques à WS008
                                List<String> ws008Keys = new List<String>{
                                    'Input_EFODYActeur','Input_EFODYCompte','Input_ODYSITEId_MajSite',
                                    'output_IdCompteOdyWS007','output_IdActeurOdyWS007'
                                };
                                
                                for (String key : ws008Keys) {
                                    dpMap.put(key, String.valueOf(myFlow.getVariableValue(key)));
                                }
                                d.put('Etape__c','WS008');
                                d.DonneesParcours__c = JSON.serialize(dpMap);
                            }
                        }
                    }
                    Case caseRecord =  UpdateCase(dpMap,
                    'DiagAss','',
                    String.valueOf(myFlow.getVariableValue('output_messageSynchro')));
                    caseRecord.Tech_SynchroStatus247__c = TRUE;
                    caseListToUpdate.add(caseRecord);
                    if(String.valueOf(myFlow.getVariableValue('output_StatusWS')) == 'OK'){
                        d.Statut__c = 'OK';
                    }
                }
                EWSToUpdate = (EtatWebService__c)(myFlow.getVariableValue('output_EWS_Record'));
                outputEWSChanged  = (Boolean)(myFlow.getVariableValue('output_IsChangedEWS'));
            }
            
            //Sirene
            if(parcours == 'Sirene'){
                //ews
                EWSToUpdate=[select Id, Sirene__c from EtatWebService__c order by CreatedDate desc limit 1];
                Flow.Interview.WS_001_Call_Siret_recherche_Etablisssement flow_ws001 = new Flow.Interview.WS_001_Call_Siret_recherche_Etablisssement(dpMap);
                flow_ws001.start();
                String responseCode_ws001 = String.valueOf(flow_ws001.getVariableValue('responseCode'));
                List<Account> accList = (List<Account>) flow_ws001.getVariableValue('CollectionEtablissement');
                outputEWSChanged  = false;
                Account acc= new Account();
                if  (responseCode_ws001.contains('401') || responseCode_ws001.contains('500') || responseCode_ws001.contains('503') ){
                    EWSToUpdate.Sirene__c=false;
                    outputEWSChanged  = true;
                }else if  (responseCode_ws001.contains('200') && accList!= null){
                    // update account status siret
                    if( accList.size()==1 ){
                        
                        // update account
                        acc.Id= d.RecordId__c;
                        acc.Name = accList[0].Name;
                        acc.EnseigneCommerciale__c = accList[0].EnseigneCommerciale__c;
                        acc.CodeNAF__c = accList[0].CodeNAF__c.remove('.');
                        acc.ActiviteJuridiqueNAF__c = nafMap.get(acc.CodeNAF__c);
                        acc.Segmentation__c = segmentationMap.get(acc.CodeNAF__c);
                        acc.Code_categorie_juridique__c = accList[0].Code_categorie_juridique__c;
                        acc.Categorie_juridique__c =  CatgJuridiqueMap.get(acc.Code_categorie_juridique__c);
                        acc.Public_prive__c = PublicPriveMap.get(acc.Code_categorie_juridique__c);
                        acc.Segmentation_GC__c=SegmentationGCMap.get(acc.CodeNAF__c).get(acc.Public_prive__c);
                        acc.Raison_sociale__c = accList[0].Raison_sociale__c;
                        acc.VerificationSiretisation__c = 'oui';
                        acc.SIRET__c=accList[0].siret__c;
                        accountsToUpdateMap.put(acc.Id, acc);
                    }else{
                        acc.Id= d.RecordId__c;
                        acc.SIRET__c=(String)dpMap.get('Input_siret');
                        acc.Statut_SIRET__c='A siretiser';
                        accountsToUpdateMap.put(acc.Id, acc);
                        d.Statut__c = 'OK';
                    }
                    //KO resolved: update DP status to OK  EWS to False
                    d.Statut__c = 'OK';
                }else{
                    acc.Id= d.RecordId__c;
                    acc.SIRET__c=(String)dpMap.get('Input_siret');
                    acc.Statut_SIRET__c='A siretiser';
                    accountsToUpdateMap.put(acc.Id, acc);
                    d.Statut__c = 'OK';
                }
            }
        }
        
        // PROSPECT
        // Get the site to update
        if(parcours == 'Prospect' || parcours == 'DiagAss' ){
            if(siteToUpsertList.size() > 0 ) {
                upsert siteToUpsertList;
            }
        }
        if(EFToUpdateList.size() > 0 ) {
            if(parcours == 'DiagAss'){
                insert EFToUpdateList;
            } else {
                upsert EFToUpdateList;
            }
        }
        
        // DiagAss
        if(caseRecordDiagAss.Id != null){
            if(DiagAssNewEF){
                EntiteFacturation__c  EF = [SELECT id, ODYCompteID__c, ODYActeurID__c 
                                            FROM EntiteFacturation__c 
                                            WHERE ODYCompteID__c =: caseRecordDiagAss.ODYCompteID__c 
                                            AND ODYActeurID__c =: caseRecordDiagAss.ODYActeurID__c 
                                            ORDER BY CreatedDate DESC
                                            LIMIT 1];
                caseRecordDiagAss.EntiteDeFacturationDemande__c = EF.Id;
            }
            caseRecordDiagAss.Message_de_synchronisation__c = '';
            update caseRecordDiagAss;
        }
        
        // INDEX
        if(caseListToUpdate.size() > 0 ) {
            upsert caseListToUpdate;
        }
        
        // SIRENE
        if (accountsToUpdateMap.size() > 0) {
            List<Account> accountToUpsertList = new List<Account>(accountsToUpdateMap.values());
            update accountToUpsertList;
        }
        
        //ALL
        upsert dpList;
        if(outputEWSChanged){
            upsert EWSToUpdate;
        }
    }
    
    public void finish(Database.BatchableContext bc){
        System.debug('##### BATCH DONE EXECUTING #####');
    }
    
    private Boolean sendEmailDiagAss(Case demande,String ODYDossierId,OrgWideEmailAddress wideAdress){
        
        Map<String, Object> inputMap =  new Map<String, Object>();
        inputMap.put('RecordCase', demande);
        inputMap.put('ODYDossierId', ODYDossierId);
        inputMap.put('WideAdresseRecord',wideAdress);
        Flow.Interview.SendEmailNotificationDiagAss myFlow = new Flow.Interview.SendEmailNotificationDiagAss(inputMap);
        myFlow.start();
        return true;
    }
    
    private EntiteFacturation__c createEF(Map<String, Object> dpMap, Flow.Interview.CUST_ALF033_WSParcoursDiagAss f, Case demande){
        
        EntiteFacturation__c EFRecord = new EntiteFacturation__c();
        EFRecord.ActeurEntreprise__c = (String)dpMap.get('InputTypeActeur_WS007');
        EFRecord.Civilite__c = (String)dpMap.get('InputCivilite_WS007');
        EFRecord.ClasseClient__c = (String)dpMap.get('InputClasseClient_WS007');
        EFRecord.CodePostal__c = (String)dpMap.get('IntputCP_WS007');
        EFRecord.Pays__c = (String)dpMap.get('InputCodePays_WS008');
        EFRecord.Ville__c = (String)dpMap.get('InputVille_WS007');
        EFRecord.MatriculeVoieHexavia__c = (String)dpMap.get('InputCodeHexavia_WS008');
        EFRecord.NomVoie__c = (String)dpMap.get('InputVoie_WS008');
        EFRecord.NumeroVoie__c = (String)dpMap.get('InputNumSeul_WS008');
        EFRecord.Name = (String)dpMap.get('InputNom_WS007');
        EFRecord.Mail__c = (String)dpMap.get('InputMail_WS007');
        EFRecord.ODYCompteID__c = String.valueOf(f.getVariableValue('Input_EFODYCompte'));
        EFRecord.ODYActeurID__c = String.valueOf(f.getVariableValue('Input_EFODYActeur'));
        EFRecord.CompteClient__c = demande.Contact.Account.Id;
        EFRecord.AdresseComplement2__c = demande.Site__r.AdresseComplement2__c;
        EFRecord.AdresseComplement3__c = demande.Site__r.AdresseComplement3__c;
        EFRecord.AdresseComplement4__c = demande.Site__r.AdresseComplement4__c;
        EFRecord.AdresseComplement__c = demande.Site__r.AdresseComplement__c;
        return EFRecord;
    }
    
    private Case createCase(Map<String, Object> dpMap, Flow.Interview.CUST_ALF030_WSParcoursD_poseIndex f){
        
        Case c = new Case(Id = (String)dpMap.get('input_IdRecordCase'),
        CommentaireInterne__c = (String)dpMap.get('input_DescriptionDemande'),
        Nature__c = (String)dpMap.get('input_NatureDemande'),
        Priority = (String)dpMap.get('input_PriorityDemande'),
        Soustype__c = (String)dpMap.get('input_SousTypeDemande'),
        Status = (String)dpMap.get('input_StatusDemande'),
        Subject = (String)dpMap.get('input_SubjectDemande'),
        Type = (String)dpMap.get('input_TypeDemande'),
        TypologieDemande__c = (String)dpMap.get('input_TypologieDemande'),
        ODYDossierID__c = String.valueOf(f.getVariableValue('output_OdyDossier')),
        Tech_SynchroStatus__c = String.valueOf(f.getVariableValue('output_TechSynchroStatus')));
        return c;
    }
    
    private Case createCaseArrivee(Map<String, Object> dpMap, Flow.Interview.CUST_ALF032_ParcoursArriveeClient f, String techSource){
        
        RecordType recordTypeIdDemandeOdyssee = [SELECT Id, Name 
                                                 FROM RecordType 
                                                 WHERE Name = 'Demande' 
                                                 LIMIT 1];
        
        TypeDemande__c td = new TypeDemande__c();
        if(techSource == 'PE'){
            td =  GetTypologieDemande('MPA Mensualisation Prélèvement - Prélèvement adhérer');
        } else if (techSource == 'PM'){
            td =  GetTypologieDemande('MPA Mensualisation Prélèvement - Mensualisation adhérer');
        }
        
        Case caseRecordOutput = (Case)(f.getVariableValue('output_Demande_Record'));
        
        Case c = new Case();
        c.RecordTypeId =recordTypeIdDemandeOdyssee.Id;
        c.AccountId = caseRecordOutput.AccountId;
        c.ContactId  = caseRecordOutput.ContactId;
        c.EntiteDeFacturationDemande__c = caseRecordOutput.EntiteDeFacturationDemande__c;
        c.PDSDemande__c = caseRecordOutput.PDSDemande__c;
        c.Site__c  = caseRecordOutput.Site__c;
        c.ODYActeurID__c = (String)(f.getVariableValue('odyCompteId'));
		c.ODYCompteID__c = (String)(f.getVariableValue('odyActeurId'));
		c.OdyPDSId__c = (String)(f.getVariableValue('odySiteId'));
		c.ODYSiteID__c = (String)(f.getVariableValue('odyPdsId'));
        c.CommentaireInterne__c = (String)dpMap.get('input_DescriptionDemande');
        c.Nature__c = 'Demande';
        c.Status = 'En cours de traitement';
        c.TECH_Source__c = techSource;
        c.TypologieDemande__c = td.Id;
        c.Type  = td.Type__c;
        c.Subject = td.Name;
        c.Soustype__c = td.SousType__c;
        c.Origin = caseRecordOutput.Origin;
        c.Tech_SynchroStatus__c = 'En retention';
        c.Tech_LastModifiedCommentByUserId__c  = (String)dpMap.get('input_TechUserId');
        return c;
    }
    
    private TypeDemande__c GetTypologieDemande( String name) {
        
        TypeDemande__c td = [SELECT ID, Name, Type__c, SousType__c, SsType__c
                             FROM TypeDemande__c 
                             WHERE Name = :name];
        return td;
    }
    
    private Case UpdateCase(Map<String, Object> dpMap,String parcours,String TechSynchro,String messageSynchro){
        
        Case caseRecord = new Case();
        
        if(parcours == 'Depart'){
            
            TypeDemande__c td =  GetTypologieDemande('DEP Départ Client - Départ client relevé confiance');
            caseRecord.Id = (String)dpMap.get('Input_idDemande');
            caseRecord.CommentaireInterne__c = (String)dpMap.get('input_description');
            caseRecord.Status = 'Clôturée Traitée sans contact sortant';
            caseRecord.Soustype__c = td.Soustype__c;
            caseRecord.Type = td.Type__c;
            caseRecord.TypologieDemande__c = td.Id;
            caseRecord.Subject = td.Name;
            
        } else if(parcours == 'Arrivee'){
            
            caseRecord.CommentaireInterne__c = (String)dpMap.get('input_DescriptionDemande');
            caseRecord.Soustype__c = (String)dpMap.get('input_SousTypeDemande');
            caseRecord.Status = (String)dpMap.get('input_StatusDemande');
            caseRecord.Subject = (String)dpMap.get('input_SubjectDemande');
            caseRecord.Type = (String)dpMap.get('input_TypeDemande');
            caseRecord.TypologieDemande__c = (String)dpMap.get('input_TypologieDemande');
            caseRecord.Id = (String)dpMap.get('input_RecordId');
            System.debug('######### recordId '+caseRecord.Id);
        }
        else if(parcours == 'DeposeIndex'){
            System.debug('######## caseUpdate ');
            caseRecord.Id = (String)dpMap.get('input_IdRecordCase');
            caseRecord.Tech_SynchroStatus__c = TechSynchro;
            caseRecord.Message_de_synchronisation__c = messageSynchro;
        }
        else if(parcours == 'DiagAss'){
            caseRecord.Id = (String)dpMap.get('InputDemande_Id');
            caseRecord.Tech_SynchroStatus__c  = TechSynchro;
            caseRecord.Message_de_synchronisation__c = messageSynchro;
        }
        
        return caseRecord;
    }
    
    private EntiteFacturation__c updateEF(Map<String, Object> dpMap, Flow.Interview.CUST_ALF031_WS_ParcoursDepart f){
        // Create EF
        EntiteFacturation__c e = new EntiteFacturation__c(Id = (String)dpMap.get('Input_EF_Id'),
        AdresseComplement2__c = (String)dpMap.get('input_Adressecomplement2'),
        AdresseComplement3__c = (String)dpMap.get('input_Adressecomplement3'),
        AdresseComplement__c = (String)dpMap.get('input_Adressecomplement'),
        CodePostal__c = (String)dpMap.get('CodePostalEF'),
        MatriculeVoieHexavia__c = (String)dpMap.get('Inuput_MatriculeHexavia'),
        NomVoie__c = (String)dpMap.get('NomEF'),
        NumeroVoie__c = (String)dpMap.get('NumVoieEF'),
        Pays__c = (String)dpMap.get('PaysEF'),
        Ville__c = (String)dpMap.get('VilleEF'),
        TECH_BypassCreationDossier__c = TRUE
            );
        return e;
    }
    
    private Site__c updateSite(Map<String, Object> dpMap, String parcours){
        
        Site__c siteRecord = new Site__c();
        if(parcours == 'Arrivee'){
            siteRecord.JardinPiscine__c = (String)dpMap.get('input_JardinPiscineSite');
            siteRecord.NombreOccupants__c = (String)dpMap.get('input_NombreOccupantsSite');
            siteRecord.SurfaceLogement__c = (Integer)dpMap.get('input_SurfaceLogementSite');
            siteRecord.SurfaceTerrain__c = (Integer)dpMap.get('input_SurfaceTerrainSite');
            siteRecord.TypeResidence__c = (String)dpMap.get('input_TypeResidenceSite');
            siteRecord.TypeSite__c = (String)dpMap.get('input_TypeSite');
            siteRecord.Id = (String)dpMap.get('input_SiteRecordId');
        }
        return siteRecord;
    }
}