/**
 * @description       : 
 * @author            : Siwar ben hamida
 * @group             : 
 * @last modified on  : 
 * @last modified by  : siwar ben hamida
**/
public with sharing class BAT_Siretisation2 implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    
    // EXECUTION : 
    // Bat_Siretisation2 b = new Bat_Siretisation2();
    // Database.executeBatch(b, 10);
    
    public List<Account> updatedAccounts;
    public Map<String, String> nafMap;
    public Map<String, String> CatgJuridiqueMap;
    public Map<String, String> segmentationMap;
    public Map<String, Map<String, String>> SegmentationGCMap;
    public Map<String, String> PublicPriveMap;
    public Map<String, List<String>> accountIdCompteODYMap;
    public Map<String, String> odyIdSiret;
    public List<Account> nonUpdatedAccounts; // Comptes non mis à jour (SIRET manquant)
    public List<Account> inactiveAccounts;
    public List<Account> siretVideAccounts;
    public List<Account> nonUpdatedAccountsFlowError;
    public String s;
    public List<String> missingIdList;
    
    public Bat_Siretisation2() {

        s = '';
        updatedAccounts = new List<Account>();
        nonUpdatedAccounts = new List<Account>();
        nonUpdatedAccountsFlowError = new List<Account>();
        inactiveAccounts = new List<Account>();
        siretVideAccounts = new List<Account>();
        missingIdList = new List<String>();
    }
    
    public Database.querylocator start(Database.BatchableContext bc){
        
        // Initiate error string
        s = '';
        
        // Get all SegmentationCodeNaf values
        nafMap = new Map<String, String>();
        segmentationMap = new Map<String, String>();
        CatgJuridiqueMap = new Map<String, String>();
        PublicPriveMap = new Map<String, String>();
        odyIdSiret = new Map<String, String>();
        accountIdCompteODYMap = new Map<String, List<String>>();
        SegmentationGCMap = new Map<String, Map<String, String>>();
        missingIdList = new List<String>();
        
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
        
        // Get the list of account 
        StaticResource staticRes = [SELECT Body 
                                    FROM StaticResource 
                                    WHERE Name = 'ListeComptesOdysseeSENEO' 
                                    LIMIT 1];
        Blob csvBlob = staticRes.Body;
        String csvContent = csvBlob.toString();
        List<String> lines = csvContent.split('\n');
        
        Set<String> odyIdSet = new Set<String>();
        for (String line : lines) {
            List<String> values = line.split(',');
            if (values.size() > 0) {
                String idOdy = values[0].trim();
                if (idOdy.length() < 10) {
                    idOdy = String.valueOf('0'.repeat(10 - idOdy.length())) + idOdy; 
                }
                if (!String.isEmpty(idOdy)) {
                    odyIdSet.add(idOdy);
                }
            }
        }
        system.debug('odyko'+odyIdSet);
        
        List<EntiteFacturation__c> ListEF = [SELECT id, CompteClient__c, ODYCompteID__c,Siret__c 
                                             from EntiteFacturation__c 
                                             WHERE ODYCompteID__c IN :odyIdSet];
        
        Set<String> existingIds = new Set<String>();
        List<String> CompteIds = new List<String>();
        
        for (EntiteFacturation__c ef : ListEF) {
            
            existingIds.add(ef.ODYCompteID__c);
            if(EF.CompteClient__c != NULL){
                CompteIds.add(EF.CompteClient__c); 
                odyIdSiret.put(EF.CompteClient__c, EF.Siret__c);
            }
            
            if(!accountIdCompteODYMap.keySet().contains(EF.CompteClient__c)){
               accountIdCompteODYMap.put(EF.CompteClient__c, new List<String>());
            }
            accountIdCompteODYMap.get(EF.CompteClient__c).add(ef.ODYCompteID__c);
        }
        
        for (String idOdy : odyIdSet) {
            if (!existingIds.contains(idOdy)) {
                missingIdList.add(idOdy); 
            }
        }
        system.debug('Nombre des compte traité : '+CompteIds.size());
        // Query the whole thing
        String query = 'SELECT Id, Siret__c, ActiviteJuridiqueNAF__c, ' + 
            'Code_categorie_juridique__c,ClasseClient__c, Segmentation__c, ' + 
            'VerificationSiretisation__c, Public_prive__c, ' + 
            'CodeNAF__c, ODY_Acteur_ID__c, Categorie_juridique__c, Segmentation_GC__c ' +
            'FROM Account ' + 
            'WHERE Id IN :CompteIds';
        
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<Account> accountList){
        
        // Loop through all the accounts
        for (Account a : accountList) {
            
            try {
                
                if (String.isBlank(a.Siret__c)) {
                    siretVideAccounts.add(a); 
                    System.debug('Compte ignoré car Siret vide : ' + a.Id);
                    continue; 
                }
                
                Map<String, String> inputMap = new Map<String, String>();
                inputMap.put('Input_siret', odyIdSiret.get(a.Id));
                List<EtablissementResult> etabRes = new List<EtablissementResult>();
                List<Account> accList = new List<Account>();
                
                Boolean retry = true; 
                Integer retryCount = 0; 
                Integer maxRetries = 2; 
                Integer waitTimeMillis = 2000; 
                
                while (retry && retryCount < maxRetries) {
                    try {
                        retry = false; 
                        retryCount++;
                        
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
                            Flow.Interview.WS_001_Call_Siret_recherche_Etablisssement myFlow =
                                new Flow.Interview.WS_001_Call_Siret_recherche_Etablisssement(inputMap);
                            myFlow.start();
                            etabRes = (List<EtablissementResult>) myFlow.getVariableValue('ListOfEtablissements');
                            accList = (List<Account>) myFlow.getVariableValue('CollectionEtablissement');
                        
                    } catch (Exception flowEx) {
                        
                        System.debug('Erreur lors du flow, tentative ' + retryCount + ': ' + flowEx.getMessage());
                        
                        if (retryCount < maxRetries) {
                            Long startTime = System.currentTimeMillis();
                            while (System.currentTimeMillis() < startTime + waitTimeMillis) {
                            }
                            retry = true;
                        } else {
                            System.debug('Nombre maximum de tentatives atteint pour l\'Account ID : ' + a.Id);
                            nonUpdatedAccountsFlowError.add(a);
                        }
                    }
                }
                
                if (etabRes == null || etabRes.isEmpty()) { 
                    nonUpdatedAccounts.add(a);
                    continue;
                } else if (etabRes != null && etabRes[0].etatAdministratif_c != 'A') {
                    inactiveAccounts.add(a);
                    continue;
                } 
                
                if (accList != null && !accList.isEmpty()) {
                    if (a.CodeNAF__c != (accList[0].CodeNAF__c).remove('.')) {
                        a.CodeNAF__c = (accList[0].CodeNAF__c).remove('.');
                    }
                    a.ActiviteJuridiqueNAF__c = nafMap.get(a.CodeNAF__c);
                    a.Code_categorie_juridique__c = accList[0].Code_categorie_juridique__c;
                    a.Categorie_juridique__c = CatgJuridiqueMap.get(a.Code_categorie_juridique__c);
                    a.Segmentation__c = segmentationMap.get(a.CodeNAF__c);
                    a.Public_prive__c = PublicPriveMap.get(a.Code_categorie_juridique__c);
                    a.Segmentation_GC__c = SegmentationGCMap.get(a.CodeNAF__c).get(a.Public_prive__c);
                    
                    if (etabRes[0].etatAdministratif_c == 'A') {
                        a.VerificationSiretisation__c = 'oui';
                    }
                    updatedAccounts.add(a);                    
                } else {
                    nonUpdatedAccounts.add(a);
                }
            } catch (Exception ex) {
                nonUpdatedAccounts.add(a);
            }
        }
        List<Database.SaveResult> srList = database.update(accountList, false);
        for(Database.SaveResult sr : srList){
            if(!sr.isSuccess()){
                s+=sr.getErrors() + '\n';
                system.debug('-- ' + sr);
            }
        }
    }
    
    public void finish(Database.BatchableContext bc){
        
        if (!nonUpdatedAccountsFlowError.isEmpty()) {
            String FlowError = 'ODY ID, Account ID, Siret\n';
            for (Account acc : nonUpdatedAccountsFlowError) {
                for(String efId : accountIdCompteODYMap.get(acc.id)){
                    FlowError += efId + ',' + acc.Id + ',' + acc.Siret__c + '\n';
                }
            }
            
            ContentVersion FError = new ContentVersion();
            FError.Title = 'nonUpdatedAccountsFlowError.csv';
            FError.PathOnClient = 'nonUpdatedAccountsFlowError.csv';
            FError.VersionData = Blob.valueOf(FlowError);
            insert FError;
        }
        
        if (!missingIdList.isEmpty()) {
            String missingIdsCsv = 'Missing IDs\n'; // Entête du CSV
            for (String missingId : missingIdList) {
                missingIdsCsv += missingId + '\n';
            }
            
            ContentVersion missingIdList = new ContentVersion();
            missingIdList.Title = 'missingIdList.csv';
            missingIdList.PathOnClient = 'missingIdList.csv';
            missingIdList.VersionData = Blob.valueOf(missingIdsCsv);
            insert missingIdList;
        }
        
        if (!siretVideAccounts.isEmpty()) {
            String csvSiretVide = 'Account ID, Siret\n';
            for (Account acc : siretVideAccounts) {
                csvSiretVide += acc.Id + ',' + acc.Siret__c + '\nx';
            }
            
            ContentVersion siretVideCv = new ContentVersion();
            siretVideCv.Title = 'SiretVideAccounts.csv';
            siretVideCv.PathOnClient = 'SiretVideAccounts.csv';
            siretVideCv.VersionData = Blob.valueOf(csvSiretVide);
            insert siretVideCv;
        }
        
        if (!nonUpdatedAccounts.isEmpty()) {
            String csvNonUpdated = 'Account ID, Siret\n';
            for (Account acc : nonUpdatedAccounts) {
                csvNonUpdated += acc.Id + ',' + acc.Siret__c + '\n';
            }
            
            ContentVersion nonUpdatedCv = new ContentVersion();
            nonUpdatedCv.Title = 'NonUpdatedAccounts.csv';
            nonUpdatedCv.PathOnClient = 'NonUpdatedAccounts.csv';
            nonUpdatedCv.VersionData = Blob.valueOf(csvNonUpdated);
            insert nonUpdatedCv;
        }
        
        if (!inactiveAccounts.isEmpty()) {
            String csvInactive = 'Account ID, Siret, EtatAdministratif\n';
            for (Account acc : inactiveAccounts) {
                csvInactive += acc.Id + ',' + acc.Siret__c + ',Inactif\n';
            }
            
            ContentVersion inactiveCv = new ContentVersion();
            inactiveCv.Title = 'InactiveAccounts.csv';
            inactiveCv.PathOnClient = 'InactiveAccounts.csv';
            inactiveCv.VersionData = Blob.valueOf(csvInactive);
            insert inactiveCv;
        }
        
        if (!updatedAccounts.isEmpty()) {
            String csvContent = 'Account ID, Siret, CodeNAF, ClasseClient, Segmentation,ActiviteJuridiqueNAF,Code_categorie_juridique,Public_prive__c,Segmentation_GC\n';
            for (Account acc : updatedAccounts) {
                csvContent += acc.Id + ',' +
                    acc.Siret__c + ',' +
                    acc.CodeNAF__c + ',' +
                    acc.ClasseClient__c + ',' +
                    acc.Segmentation__c + ','+
                    acc.ActiviteJuridiqueNAF__c + ','+
                    acc.Code_categorie_juridique__c+ ','+
                    acc.Public_prive__c+ ','+
                    acc.Segmentation_GC__c+ '\n';
                
            }
            
            ContentVersion updatedCv = new ContentVersion();
            updatedCv.Title = 'UpdatedAccounts.csv';
            updatedCv.PathOnClient = 'UpdatedAccounts.csv';
            updatedCv.VersionData = Blob.valueOf(csvContent);
            insert updatedCv;
        }
        
        if(s != ''){
            String name = 'ErrSiretisation2.csv';
            ContentVersion errorCv = new ContentVersion();
            errorCv.Title = name; 
            errorCv.PathOnClient = name;
            errorCv.VersionData = Blob.valueOf(s);
            insert errorCv;
        }
    }
}