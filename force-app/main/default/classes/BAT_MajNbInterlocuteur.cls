/**
 * @description       : Reprise quotidienne (+ variabilisation pour la reprise globale) des valeurs de nbInterlocuteur sur compte
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
public class BAT_MajNbInterlocuteur implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{	
    
    public Boolean repriseGlobale;
    public String s;
    
    public Bat_MajNbInterlocuteur(Boolean r) {
        repriseGlobale = r;
        s = '';
    }
    
    public Database.querylocator start(Database.BatchableContext bc){
        
        // Récuperation de tous les comptes modifiés dans la journée
        String query = 'SELECT Id, NBInterlocuteur__c ' +
            'FROM Account '; 
        if(!repriseGlobale){
            query += 'WHERE LastModifiedDate = TODAY';
        }
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<Account> accountList){
        
        Map<id, Account> accountMap = new Map<id, Account>(accountList);
        List<AggregateResult> relatedContactList = [SELECT count(id)countInter, AccountId
                                                    FROM Contact 
                                                    WHERE AccountId IN: accountMap.keySet() 
                                                    GROUP BY AccountId];
        
        for(AggregateResult a : relatedContactList){
            accountMap.get((String)a.get('AccountId')).NBInterlocuteur__c = (Integer)a.get('countInter');
        }
        
        List<Database.SaveResult> srList = database.update(accountMap.values(), false);
        
        Integer i = 0;
        for (Database.SaveResult sr : srList) {
            if (!sr.isSuccess()) {
                s += accountMap.values()[i] + ';' + sr.getErrors() + '\n';
            }
            i++;
        }
    }
    
    public void finish(Database.BatchableContext bc){
        if(s != ''){
            String name = 'ErrMajNbInterlocuteur_' 
                + system.today().day().format().leftPad(2, '0')
                + system.today().month().format().leftPad(2, '0') + '.csv';
            ContentVersion errorCv = new ContentVersion();
            errorCv.Title = name; 
            errorCv.PathOnClient = name;
            errorCv.VersionData = Blob.valueOf(s);
            insert errorCv;
        }
    }
}