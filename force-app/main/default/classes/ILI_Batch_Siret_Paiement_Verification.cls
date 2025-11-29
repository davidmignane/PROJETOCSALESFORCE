/**
 * @description       :
 * @author            : david.diop.ext@suez.com
 * @group             :
 * @last modified on  : 11-05-2025
 * @last modified by  : David mignane DIOP
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   09-08-2025   david.diop.ext@suez.com   Initial Version
 **/
public with sharing class ILI_Batch_Siret_Paiement_Verification implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts {
    public String s;
    public String e;
    public ILI_Batch_Siret_Paiement_Verification() {
        s = '';
        e = '';
    }
    public Database.querylocator start(Database.BatchableContext bc){
        String LimitEF = Label.Limit_Appel_siren;
        String query = 'SELECT Id,Name,ODYCompteID__c,ILI_PaymentSiretStatus__c,SiretPaiementCPP__c,ILI_TECH_CallSiren__c ' +
            'FROM EntiteFacturation__c ' +
            'WHERE SiretPaiementCPP__c != Null AND ILI_PaymentSiretStatus__c = \'A siretiser\''+
            'LIMIT '+LimitEF;
        return Database.getQueryLocator(query);
    }
    public void execute(Database.BatchableContext bc, List<EntiteFacturation__c> efList) {
        Date today = Date.today();
        Integer requestCounter = 0; 
        Integer maxRequestsPerMinute = 30;
        List<EntiteFacturation__c> allEFsToUpdate = new List<EntiteFacturation__c>();
        for (EntiteFacturation__c ef : efList) {
            if (requestCounter >= maxRequestsPerMinute) {
                pauseExecution(60); 
                requestCounter = 0; 
            }
            Map<String, String> inputMap = new Map<String, String>();
            inputMap.put('Input_siret', ef.SiretPaiementCPP__c);
            List<EtablissementResult> etabRes = new List<EtablissementResult>();
            List<Account> accList = new List<Account>();
            // Make the HTTP callout
            
            Flow.Interview.WS_001_Call_Siret_recherche_Etablisssement myFlow = new Flow.Interview.WS_001_Call_Siret_recherche_Etablisssement(inputMap);
            myFlow.start();
            requestCounter++;
            String responseCode = String.valueOf(myFlow.getVariableValue('responseCode'));
            
            if (responseCode.contains('429')) {
                pauseExecution(60); 
                requestCounter = 0;
                e += ef.ODYCompteID__c + ';' + cleanCsvField(ef.Name) + ';' + ef.Id + ';' + ef.SiretPaiementCPP__c + ';erreur 429\n';
                continue;
            } else if (responseCode.contains('404')) {
                ef.ILI_TECH_CallSiren__c = true;
                ef.ILI_TECH_DateTraitement__c = today;
                ef.ILI_TECH_StatusBatchSiretPaiement__c= 'Siret absent dans la base siren';
                s += ef.ODYCompteID__c + ';' + cleanCsvField(ef.Name) + ';' + ef.Id + ';' + ef.SiretPaiementCPP__c + ';Siret absent dans la base siren\n';
            } else if (responseCode.contains('400')) {
                ef.ILI_TECH_CallSiren__c = true;
                ef.ILI_TECH_StatusBatchSiretPaiement__c= 'Siret mal formaté';
                ef.ILI_TECH_DateTraitement__c = today;
                s += ef.ODYCompteID__c + ';' + cleanCsvField(ef.Name) + ';' + ef.Id + ';' + ef.SiretPaiementCPP__c + ';Siret mal formaté\n';
            } else if (responseCode.contains('200')) {
                etabRes = (List<EtablissementResult>) myFlow.getVariableValue('ListOfEtablissements');
                accList = (List<Account>) myFlow.getVariableValue('CollectionEtablissement');
                if (accList == null && etabRes[0].etatAdministratif_c == 'F') {
                    ef.ILI_TECH_CallSiren__c = true;
                    ef.ILI_TECH_StatusBatchSiretPaiement__c= 'Siret inactif';
                    ef.ILI_TECH_DateTraitement__c = today;
                    s += ef.ODYCompteID__c + ';' + cleanCsvField(ef.Name) + ';' + ef.Id + ';' + ef.SiretPaiementCPP__c + ';Siret inactif\n';
                } else if (accList != null) {
                    ef.ILI_TECH_CallSiren__c = true;
                    ef.ILI_TECH_StatusBatchSiretPaiement__c= 'Success';
                    ef.ILI_TECH_DateTraitement__c = today;
                    if (etabRes[0].etatAdministratif_c == 'A') {
                        ef.ILI_PaymentSiretStatus__c = 'Siretisé';
                        s += ef.ODYCompteID__c + ';' + cleanCsvField(ef.Name) + ';' + ef.Id + ';' + ef.SiretPaiementCPP__c + ';Success\n';
                    }
                }
            }
            allEFsToUpdate.add(ef); 
        }
        List<Database.SaveResult> efResults = Database.update(allEFsToUpdate, false);
        for (Database.SaveResult sr : efResults) {
            if (!sr.isSuccess()) {
                s += sr.getErrors() + '\n';
            }
        }
    }
    
    public void finish(Database.BatchableContext bc){
         if (e != '') {            
            e = 'IdOdy Compte; Name; EF ID; Siret Paiement; Raison de l\'erreur \n';
            String currentDate = DateTime.now().format('yyyy-MM-dd');
            ContentVersion EF429 = new ContentVersion();
            EF429.Title = 'EF_429' + currentDate + '.csv'; 
            EF429.PathOnClient = 'EF_429' + currentDate + '.csv';
            EF429.VersionData = Blob.valueOf(e);
            insert EF429;
        }
        if (s != '') {   
            String currentDate = DateTime.now().format('yyyy-MM-dd');            
            ContentVersion errorCv = new ContentVersion();
            errorCv.Title = 'Rapport_Hebdomadaire_EF' + currentDate + '.csv'; 
            errorCv.PathOnClient = 'Rapport_Hebdomadaire_EF' + currentDate + '.csv';
            errorCv.VersionData = Blob.valueOf(s);
            insert errorCv;
        }
    }
    private String cleanCsvField(String field) {
        if (field == null) return '';
        
        
        if (field.contains(';') || field.contains(',')) {
            field = field.replaceAll('[;,]', ' ');
        }
        
        return field;
    }

    private void pauseExecution(Integer seconds) {
        Long endTime = System.currentTimeMillis() + (seconds * 1000);
        while (System.currentTimeMillis() < endTime) {
            // Do nothing, just wait
        }
    }
    
}