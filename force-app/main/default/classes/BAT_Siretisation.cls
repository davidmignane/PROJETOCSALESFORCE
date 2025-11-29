/**
 * @description       : 
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
public with sharing class BAT_Siretisation implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    
    // EXECUTION : 
    // Bat_Siretisation b = new Bat_Siretisation();
    // Database.executeBatch(b, 10);
    
    public Map<String, String> accIdClasseClient;
    public Map<String, String> odyIdSiret;
    public Map<String, String> nafMap;
    public String s;
    
    public Bat_Siretisation() {
    }
    
    public Database.querylocator start(Database.BatchableContext bc){
        
        // Initiate error string
        s = '';
        
        // Get all SegmentationCodeNaf values
        nafMap = new Map<String, String>();
        List<Transcodification__c> transcoList = [SELECT id, input1__c, output2__c
                                                  FROM Transcodification__c 
                                                  WHERE Type__c = 'SegmentationCodeNaf'];
        for(Transcodification__c t : transcoList){
            nafMap.put(t.input1__c, t.output2__c);
        }
        
        // Get the new classe client
        List<ContentVersion> accIdClClientCV = [Select Id, VersionData 
                                                FROM ContentVersion 
                                                WHERE Title = 'AccIdClasseClient'];
        String s = (accIdClClientCV[0].VersionData).toString();
        List<String> line = s.split('\n'); 
        
        accIdClasseClient = new Map<String, String>();
        for(Integer i = 1; i<line.size(); i++){
            String u = line[i];
            if(u.contains(' , ')){
                u = u.split(' , ')[1];
            }
            string[] t = u.split(',');
            accIdClasseClient.put(t[0], t[1]);
        }
        String accIdString = string.join(new List<String>(accIdClasseClient.keySet()),'\',\'');
        
        // Get the new siret
        List<ContentVersion> idCompteSiretCV = [Select Id, VersionData 
                                                FROM ContentVersion 
                                                WHERE Title = 'IdCompteODYSiret'];
        s = (idCompteSiretCV[0].VersionData).toString();
        List<String> l = s.split('\n'); 
        
        odyIdSiret = new Map<String, String>();
        for(Integer i = 1; i<l.size(); i++){
            String u = l[i];
            if(u.contains(' , ')){
                u = u.split(' , ')[1];
            }
            string[] t = u.split(',');
            odyIdSiret.put(t[0].leftPad(10,'0'), t[1]);
        }
        String odyIdString = string.join(new List<String>(odyIdSiret.keySet()),'\',\'');
        
        // Query the whole thing
        String query = 'SELECT id, ClasseClient__c, Siret__c, ActiviteJuridiqueNAF__c, ' + 
            'VerificationSiretisation__c, NombreEntiteFacturation__c, CodeNAF__c, ODY_Acteur_ID__c ' + 
            ' FROM Account ' + 
            ' WHERE (id IN (\'' + accIdString + '\') OR ODY_Acteur_ID__c IN (\'' + odyIdString + '\'))';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<Account> accountList){
        
        // Loop through all the accounts
        for(Account a : accountList){
            
            // Update the classe client
            if(accIdClasseClient.keySet().contains(a.id)){
                if(a.ClasseClient__c != accIdClasseClient.get(a.id)){
                    a.ClasseClient__c = accIdClasseClient.get(a.id);
                }
            }
            
            // Get the NAF
            if(odyIdSiret.keySet().contains(a.ODY_Acteur_ID__c)){
                if(a.Siret__c != odyIdSiret.get(a.ODY_Acteur_ID__c)){
                    a.Siret__c = odyIdSiret.get(a.ODY_Acteur_ID__c);
                }
                Map<String, String> inputMap = new Map<String, String>();
                inputMap.put('Input_siret', odyIdSiret.get(a.ODY_Acteur_ID__c));
                
                List<EtablissementResult> etabRes = new List<EtablissementResult>();
                List<Account> accList = new List<Account>();
                if(Test.isRunningTest()){
                    EtablissementResult e = new EtablissementResult();
                    e.etatAdministratif_c = 'A';
                    etabRes.add(e);
                    Account acc = new Account(CodeNAF__c = '8110Z');
                    accList.add(acc);
                } else {
                    Flow.Interview.WS_001_Call_Siret_recherche_Etablisssement myFlow = new Flow.Interview.WS_001_Call_Siret_recherche_Etablisssement(inputMap);
                    myFlow.start();
                    etabRes = (List<EtablissementResult>)myFlow.getVariableValue('ListOfEtablissements');
                    accList = (List<Account>)myFlow.getVariableValue('CollectionEtablissement');
                }
                
                if(accList == NULL){
                    system.debug('-- no account found');
                } else {
                    if(a.CodeNAF__c != (accList[0].CodeNAF__c).remove('.')){
                        a.CodeNAF__c = (accList[0].CodeNAF__c).remove('.');
                    }
                    system.debug('-- ' + nafMap.get(a.CodeNAF__c));
                    a.ActiviteJuridiqueNAF__c = nafMap.get(a.CodeNAF__c);
                    if(etabRes[0].etatAdministratif_c == 'A'){
                        a.VerificationSiretisation__c = 'oui';
                    } 
                }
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
        if(s != ''){
            String name = 'ErrSiretisation.csv';
            ContentVersion errorCv = new ContentVersion();
            errorCv.Title = name; 
            errorCv.PathOnClient = name;
            errorCv.VersionData = Blob.valueOf(s);
            insert errorCv;
        }
    }
}