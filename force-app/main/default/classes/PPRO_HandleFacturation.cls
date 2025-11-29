/**
 * @description       : 
 * @author            : Amal Jridi
 * @group             : 
 * @last modified on  : 09-06-2025
 * @last modified by  : Amal Jridi
 * @AJR -362315- Portail
**/
// ========================================================================================================
// * Organisation   :     Portail Pro
// * File Name      :     PPRO_HandleFacturation.cls
// * Description    :     Requête pour LWC facturation
// * Source         :     appelé depuis LWC 
// * Date           :     14/07/2025
// * Test Class :   XXXX
// * Author    :  Amal Jridi
// ========================================================================================================
public with sharing class PPRO_HandleFacturation {
/*
    @AuraEnabled(cacheable=true)
    public static   Map<String, String> getSiteListT(String EFId, String assetId) {
    Map<String, String> response = new Map<String, String>();
    try {
        Asset curAsset = [
            SELECT Id, EntiteFacturation__c, Site__c,Site__r.Name,
             StatutService__c, 
            ODYCompteID__c,PPRO_ODY_Compte_Id__c,Matricule_compteur_actif__c, 
            AccountId,
            Account.Name
            FROM Asset
            WHERE EntiteFacturation__c = :EFId
            AND Id = :assetId
            LIMIT 1
        ];
            response.put('siteName', curAsset.Site__r.Name != null ?  curAsset.Site__r.Name : '');
            response.put('accountName', curAsset.Account.Name != null ? curAsset.Account.Name : '');
            response.put('matricule', curAsset.Matricule_compteur_actif__c != null ? curAsset.Matricule_compteur_actif__c : '');
            response.put('status', curAsset.StatutService__c != null ? curAsset.StatutService__c : '');
            response.put('refContrat', curAsset.PPRO_ODY_Compte_Id__c != null ? curAsset.PPRO_ODY_Compte_Id__c : '');
        
    } catch (Exception e) {
        response.put('error', e.getMessage());
    }
    return response;
}
*/
    @AuraEnabled(cacheable=true)
    public static   Map<String, String> getPdsDetails(String pdsId) {
    Map<String, String> response = new Map<String, String>();
    try {
        pds__c currPds = [
            SELECT Id, 
            CodeFluide__c,  
            ConsommationMoyenneJournaliere__c, 
            ModeRelevePDS__c,  
            EtatPDS__c,
            EmplacementCompteur__c,
            MatriculeCompteurActif__c,
            site__c,
            Name
            FROM pds__c
            WHERE  id= :pdsId
            LIMIT 1
        ];
        if (currPds != null) {
        response.put('Fluide',currPds.CodeFluide__c != null ? getPicklistLabel('pds__c', 'CodeFluide__c', currPds.CodeFluide__c) : '');
        response.put('ModeReleve', currPds.ModeRelevePDS__c != null ? getPicklistLabel('pds__c', 'ModeRelevePDS__c', currPds.ModeRelevePDS__c) : '');
        response.put('Etat', currPds.EtatPDS__c != null ?getPicklistLabel('pds__c', 'EtatPDS__c', currPds.EtatPDS__c) : '');
        response.put('Emplacement',currPds.EtatPDS__c!= null ?  getPicklistLabel('pds__c', 'EmplacementCompteur__c', currPds.EmplacementCompteur__c): '');
        response.put('Conso', currPds.ConsommationMoyenneJournaliere__c != null ? currPds.ConsommationMoyenneJournaliere__c + ' m\u00B3': ''); 
        response.put('Pdsname', currPds.Name);

            if (currPds.Site__c != null) {
                Site__c site = [SELECT Name FROM Site__c WHERE Id = :currPds.Site__c LIMIT 1];
                response.put('SiteName', site.Name != null ? site.Name : '');
                //ASSET request
                 if (site != null) {
                    Asset curAsset = [
                        SELECT Id, Matricule_compteur_actif__c, AccountId
                        FROM Asset
                        WHERE  site__c = :site.id
                        LIMIT 1
                    ]; 
                response.put('Matricule',currPds.MatriculeCompteurActif__c  != null ?  currPds.MatriculeCompteurActif__c : '');//curAsset.Matricule_compteur_actif__c
        }
        }
    }
    } catch (Exception e) {
        response.put('error', e.getMessage());
    }
    return response;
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
    public static String generateFile(String jsonFactures, string headers) {
        List<Facture> factures = (List<Facture>) JSON.deserialize(jsonFactures, List<Facture>.class);        
        // Initialize the list to hold CSV row values
        List<String> csvRowValues = new List<String>();
        csvRowValues.add(headers);
        // Add header row        
        // Iterate over the list of Facture objects and format each row
        for (Facture fac : factures) {
            String idDocument = fac.idDocument != null ? fac.idDocument : '';
            String dateFinalisation = fac.dateFinalisation != null ? fac.dateFinalisation : '';
            String montantTtcFacture = fac.montantTtcFacture != null ? String.valueOf(fac.montantTtcFacture) : '';
            String montantTtcRestantDu = fac.montantTtcRestantDu != null ? String.valueOf(fac.montantTtcRestantDu) : '';
            String statut = fac.statut != null ? fac.statut : '';
            String dateEcheance = fac.dateEcheance != null ? fac.dateEcheance : '';
            
            String rowStr = idDocument + ';' + dateFinalisation + ';' + montantTtcFacture   + ';' + montantTtcRestantDu  + ';' + Statut + ';'+dateEcheance;
            csvRowValues.add(rowStr);
        }
        // Join the CSV rows into a single string
        String csvFileContent = '';
        for (String row : csvRowValues) {
            csvFileContent += row + '\n';
        }
        // Encode the CSV content in base64 with UTF-8 encoding
        String base64Content = EncodingUtil.base64Encode(Blob.valueOf(csvFileContent));
        // Return the base64 encoded content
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
}