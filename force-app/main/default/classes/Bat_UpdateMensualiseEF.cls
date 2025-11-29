/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 10-14-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
public class Bat_UpdateMensualiseEF implements Database.Batchable<SObject>, Database.Stateful, Database.AllowsCallouts {

    public String s;
     // Bat_UpdateMensualiseEF b = new Bat_UpdateMensualiseEF();
    // Database.executeBatch(b, 10);
    
    public Bat_UpdateMensualiseEF() {
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        
         s = '';
        
        String query = 'SELECT Id,Mensualise__c '+
                       'FROM EntiteFacturation__c '+
                       'WHERE Mensualise__c = null';
        
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<EntiteFacturation__c> scope) {
        Set<Id> efIds = new Set<Id>();
        
        for(EntiteFacturation__c ef : scope){
            efIds.add(ef.Id);
        }
        
        
        
        Map<Id, String> efMensuMap = new Map<Id, String>();
        
        for(AggregateResult ar : [
            SELECT EntiteFacturation__c IdEF, COUNT(Id) c
            FROM Asset
            WHERE EntiteFacturation__c IN :efIds
            AND (CompteMensualise__c = 'Oui' OR CompteMensualise__c = 'O')
            AND ContratActif__c = true
            GROUP BY EntiteFacturation__c
        ]){
            efMensuMap.put((Id)ar.get('IdEF'), 'Oui');
        }
        
        
   
        
        List<EntiteFacturation__c> toUpdate = new List<EntiteFacturation__c>();
        for(EntiteFacturation__c ef : scope){
            String newValue = efMensuMap.containsKey(ef.Id) ? 'O' : 'N';
            if(ef.Mensualise__c != newValue){
                ef.Mensualise__c = newValue;
                toUpdate.add(ef);
            }
        }
        
        if(!toUpdate.isEmpty()){
            List<Database.SaveResult> srList = database.update(toUpdate, false);
            for(Database.SaveResult sr : srList){
            if(!sr.isSuccess()){
                s+=sr.getErrors() + '\n';
                system.debug('-- ' + sr);
            }
            
        }
        
        
        
        
    }
        
    }

    public void finish(Database.BatchableContext bc) {
         if(s != ''){
            String name = 'ErrMensualisation.csv';
            ContentVersion errorCv = new ContentVersion();
            errorCv.Title = name; 
            errorCv.PathOnClient = name;
            errorCv.VersionData = Blob.valueOf(s);
            insert errorCv;
        }
    }
}