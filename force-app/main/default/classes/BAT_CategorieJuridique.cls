/**
 * @description       : 
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
public with sharing class BAT_CategorieJuridique implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    
    // EXECUTION : 
    // Bat_CategorieJuridique b = new Bat_CategorieJuridique();
    // Database.executeBatch(b, 10);
    
    public Map<String, String> catJurMap;
    public Map<String, String> pubPriMap;
    public Map<String, String> segGCMap;
    public String s;
    
    public Bat_CategorieJuridique() {
    }
    
    public Database.querylocator start(Database.BatchableContext bc){
        
        // Initiate error string
        s = '';
        
        // Get all CatJuridiquePublicPrive values
        catJurMap = new Map<String, String>();
        pubPriMap = new Map<String, String>();
        List<Transcodification__c> transcoList = [SELECT id, input1__c, output1__c, output2__c
                                                  FROM Transcodification__c 
                                                  WHERE Type__c = 'CatJuridiquePublicPrive'];
        for(Transcodification__c t : transcoList){
            catJurMap.put(t.input1__c, t.output1__c);
            pubPriMap.put(t.input1__c, t.output2__c);
        }
        
        // Get all NafPmSegmentationGc values
        segGCMap = new Map<String, String>();
        transcoList = [SELECT id, input1__c, output1__c
                       FROM Transcodification__c 
                       WHERE Type__c = 'NafPmSegmentationGc'];
        for(Transcodification__c t : transcoList){
            segGCMap.put(t.input1__c, t.output1__c);
        }
        
        // Query the whole thing
        String query = 'SELECT id, Categorie_juridique__c, Code_categorie_juridique__c, CodeNAF__c, ' + 
            ' Public_prive__c, Siret__c, Segmentation_GC__c ' + 
            ' FROM Account ' + 
            ' WHERE Siret__c != NULL ' +
            ' AND (Categorie_juridique__c = NULL OR Code_categorie_juridique__c = NULL OR Public_prive__c = NULL OR Segmentation_GC__c = NULL)' + 
            ' AND RecordType.DeveloperName = \'EntrepriseCollectivite\'';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<Account> accountList){
        
        // Loop through all the accounts
        for(Account a : accountList){
            
            if(a.Siret__c.length() != 14 || a.Siret__c.contains(' ')){
                s += a.Siret__c + ',Siret invalide\n';
            } else { 
                Map<String, String> inputMap = new Map<String, String>();
                inputMap.put('Input_siret', a.Siret__c);
                
                List<EtablissementResult> etabRes = new List<EtablissementResult>();
                List<Account> accList = new List<Account>();
                if(Test.isRunningTest()){
                    EtablissementResult e = new EtablissementResult();
                    e.categorieJuridiqueUniteLegale = '7355';
                    etabRes.add(e);
                    Account acc = new Account(Code_categorie_juridique__c = '7355');
                    accList.add(acc);
                } else {
                    try{
                        Flow.Interview.WS_001_Call_Siret_recherche_Etablisssement myFlow = new Flow.Interview.WS_001_Call_Siret_recherche_Etablisssement(inputMap);
                        myFlow.start();
                        etabRes = (List<EtablissementResult>)myFlow.getVariableValue('ListOfEtablissements');
                        accList = (List<Account>)myFlow.getVariableValue('CollectionEtablissement');
                    } catch (Exception e){
                        s += a.Siret__c + ',' + e.getMessage() + '\n';
                    }
                }
                
                if(accList == NULL || accList.size() == 0){
                    if(etabRes == NULL || etabRes.size() == 0){
                        system.debug('-- no account found ' + a.Siret__c);
                        s += a.Siret__c + ', no account found\n';
                    } else {
                        a.Code_categorie_juridique__c = etabRes[0].categorieJuridiqueUniteLegale;
                        a.Categorie_juridique__c = catJurMap.get(a.Code_categorie_juridique__c);
                        a.Public_prive__c = pubPriMap.get(a.Code_categorie_juridique__c);
                        a.Segmentation_GC__c = segGCMap.get(a.CodeNAF__c);
                        system.debug('-- ' + a);
                    }
                } else {
                    if(a.CodeNAF__c != NULL &&
                       a.CodeNAF__c != (accList[0].CodeNAF__c).remove('.')){
                           a.CodeNAF__c = (accList[0].CodeNAF__c).remove('.');
                       }
                    a.Code_categorie_juridique__c = accList[0].Code_categorie_juridique__c;
                    a.Categorie_juridique__c = catJurMap.get(a.Code_categorie_juridique__c);
                    a.Public_prive__c = pubPriMap.get(a.Code_categorie_juridique__c);
                    a.Segmentation_GC__c = segGCMap.get(a.CodeNAF__c);
                    system.debug('-- ' + a);
                }
            }
        }
        List<Database.SaveResult> srList = database.update(accountList, false);
        Integer i = 0;
        for(Database.SaveResult sr : srList){
            if(!sr.isSuccess()){
                s += accountList[i].Siret__c + ',' + sr.getErrors() + '\n';
                system.debug('-- ' + sr);
            }
            i++;
        }
    }
    
    public void finish(Database.BatchableContext bc){
        if(s != ''){
            String name = 'ErrCategorieJuridique.csv';
            ContentVersion errorCv = new ContentVersion();
            errorCv.Title = name; 
            errorCv.PathOnClient = name;
            errorCv.VersionData = Blob.valueOf(s);
            insert errorCv;
        }
    }
}