/**
 * @description       : Batch d'analyse de l'historique des comptes pour les EF flaggées B
 * @author            : Ariane TANGUY
 * @last modified on  : 
 * @last modified by  : 
**/
global class BAT_AnalyseEFPro implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    
    global String EFIdListString = '';
    global String EFIdString = '';
    
    global BAT_AnalyseEFPro() {
    }
    
    global Database.QueryLocator start(Database.BatchableContext bc){
        
        ContentVersion cv = [SELECT id, VersionData 
                             FROM ContentVersion 
                             WHERE PathOnClient = 'EFIdList_B.csv'];
        EFIdListString = cv.VersionData.toString();
        
        String q = 'SELECT id ' + 
            'FROM EntiteFacturation__c ' + 
            'LIMIT ' + EFIdListString.countMatches('\n');
        return Database.getQueryLocator(q);
    }
    
    global void execute(Database.BatchableContext bc, List<EntiteFacturation__c> efList){
        
        String currentId = EFIdListString.left(EFIdListString.indexOf('\n'));
        
        // Query the related records
        EntiteFacturation__c e = [SELECT id, ActeurEntreprise__c, Civilite__c, ClasseClient__c, CompteClient__c, 
                                  LastModifiedDate, Name, ODYActeurID__c, ODYCompteID__c, RecordType.Name, SIRET__c
                                  FROM EntiteFacturation__c 
                                  WHERE id =: currentId.left(18)];
        
        // Get the related historiques
        List<AccountHistory> historyList = [SELECT id, AccountId, DataType, NewValue, OldValue 
                                            FROM AccountHistory 
                                            WHERE AccountId =: e.CompteClient__c
                                            AND DataType = 'RecordType'
                                            ORDER BY AccountId];
        
        String n = e.Name.replace(',', '-').replace(';','');
        String a = e.id + ',' + e.ODYCompteID__c + ',' + e.ODYActeurID__c + ',' + e.Civilite__c + ',' + n + ',' + 
            e.ClasseClient__c + ',' + e.SIRET__c + ',' + e.LastModifiedDate + ',' + e.RecordType.Name + ',' + e.ActeurEntreprise__c;
        if(historyList.size() > 0){
            for(AccountHistory h : historyList){
                EFIdString += a + ',' + h.OldValue + ',' + h.NewValue + '\n';
            }
        } else {
            EFIdString += a + ',,\n';
        }
        EFIdListString = EFIdListString.remove(currentId + '\n');
    }
    
    global void finish(Database.BatchableContext bc){
        
        if(EFIdString != ''){
            
            String name = 'EFPROList2406.csv';
            ContentVersion errorCv = new ContentVersion();
            errorCv.Title = name; 
            errorCv.PathOnClient = name;
            errorCv.VersionData = Blob.valueOf(EFIdString);
            insert errorCv;
        }
    }
}