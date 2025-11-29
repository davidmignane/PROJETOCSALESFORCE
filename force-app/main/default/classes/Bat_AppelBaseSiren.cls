/**
* @description       : 
* @author            : Siwar ben hamida
* @group             : 
* @last modified on  : 08-25-2025
* @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
* 25/08/2025 - David DIOP- 385722 - Certains comptes ne passent pas dans le traitement SIRET  
* 26/09/2025 - Siwar BH - 383352 - Ajout grand compte pour classe client ADM et Collec
* 03/10/2025 - Siwar BH - 388019 - le batch de Siretisation de nuit tombe en erreur après avoir traiter données
**/
public with sharing class Bat_AppelBaseSiren implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    
    // EXECUTION : 
    // Bat_AppelBaseSiren b = new Bat_AppelBaseSiren();
    // Database.executeBatch(b, 10);
    
    public Map<String, String> nafMap;
    public Map<String, String> CatgJuridiqueMap;
    public Map<String, String> segmentationMap;
    public Map<String, Map<String, String>> SegmentationGCMap;
    public Map<String, String> PublicPriveMap;
    public Map<String, String> IntragroupMap;
    public Map<String, Map<String, String>> ClasseClientMap;
    public String s;
    public String e;
    public Boolean isBatchEmpty;
    public String LimitAcc;
    
    public Bat_AppelBaseSiren(){
        s = '';
        e = '';
        //isBatchEmpty = true; // sbh - supposons que le batch est vide au depart
        
    }
    
    public Database.querylocator start(Database.BatchableContext bc){
        
        String LimitAcc = Label.Limit_Appel_siren;
        
        s = 'IdOdy Compte; Name; AccountID; Siret; Raison de l\'erreur \n';
        
        nafMap = new Map<String, String>();
        segmentationMap = new Map<String, String>();
        CatgJuridiqueMap = new Map<String, String>();
        PublicPriveMap = new Map<String, String>();
        SegmentationGCMap = new Map<String, Map<String, String>>();
        ClasseClientMap = new Map<String, Map<String, String>>();
        IntragroupMap = new Map<String, String>();
        
        List<Transcodification__c> transcoList = [SELECT id, input1__c, output1__c, output2__c
                                                  FROM Transcodification__c 
                                                  WHERE Type__c = 'SegmentationCodeNaf'];
        
        List<Transcodification__c> transcoListJuridique = [SELECT id, input1__c,output1__c, output2__c
                                                           FROM Transcodification__c 
                                                           WHERE Type__c = 'CatJuridiquePublicPrive'];
        
        List<Transcodification__c> transcoListSegmentation = [SELECT id, input1__c,input2__c,output1__c, output2__c
                                                              FROM Transcodification__c 
                                                              WHERE Type__c = 'NafPmSegmentationGc'];
        
        List<Transcodification__c> transcoClasseClient = [SELECT id, input1__c,input2__c,output1__c, output2__c
                                                          FROM Transcodification__c 
                                                          WHERE Type__c = 'ClasseClientNafCatJuridique'];
        
        List<Transcodification__c> transcoIntragroup  = [SELECT id, input1__c,input2__c,output1__c, output2__c
                                                         FROM Transcodification__c 
                                                         WHERE Type__c = 'ClasseClientIntragroupe'];
        
        for(Transcodification__c t : transcoIntragroup){
            IntragroupMap.put(t.input1__c, t.output1__c);
        }
        
        for(Transcodification__c t : transcoList){
            nafMap.put(t.input1__c, t.output2__c);
            segmentationMap.put(t.input1__c, t.output1__c);
            
        }
        for(Transcodification__c t : transcoClasseClient){
            
            if (!ClasseClientMap.containsKey(t.input1__c)) {
                ClasseClientMap.put(t.input1__c,  new Map<String, String>());
            }
            ClasseClientMap.get(t.input1__c).put(t.input2__c,t.output1__c);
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
        
        String query = 'SELECT Id, Name,Siren__c , Siret__c, ActiviteJuridiqueNAF__c, ' +  
            'Code_categorie_juridique__c, GrandCompte__c, ClasseClient__c, Segmentation__c, ' + 
            'VerificationSiretisation__c, Public_prive__c, Statut_SIRET__c, ' + 
            'CodeNAF__c, ODY_Acteur_ID__c, Categorie_juridique__c, Segmentation_GC__c ' +
            'FROM Account ' + 
            'WHERE Siret__c != Null AND Statut_SIRET__c = \'A siretiser\' AND RecordType.DeveloperName = \'EntrepriseCollectivite\' AND Tech_appelSiren__c = false '+
            'LIMIT '+LimitAcc;
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<Account> accountList) {
        
        Date today = Date.today();
        //isBatchEmpty = false;
        Integer requestCounter = 0; 
        Integer maxRequestsPerMinute = 30;
        List<Account> accountsToUpdate = new List<Account>();
        List<EntiteFacturation__c> allEFsToUpdate = new List<EntiteFacturation__c>();
        
        Set<Id> accountIds = new Set<Id>();
        
        for (Account a : accountList) {
            
            accountIds.add(a.Id);
            
        }
        
        Map<id,List<EntiteFacturation__c>> MapEf = new Map<id,List<EntiteFacturation__c>>();
        
        List<EntiteFacturation__c> ListEF = [SELECT Id,  ClientGrandCompte__c,CompteClient__c ,TECH_SynchroStatus__c, classeClient__c  from EntiteFacturation__c where CompteClient__c IN :accountIds];
        
        for(EntiteFacturation__c EF : ListEF) {
            if (!MapEf.containsKey(EF.CompteClient__c)) {
                
                MapEf.put(EF.CompteClient__c,new List<EntiteFacturation__c>());
            }
            MapEF.get(EF.CompteClient__c).add(EF);
        }
        
        for (Account a : accountList) {
            if (requestCounter >= maxRequestsPerMinute) {
                pauseExecution(60); 
                requestCounter = 0; 
            }
            
            Map<String, String> inputMap = new Map<String, String>();
            inputMap.put('Input_siret', a.Siret__c);
            List<EtablissementResult> etabRes = new List<EtablissementResult>();
            List<Account> accList = new List<Account>();
            
            if (Test.isRunningTest()) {
                EtablissementResult e = new EtablissementResult();
                e.etatAdministratif_c = 'A';
                etabRes.add(e);
                EtablissementResult e2 = new EtablissementResult();
                e2.etatAdministratif_c = 'F';
                etabRes.add(e2);
                Account acc = new Account(CodeNAF__c = '8411Z', Code_categorie_juridique__c = '7210');
                accList.add(acc);
            } 
            
            // Make the HTTP callout
            Flow.Interview.WS_001_Call_Siret_recherche_Etablisssement myFlow = new Flow.Interview.WS_001_Call_Siret_recherche_Etablisssement(inputMap);
            myFlow.start();
            requestCounter++;
            
            String responseCode = String.valueOf(myFlow.getVariableValue('responseCode'));
            
            if (responseCode.contains('429')) {
                pauseExecution(60); 
                requestCounter = 0; 
                e += a.ODY_Acteur_ID__c + ';' + cleanCsvField(a.Name) + ';' + a.Id + ';' + a.Siret__c + ';erreur 429\n';
                continue;
            } else if (responseCode.contains('404')) {
                s += a.ODY_Acteur_ID__c + ';' + cleanCsvField(a.Name) + ';' + a.Id + ';' + a.Siret__c + ';Siret absent dans la base siren\n';
                a.Tech_appelSiren__c = True ;
                a.Tech_DateTraitement__c = today;
                a.Tech_StatusBatchSiret__c = 'Siret absent dans la base siren';
            } else if (responseCode.contains('400')) {
                s += a.ODY_Acteur_ID__c + ';' + cleanCsvField(a.Name) + ';' + a.Id + ';' + a.Siret__c + ';Siret mal formaté\n';
                a.Tech_appelSiren__c = True ;
                a.Tech_DateTraitement__c = today;
                a.Tech_StatusBatchSiret__c = 'Siret mal formaté';
            } else if (responseCode.contains('200')) {
                etabRes = (List<EtablissementResult>) myFlow.getVariableValue('ListOfEtablissements');
                accList = (List<Account>) myFlow.getVariableValue('CollectionEtablissement');
                
                if (accList == null && etabRes[0].etatAdministratif_c == 'F') {
                    s += a.ODY_Acteur_ID__c + ';' + cleanCsvField(a.Name) + ';' + a.Id + ';' + a.Siret__c + ';Siret inactif\n';
                    a.Tech_appelSiren__c = True ;
                    a.Tech_DateTraitement__c = today;
                    a.Tech_StatusBatchSiret__c = 'Siret inactif';
                } else if (accList != null) {
                    a.CodeNAF__c = accList[0].CodeNAF__c?.remove('.');
                    a.ActiviteJuridiqueNAF__c = nafMap.get(a.CodeNAF__c);
                    a.Code_categorie_juridique__c = accList[0].Code_categorie_juridique__c;
                    a.Categorie_juridique__c = CatgJuridiqueMap.get(a.Code_categorie_juridique__c);
                    a.Segmentation__c = segmentationMap.get(a.CodeNAF__c);
                    a.Public_prive__c = PublicPriveMap.get(a.Code_categorie_juridique__c);
                    a.Segmentation_GC__c = SegmentationGCMap.get(a.CodeNAF__c)?.get(a.Public_prive__c);
                    a.Raison_sociale__c = accList[0].Raison_sociale__c;
                    a.Tech_appelSiren__c = True ;
                    a.Tech_DateTraitement__c = today;
                    a.Tech_StatusBatchSiret__c = 'Success';
                    a.Siren__c = a.Siret__c.substring(0, 9);
                    
                    
                    //String Siren = a.Siret__c.substring(0, 9);
                    String ClasseClient = ClasseClientMap.get(a.CodeNAF__c)?.get(a.Public_prive__c);
                    
                    
                    
                    if( IntragroupMap.get(a.Siren__c) != null ) {
                        a.ClasseClient__c =   'INTRAGR';
                        
                    } else if( ClasseClient == 'Administration'){ 
                        a.ClasseClient__c =   'ADM';
                        a.GrandCompte__c = true ;
                    } else if (ClasseClient == 'Agriculteur') {
                        a.ClasseClient__c = 'AGRIC';
                    } else if (ClasseClient == 'Client de passage (forain, navire, ...)') {
                        a.ClasseClient__c = 'CLIPAS';
                    } else if (ClasseClient == 'Collectivité') {
                        a.ClasseClient__c = 'COLLEC';
                        a.GrandCompte__c = true ;
                    } else if (ClasseClient== 'Particulier') {
                        a.ClasseClient__c = 'PART';
                    } else if (ClasseClient == 'Professionnel') {
                        a.ClasseClient__c = 'PRO';
                    } else if (ClasseClient == 'Syndic (gestionnaire d\'immeuble)') {
                        a.ClasseClient__c = 'SYNDIC';
                    } else if (ClasseClient == 'Contrat DSP') {
                        a.ClasseClient__c = 'CONTRAT';
                    } else if (ClasseClient == 'Facture 120M3') {
                        a.ClasseClient__c = 'FACT120';
                    } else if (ClasseClient == 'Prestataire de facturation') {
                        a.ClasseClient__c = 'PRESTA';
                    } else if (ClasseClient == 'Regroupement de factures') {
                        a.ClasseClient__c = 'RGFAC';
                    }
                    if (etabRes[0].etatAdministratif_c == 'A') {
                        a.VerificationSiretisation__c = 'oui';
                        a.Statut_SIRET__c = 'Siretisé';
                        
                        s += a.ODY_Acteur_ID__c + ';' + cleanCsvField(a.Name) + ';' + a.Id + ';' + a.Siret__c + ';Success\n';
                    }
                    
                    List<EntiteFacturation__c> EFToUpdate = MapEF.get(a.Id);
                    
                    if (EFToUpdate != null) {
                        
                        for (EntiteFacturation__c EF : EFToUpdate) {
                            EF.ClasseClient__c = a.ClasseClient__c;
                            EF.ClientGrandCompte__c= a.GrandCompte__c == true ?'SUIVI':'';
                            EF.TECH_SynchroStatus__c = 'A synchroniser';
                            allEFsToUpdate.add(EF);
                        }
                    }
                   
                }
            }
            
            accountsToUpdate.add(a); 
           
            //pauseExecution(2);
        }
        
        List<Database.SaveResult> srList = Database.update(accountsToUpdate, false);
        List<Database.SaveResult> efResults = Database.update(allEFsToUpdate, false);
        for (Database.SaveResult sr : srList) {
            if (!sr.isSuccess()) {
                s += sr.getErrors() + '\n';
            }
        }
    }
    
    public void finish(Database.BatchableContext bc){
        
        if (e != '') {            
            e = 'IdOdy Compte; Name; AccountID; Siret; Raison de l\'erreur \n';
            String currentDate = DateTime.now().format('yyyy-MM-dd');
            ContentVersion Compte429 = new ContentVersion();
            Compte429.Title = 'Compte_429_' + currentDate + '.csv'; 
            Compte429.PathOnClient = 'Compte_429_' + currentDate + '.csv';
            Compte429.VersionData = Blob.valueOf(e);
            insert Compte429;
        }
        
        if (s != '') {   
            String currentDate = DateTime.now().format('yyyy-MM-dd');            
            ContentVersion errorCv = new ContentVersion();
            errorCv.Title = 'Rapport_Hebdomadaire_Comptes_' + currentDate + '.csv'; 
            errorCv.PathOnClient = 'Rapport_Hebdomadaire_Comptes_' + currentDate + '.csv';
            errorCv.VersionData = Blob.valueOf(s);
            insert errorCv;
        }
        
        
    }
    
    private String cleanCsvField(String field) {
        if (field == null) return '';
        
        
        if (field.contains(';') || field.contains(',')) {
            field = field.replaceAll('[;,]', ' ');
        }
        
        return field;
    }
    
    private void pauseExecution(Integer seconds) {
        Long endTime = System.currentTimeMillis() + (seconds * 1000);
        while (System.currentTimeMillis() < endTime) {
            // Do nothing, just wait
        }
    }
}