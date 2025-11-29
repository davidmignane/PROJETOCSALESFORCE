global class BAT_AnalyseWSLProd implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts {
    
    global String EFIdString = '';
    global Integer i = 0;
    
    global BAT_AnalyseWSLProd(){
    }
    
    global Database.QueryLocator start(Database.BatchableContext bc){
        
        String qWSL = 'SELECT id, RecordId__c, CreatedDate, ResquestBody__c ' + 
            'FROM WebServiceLogs__c ' + 
            'WHERE Name = \'Maj client ModPerson\' ' + 
            'AND RecordId__c != NULL ' +
            'AND CreatedDate > 2024-03-24T17:38:29.637+02:00 ' +  
            'ORDER BY RecordId__c DESC';
        return Database.getQueryLocator(qWSL);
    }
    
    global void execute(Database.BatchableContext bc, List<WebServiceLogs__c> wslList){
        
        // Get all the related record ids
        Set<String> relatedIdSet = new Set<String>();
        for(WebServiceLogs__c wsl : wslList){
            if(wsl.ResquestBody__c.contains('callFromApexClass":"True') ||
               wsl.ResquestBody__c.contains('Input_ActEnt":"B') ||
               wsl.ResquestBody__c.contains('actEnt=B')){
                   relatedIdSet.add(wsl.RecordId__c);
               }
        }
        
        // Query the related records
        List<EntiteFacturation__c> efList = [SELECT id, ODYCompteID__c, ODYActeurID__c, Civilite__c, Name, 
                                             ClasseClient__c, SIRET__c, LastModifiedDate, RecordType.Name, ActeurEntreprise__c 
                                             FROM EntiteFacturation__c 
                                             WHERE id IN: relatedIdSet];
        
        for (EntiteFacturation__c e : efList) {
            
            String n = e.Name.replace(',', '-').replace(';','');
            String a = e.id + ',' + e.ODYCompteID__c + ',' + e.ODYActeurID__c + ',' + e.Civilite__c + ',' + n + ',' + 
                e.ClasseClient__c + ',' + e.SIRET__c + ',' + e.LastModifiedDate + ',' + e.RecordType.Name + ',' + e.ActeurEntreprise__c + '\n';
            EFIdString += a;
            
            if(EFIdString.length() > 11000000){
                
                String name = 'EFList1706_' + i + '.csv';
                ContentVersion errorCv = new ContentVersion();
                errorCv.Title = name; 
                errorCv.PathOnClient = name;
                errorCv.VersionData = Blob.valueOf(EFIdString);
                insert errorCv;
                
                EFIdString = '';
                i++;
            }
        }
    }
    
    global void finish(Database.BatchableContext bc){
        
        if(EFIdString != ''){
            
            String name = 'EFList1706_' + i + '.csv';
            ContentVersion errorCv = new ContentVersion();
            errorCv.Title = name; 
            errorCv.PathOnClient = name;
            errorCv.VersionData = Blob.valueOf(EFIdString);
            insert errorCv;
        }
    }
}