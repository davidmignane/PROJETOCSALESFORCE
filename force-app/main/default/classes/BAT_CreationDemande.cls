/**
 * @description       :
 * @author            : Ariane TANGUY
 * @group             :
 * @last modified on  : 
 * @last modified by  :
 **/
public without sharing class BAT_CreationDemande implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    
    public List<Map<String, String>> inputMapList;
    
    public BAT_CreationDemande(List<Map<String,String>> i) {
        inputMapList = i;
    }
    
    public Database.querylocator start(Database.BatchableContext bc){
        String query = 'SELECT id '+
            ' FROM Case' +
            ' LIMIT ' + inputMapList.size();
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<Case> cList){
        
        Integer i = 0;
        for(Case c : cList){
            system.debug('-- ' + inputMapList[i]);
            Map<String, String> m = inputMapList[i];
            creactionDemande.createDossierFlow(m, m.get('recordId'));
            inputMapList.remove(i);
        }
    }
    
    public void finish(Database.BatchableContext bc){
        System.debug('##### BATCH DONE EXECUTING #####');
    }
}