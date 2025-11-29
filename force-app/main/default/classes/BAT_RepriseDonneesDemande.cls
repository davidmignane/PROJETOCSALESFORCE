/**
 * @description       : Code banco et PB sur Case
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
public class BAT_RepriseDonneesDemande implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{	
    
    public Database.querylocator start(Database.BatchableContext bc){
        
        // Recuperation des demandes idoines
        String query = 'SELECT id, CodeBancoPrioritaire__c, Pointbalance__c, Marque__c, EntiteDeFacturationDemande__c, Site__c ' + 
            'FROM Case ' +  
            'WHERE (CodeBancoPrioritaire__c = NULL OR Pointbalance__c = NULL) AND EntiteDeFacturationDemande__c != NULL AND Site__c != NULL';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<Case> caseList){
        
        Set<id> efIdSet = new Set<id>();
        Set<id> siteIdSet = new Set<id>();
        Map<String, List<String>> efSiteIdCaseIdMap = new Map<String, List<String>>();
        for(Case c : caseList){
            if(c.CodeBancoPrioritaire__c == NULL || c.Pointbalance__c == NULL){
                efIdSet.add(c.EntiteDeFacturationDemande__c);
                siteIdSet.add(c.Site__c);
                String s = c.EntiteDeFacturationDemande__c + '' + c.Site__c;
                if(!efSiteIdCaseIdMap.keySet().contains(s)){
                    efSiteIdCaseIdMap.put(s, new List<String>());
                }
                efSiteIdCaseIdMap.get(s).add(c.id);
            }
        }
        
        List<Asset> assetList = [SELECT id, PointBalance__c, CodeBancoPrioritaire__c, EntiteFacturation__c, Site__c, 
                                 StatutService__c, LastModifiedDate
                                 FROM Asset
                                 WHERE EntiteFacturation__c IN: efIdSet
                                 AND Site__c IN: siteIdSet];
        
        Map<String, Asset> assetMap = new Map<String, Asset>();
        for(Asset a : assetList){
            String s = a.EntiteFacturation__c + '' + a.Site__c;
            if(assetMap.keySet().contains(s)){
                if(a.StatutService__c == 'Actif' ||
                   (assetMap.get(s).StatutService__c != 'Actif' &&
                    a.LastModifiedDate > assetMap.get(s).LastModifiedDate)){
                        assetMap.put(s, a);
                    }
            } else {
                assetMap.put(s, a);
            }
        }
        
        Map<id, Case> caseMap = new Map<id, Case>(caseList);
        List<Case> caseToUpdate = new List<Case>();
        for(Asset a : assetMap.values()){
            String s = a.EntiteFacturation__c + '' + a.Site__c;
            if(efSiteIdCaseIdMap.keySet().contains(s)){
                for(String i : efSiteIdCaseIdMap.get(s)){
                    caseMap.get(i).CodeBancoPrioritaire__c = a.CodeBancoPrioritaire__c;
                    caseMap.get(i).PointBalance__c = a.PointBalance__c;
                    caseToUpdate.add(caseMap.get(i));
                }
            }
        }
        
        update caseToUpdate;
    }
    
    public void finish(Database.BatchableContext bc){
    }
}