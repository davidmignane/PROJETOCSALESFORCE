/**
 * @description       :  
 * @author            : Imen JAOUADI
 * @group             : 
 * @last modified on  : 06/02/2025
 * @last modified by  : Imen JAOUADI
**/
public without sharing class BAT_Cases_PassToClosed implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{

    String csvData ;
    public Set<String> caseIds;

    public BAT_Cases_PassToClosed() {
        
        StaticResource resource = [SELECT Body FROM StaticResource WHERE Name = 'csv_CaseList_toClose' LIMIT 1];
        Blob csvBlob = resource.Body;
        String csvContent = csvBlob.toString();
        Set<String> idSET = new Set<String>();
        for (String line : csvContent.split('\n')) {
            String id = line.trim();
            if (!String.isEmpty(id)) {
                idSET.add(id);
            }
        }
        caseIds= idSET;
    }


    public Database.querylocator start(Database.BatchableContext bc){
        
        csvData = '';

        if(Test.isRunningTest()){
            List<Case> caseRecords = [SELECT Id FROM Case];

            // Extract IDs from queried cases
            for (Case cas : caseRecords) {
                caseIds.add(cas.Id);
            }
        }

        String query = 'SELECT Id,Status FROM Case WHERE Id IN :caseIds ';
        return Database.getQueryLocator(query);
    }


    public void execute(Database.BatchableContext bc, List<Case> casesList){

        for(Case cas : casesList){
            cas.Status='Clôturée Traitée Restituée';
        }

        List<Database.SaveResult> results = database.update(casesList, false);
        for(Database.SaveResult r : results){
            if(!r.isSuccess()){
                csvData+=r.getErrors() + '\n';
                system.debug('-- update : result error==> ' + r);
            }
        }

    }

    public void finish(Database.BatchableContext bc){


        if(csvData != ''){
            String name = 'ERR_update_Cases_ToClose.csv';
            ContentVersion errorCv = new ContentVersion();
            errorCv.Title = name; 
            errorCv.PathOnClient = name;
            errorCv.VersionData = Blob.valueOf(csvData);
            insert errorCv;
        }
    }
}