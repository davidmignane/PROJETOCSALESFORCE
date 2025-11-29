/**
 * @description       : 
 * @author            : Siwar ben hamida
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
public with sharing class BAT_DonneeStatiqueEmailTSME  implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    
    // EXECUTION : 
    // BAT_DonneeStatiqueEmailTSME b = new  BAT_DonneeStatiqueEmailTSME();
    // Database.executeBatch(b, 100);
    
    public Map<Id, List<EntiteFacturation__c>> accountToEFsMap;
    public List<Account> accountsToUpdate;
    public Set<Id> accountIds;
    public String s;
    public Set<Id> accountMonoEF;
    public Map<Id, Asset> accountToAssetMap ;
    
    public BAT_DonneeStatiqueEmailTSME(){
        s = 'Id;EF_AdresseFacturation1__c;EF_AdresseFacturation2__c;EF_AdresseFacturation3__c;EF_CodePostalFacturation__c;' + 
            'EF_VilleFacturation__c;acc.SS_Site_web__c ;acc.SS_Marque__c;acc.SS_Region__c;acc.Site_AdresseComplement1__c;' + 
            'acc.Site_AdresseComplement2__c;acc.Site_AdresseComplement3__c;acc.Site_CodePostal__c;acc.Site_MatriculeCompteurActif__c;' + 
            'acc.Site_Ville__c\n';
    }
    
    public Database.querylocator start(Database.BatchableContext bc){
        
        accountIds = new Set<Id>();
        accountMonoEF = new Set<Id>();
        accountToAssetMap = new Map<Id, Asset>();       
        
        String listAccount = 'SELECT Id, ClasseClient__c,EF_AdresseFacturation1__c, '+
            'EF_AdresseFacturation2__c, EF_AdresseFacturation3__c, '+
            'EF_CodePostalFacturation__c, EF_VilleFacturation__c, '+
            'EF_AdresseFacturation4__c, EF_AdresseFacturation5__c,EF_AdresseFacturation6__c ,'+
            'Site_AdresseComplement4__c, Site_AdresseFacturation5__c, Site_AdresseFacturation6__c ,'+
            'SS_Site_web__c, SS_Marque__c, '+
            'SS_Region__c, Site_AdresseComplement1__c, '+
            'Site_AdresseComplement2__c, Site_AdresseComplement3__c, '+
            'Site_CodePostal__c, Site_MatriculeCompteurActif__c, Site_Ville__c '+
            'FROM Account '+
            'WHERE RecordType.DeveloperName = \'Foyer\'';
        
        return Database.getQueryLocator(listAccount);
    }
    
    public void execute(Database.BatchableContext bc, List<Account> accountList){
        
        Set<Id> accountIds = new Set<Id>();
        accountToEFsMap = new Map<Id, List<EntiteFacturation__c>>();      
        
        List<Account> accountsToUpdate = new List<Account>();
        
        for (Account acc : accountList) {
            accountIds.add(acc.Id);
        }
        
        List<EntiteFacturation__c> listEF =  [SELECT Id, CompteClient__c,NomVoie__c,NumeroVoie__c, AdresseComplement__c, AdresseComplement2__c,
                                              AdresseComplement3__c, CodePostal__c, Ville__c,AdresseComplement4__c
                                              FROM EntiteFacturation__c 
                                              WHERE CompteClient__c IN :accountIds];
        
        for (EntiteFacturation__c ef : listEF) {
            if (!accountToEFsMap.containsKey(ef.CompteClient__c)) {
                accountToEFsMap.put(ef.CompteClient__c, new List<EntiteFacturation__c>());
            }
            accountToEFsMap.get(ef.CompteClient__c).add(ef);
        }
        
        Set<Id> accountMonoEF = new Set<Id>();
        for (Id accId : accountToEFsMap.keySet()) {
            if (accountToEFsMap.get(accId).size() == 1) {
                accountMonoEF.add(accId);
            }
        }
        
        Map<Id, Asset> accountToAssetMap = new Map<Id, Asset>();
        Map<Id, Site__c> accountToSiteMap = new Map<Id, Site__c>();
        
        if (!accountMonoEF.isEmpty()) {
            /*List<Asset> assets = [SELECT Id, Name, AccountId, Marque__c, Site_web__c, Region__c  
                                  FROM Asset 
                                  WHERE AccountId IN :accountMonoEF];*/
            
            List<Site__c> sites = [SELECT Id, CompteClient__c,NumVoie__c, NomVoie__c, AdresseComplement__c, AdresseComplement2__c, 
                                   AdresseComplement3__c, CodePostal__c, MatriculeCompteurActif__c, Ville__c,AdresseComplement4__c
                                   FROM Site__c 
                                   WHERE CompteClient__c IN :accountMonoEF];
            
         /*  for (Asset asset : assets) {
                accountToAssetMap.put(asset.AccountId, asset);
            }*/
            
            for (Site__c site : sites) {
                accountToSiteMap.put(site.CompteClient__c, site);
            }
        }
        
        for (Id accId : accountMonoEF) {
            Account acc = null;
            
            // Trouver l'account correspondant dans la liste accountList
            for (Account a : accountList) {
                if (a.Id == accId) {
                    acc = a;
                    break;
                }
            }
            
            // Vérifier si on a trouvé un compte correspondant
            if (acc == null) {
                continue; 
            }
            
            if (accountToEFsMap.containsKey(acc.Id) && accountToEFsMap.get(acc.Id).size() == 1) {
                EntiteFacturation__c singleEF = accountToEFsMap.get(acc.Id)[0];
                acc.EF_AdresseFacturation1__c = singleEF.AdresseComplement__c;
                acc.EF_AdresseFacturation2__c = singleEF.NomVoie__c;
                acc.EF_AdresseFacturation3__c = singleEF.NumeroVoie__c;
                acc.EF_AdresseFacturation4__c = singleEF.AdresseComplement2__c;
                acc.EF_AdresseFacturation5__c = singleEF.AdresseComplement3__c;
                acc.EF_AdresseFacturation6__c = singleEF.AdresseComplement4__c;
                acc.EF_CodePostalFacturation__c = singleEF.CodePostal__c;
                acc.EF_VilleFacturation__c = singleEF.Ville__c;
            }
            
           /* if (accountToAssetMap.containsKey(acc.Id)) {
                Asset asset = accountToAssetMap.get(acc.Id);
                acc.SS_Site_web__c = asset.Site_web__c;
                acc.SS_Marque__c = asset.Marque__c;
                acc.SS_Region__c = asset.Region__c;
            }*/
            
            if (accountToSiteMap.containsKey(acc.Id)) {
                Site__c site = accountToSiteMap.get(acc.Id);
                acc.Site_AdresseComplement1__c = site.AdresseComplement__c;
                acc.Site_AdresseComplement2__c = site.NomVoie__c;
                acc.Site_AdresseComplement3__c = site.NumVoie__c;
                acc.Site_AdresseComplement4__c = site.AdresseComplement2__c;
                acc.Site_AdresseFacturation5__c = site.AdresseComplement3__c;
                acc.Site_AdresseFacturation6__c = site.AdresseComplement4__c;
                acc.Site_CodePostal__c = site.CodePostal__c;
                acc.Site_MatriculeCompteurActif__c = site.MatriculeCompteurActif__c;
                acc.Site_Ville__c = site.Ville__c;
            }
            
            
            accountsToUpdate.add(acc);
        }
        
        List<Database.SaveResult> srList = database.update(accountsToUpdate, false);
        
        for(Database.SaveResult sr : srList){
            if(!sr.isSuccess()){
                s+=sr.getErrors() + '\n';
                system.debug('-- ' + sr);
            }
        }
    }
    
    public void finish(Database.BatchableContext bc){
        
        
    }
}