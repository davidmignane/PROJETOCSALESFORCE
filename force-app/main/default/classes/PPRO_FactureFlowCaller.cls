public with sharing class PPRO_FactureFlowCaller {
    public class FlowResult {
        @AuraEnabled public String listeFactures;
        @AuraEnabled public String dateProchaineFacture;
        @AuraEnabled public String soldeCourantCompte;
        @AuraEnabled public String odyCompte;

    }

    @AuraEnabled
    public static FlowResult getFactures(String recordId) {
        Map<String, Object> inputVariables = new Map<String, Object>();
        inputVariables.put('recordId', recordId);

        Flow.Interview.PPRO_WS001_HistoriqueFacturesByEFId flow =
            new Flow.Interview.PPRO_WS001_HistoriqueFacturesByEFId(inputVariables);
        flow.start();

        FlowResult result = new FlowResult();
        result.listeFactures = (String) flow.getVariableValue('listeFactures');
        result.dateProchaineFacture = (String) flow.getVariableValue('dateProchaineFacture');
        result.soldeCourantCompte = (String) flow.getVariableValue('soldeCourantCompte');
        result.odyCompte = (String) flow.getVariableValue('RecordOdyCompteId');
        return result;
    }

public static String getPicklistLabel(String objectName, String fieldName, String apiName) {
    Schema.SObjectType sObjectType = Schema.getGlobalDescribe().get(objectName);
    Schema.DescribeSObjectResult describeSObjectResult = sObjectType.getDescribe();
    Schema.DescribeFieldResult describeFieldResult = describeSObjectResult.fields.getMap().get(fieldName).getDescribe();
    List<Schema.PicklistEntry> picklistEntries = describeFieldResult.getPicklistValues();

    for (Schema.PicklistEntry entry : picklistEntries) {
        if (entry.getValue() == apiName) {
            return entry.getLabel();
        }
    }
    return apiName; 
}
@AuraEnabled
public static String generateFile(String jsonData, String headers, String jsonKeys) {
    //Désérialisation en List<Object>
    List<Object> rawList = (List<Object>) JSON.deserializeUntyped(jsonData);

    //  Conversion en List<Map<String, Object>>
    List<Map<String, Object>> records = new List<Map<String, Object>>();
    for (Object item : rawList) {
        records.add((Map<String, Object>) item);
    }
    //Traitement des en-têtes et des clés
    List<String> headerList = headers.split(';');
    List<String> keyList = jsonKeys.split(';');

    List<String> csvRowValues = new List<String>();
    csvRowValues.add(headers); // Ligne d'en-tête

    //Construction des lignes CSV
    for (Map<String, Object> record : records) {
        List<String> rowValues = new List<String>();
        for (String key : keyList) {
            String normalizedKey = key.trim();
            Object value = record.containsKey(normalizedKey) ? record.get(normalizedKey) : '';
            rowValues.add(value != null ? String.valueOf(value) : '');
        }
        csvRowValues.add(String.join(rowValues, ';'));
    }

    //Ajout du BOM UTF-8 pour Excel
    String bomUtf8 = '\uFEFF';
    String csvFileContent = bomUtf8 + String.join(csvRowValues, '\n');

    //Encodage en base64
    String base64Content = EncodingUtil.base64Encode(Blob.valueOf(csvFileContent));
    return base64Content;
}
    // Define the Facture class to match the JSON structure
    public class Facture {
        public String idDocument;
        public String dateFinalisation; 
        public Decimal montantTtcRestantDu;
        public Decimal montantTtcFacture;
        public String statut;
        public String dateEcheance; 
    }


    @AuraEnabled(cacheable=true)
    public static AssetDetailsWrapper getAssetDetails(String recordId) {
        AssetDetailsWrapper response = new AssetDetailsWrapper();
        try {
            Asset curAsset = [
                SELECT Id,
                       EntiteFacturation__c,
                        EntiteFacturation__r.Name,
                       Site__c,
                       Site__r.Name,
                       StatutService__c,
                       ODYCompteID__c,
                       PPRO_ODY_Compte_Id__c,
                       Matricule_compteur_actif__c,
                       AccountId,
                       Account.Name
                FROM Asset
                WHERE Id = :recordId
                LIMIT 1
            ];

            response.siteName = curAsset.Site__r.Name != null ? curAsset.Site__r.Name : '';
            response.efName = curAsset.Account.Name != null ? curAsset.Account.Name : '';
            response.matricule = curAsset.Matricule_compteur_actif__c != null ? curAsset.Matricule_compteur_actif__c : '';
            response.statut = curAsset.StatutService__c != null ? curAsset.StatutService__c : '';
            response.referenceContrat = curAsset.PPRO_ODY_Compte_Id__c != null ? curAsset.PPRO_ODY_Compte_Id__c : '';

        } catch (Exception e) {
            response.error = e.getMessage();
        }

        return response;
    }

    public class AssetDetailsWrapper {
        @AuraEnabled public String siteName;
        @AuraEnabled public String efName;
        @AuraEnabled public String matricule;
        @AuraEnabled public String statut; 
        @AuraEnabled public String referenceContrat;
        @AuraEnabled public String error;
    }

}