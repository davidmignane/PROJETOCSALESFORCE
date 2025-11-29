/**
* @description       :
* @author            : Imen JAOUDI
* @group             :
* @last modified on  : 
* @last modified by  : 
* 28/04/2025 - IJA - 376170 Mise à jour en masse de la raison sociale, segmentation et classe client
**/


public with sharing class BAT_BaseSirene_ClasseClient implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    // EXECUTION : 
    // BAT_BaseSirene_ClasseClient b = new BAT_BaseSirene_ClasseClient();
    // Database.executeBatch(b, 10);

    public Map<String, String> nafMap;
    public Map<String, String> CatgJuridiqueMap;
    public Map<String, String> segmentationMap;
    public Map<String, Map<String, String>> SegmentationGCMap;
    public Map<String, String> PublicPriveMap;
    public Map<String, Map<String, String>> ClasseClientMap;
    public String s;
    public String e;

    public BAT_BaseSirene_ClasseClient(){
        s = '';
        e = '';
    }


    public Database.querylocator start(Database.BatchableContext bc){
        s = 'IdOdy Compte; Name; AccountID; Siret; Raison de l\'erreur \n';


        nafMap = new Map<String, String>();
        segmentationMap = new Map<String, String>();
        CatgJuridiqueMap = new Map<String, String>();
        PublicPriveMap = new Map<String, String>();
        SegmentationGCMap = new Map<String, Map<String, String>>();
        ClasseClientMap = new Map<String, Map<String, String>>();
        
        List<Transcodification__c> transcoList = [SELECT id, input1__c, output1__c, output2__c
                                                  FROM Transcodification__c 
                                                  WHERE Type__c = 'SegmentationCodeNaf'];
        
        List<Transcodification__c> transcoListJuridique = [SELECT id, input1__c,output1__c, output2__c
                                                           FROM Transcodification__c 
                                                           WHERE Type__c = 'CatJuridiquePublicPrive'];
        
        List<Transcodification__c> transcoListSegmentation = [SELECT id, input1__c,input2__c,output1__c, output2__c
                                                              FROM Transcodification__c 
                                                              WHERE Type__c = 'NafPmSegmentationGc'];

        List<Transcodification__c> transcoClasseClientNafCatJuridique = [SELECT id, input1__c,input2__c,output1__c, output2__c
                                                              FROM Transcodification__c 
                                                              WHERE Type__c = 'ClasseClientNafCatJuridique'];
        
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

        for (Transcodification__c t : transcoClasseClientNafCatJuridique) {
            String input1 = t.input1__c;
            String input2 = t.input2__c;
            String output1 = t.output1__c;
            if (!ClasseClientMap.containsKey(input1)) {
                ClasseClientMap.put(input1, new Map<String, String>());
            }
            ClasseClientMap.get(input1).put(input2, output1);
        }


        String query = 'SELECT Id, Name, Siret__c, ActiviteJuridiqueNAF__c,Raison_sociale__c, ' +  
        'Code_categorie_juridique__c, ClasseClient__c, Segmentation__c, ' + 
        'VerificationSiretisation__c, Public_prive__c, Statut_SIRET__c, ' + 
        'CodeNAF__c, ODY_Acteur_ID__c, Categorie_juridique__c, Segmentation_GC__c ' +
        'FROM Account ' + 
        'WHERE Siret__c != Null AND Statut_SIRET__c = \'Siretisé\' AND RecordType.DeveloperName = \'EntrepriseCollectivite\' '+
        'AND (ClasseClient__c=null OR Raison_sociale__c=null OR Segmentation__c=null OR Segmentation_GC__c=null)';
        return Database.getQueryLocator(query);

    }


    public void execute(Database.BatchableContext bc, List<Account> accountList) {
        
        Integer requestCounter = 0; 
        Integer maxRequestsPerMinute = 15;
        List<Account> accountsToUpdate = new List<Account>();
        System.debug('accountList size : '+accountList.size());
        for (Account a : accountList) {
            if (requestCounter >= maxRequestsPerMinute) {
                pauseExecution(60); 
                requestCounter = 0; 
            }
            
            System.debug('CURRENT Account ID : '+a.Id);

            Map<String, String> inputMap = new Map<String, String>();
            inputMap.put('Input_siret', a.Siret__c);
            List<EtablissementResult> etabRes = new List<EtablissementResult>();
            List<Account> accList = new List<Account>();

            // Make the HTTP callout
            Flow.Interview.WS_001_Call_Siret_recherche_Etablisssement myFlow = new Flow.Interview.WS_001_Call_Siret_recherche_Etablisssement(inputMap);
            myFlow.start();
            requestCounter++;
            
            String responseCode = String.valueOf(myFlow.getVariableValue('responseCode'));

            System.debug('responseCode returned: '+responseCode);
            
            if (responseCode.contains('429')) {
                pauseExecution(60); 
                requestCounter = 0; 
                e += a.ODY_Acteur_ID__c + ';' + cleanCsvField(a.Name) + ';' + a.Id + ';' + a.Siret__c + ';erreur 429\n';
                continue;
            } else if (responseCode.contains('404')) {
                s += a.ODY_Acteur_ID__c + ';' + cleanCsvField(a.Name) + ';' + a.Id + ';' + a.Siret__c + ';Siret absent dans la base siren\n';
            } else if (responseCode.contains('400')) {
                s += a.ODY_Acteur_ID__c + ';' + cleanCsvField(a.Name) + ';' + a.Id + ';' + a.Siret__c + ';Siret mal formaté\n';
            } else if (responseCode.contains('200')) {
                etabRes = (List<EtablissementResult>) myFlow.getVariableValue('ListOfEtablissements');
                accList = (List<Account>) myFlow.getVariableValue('CollectionEtablissement');
                
                if (accList == null && etabRes[0].etatAdministratif_c == 'F') {
                    s += a.ODY_Acteur_ID__c + ';' + cleanCsvField(a.Name) + ';' + a.Id + ';' + a.Siret__c + ';Siret inactif\n';
                } else if (accList != null  && accList.size()>0) {
                    a.CodeNAF__c = accList[0].CodeNAF__c.remove('.');
                    a.ActiviteJuridiqueNAF__c = nafMap.get(a.CodeNAF__c);
                    a.Code_categorie_juridique__c = accList[0].Code_categorie_juridique__c;
                    a.Categorie_juridique__c = CatgJuridiqueMap.get(a.Code_categorie_juridique__c);
                    a.Segmentation__c = segmentationMap.get(a.CodeNAF__c);
                    a.Public_prive__c = PublicPriveMap.get(a.Code_categorie_juridique__c);
                    a.Segmentation_GC__c = SegmentationGCMap.get(a.CodeNAF__c).get(a.Public_prive__c);
                    a.Raison_sociale__c = accList[0].Raison_sociale__c;
                    a.ClasseClient__c= getClasseClient(ClasseClientMap.get(a.CodeNAF__c).get(a.Public_prive__c));
                    s += a.ODY_Acteur_ID__c + ';' + cleanCsvField(a.Name) + ';' + a.Id + ';' + a.Siret__c + ';Success\n';
                    accountsToUpdate.add(a); 
                }
            }
        }
        
      List<Database.SaveResult> srList = Database.update(accountsToUpdate, false);
        for (Database.SaveResult sr : srList) {
            if (!sr.isSuccess()) {
                s += sr.getErrors() + '\n';
            }
        }
    }

        
    public void finish(Database.BatchableContext bc){
        
        if (e != '') {            
            e = 'IdOdy Compte; Name; AccountID; Siret; Raison de l\'erreur \n';
            String currentDate = DateTime.now().format('yyyy-MM-dd_HH-mm-ss');
            ContentVersion Compte429 = new ContentVersion();
            Compte429.Title = 'BAT_BaseSirene_ClasseClient_Compte_429_' + currentDate + '.csv'; 
            Compte429.PathOnClient = 'BAT_BaseSirene_ClasseClient_Compte_429_' + currentDate + '.csv';
            Compte429.VersionData = Blob.valueOf(e);
            insert Compte429;
        }
        
        if (s != '') {   
            String currentDate = DateTime.now().format('yyyy-MM-dd_HH-mm-ss');            
            ContentVersion errorCv = new ContentVersion();
            errorCv.Title = 'BAT_BaseSirene_ClasseClient_' + currentDate + '.csv'; 
            errorCv.PathOnClient = 'BAT_BaseSirene_ClasseClient_' + currentDate + '.csv';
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

    public static String getClasseClient(String output1) {
        if (output1 == 'Administration') {
            return 'ADM';
        } else if (output1 == 'Agriculteur') {
            return 'AGRIC';
        } else if (output1 == 'Client de passage (forain, navire, ...)') {
            return 'CLIPAS';
        } else if (output1 == 'Collectivité') {
            return 'COLLEC';
        } else if (output1 == 'Particulier') {
            return 'PART';
        } else if (output1 == 'Professionnel') {
            return 'PRO';
        } else if (output1 == 'Syndic (gestionnaire d\'immeuble)') {
            return 'SYNDIC';
        } else if (output1 == 'Contrat DSP') {
            return 'CONTRAT';
        } else if (output1 == 'Facture 120M3') {
            return 'FACT120';
        } else if (output1 == 'Prestataire de facturation') {
            return 'PRESTA';
        } else if (output1 == 'Regroupement de factures') {
            return 'RGFAC';
        } else {
            return '';
        }
    }
  
}