/**
 * @description       : 
 * @author            : Amal Jridi
 * @group             : 
 * @last modified on  : 09-26-2025
 * @last modified by  : Amal Jridi
**/
// ========================================================================================================
// * Organisation   :     Portail Pro
// * File Name      :     PPRO_PDSListController.cls
// * Description    :     Requête pour LWC liste des sites
// * Source         :     appelé depuis LWC 
// * Date           :     24/09/2025
// * Test Class     :     PPRO_PDSListControllerTest   
// * Author         :     Amal Jridi
// ========================================================================================================
public with sharing class PPRO_PDSListController {

    @AuraEnabled(cacheable=true)
    //Récupérer les assets pds 
    public static List<PDS__c> getPDSByAsset(Id assetId) {
        // Récupérer le site lié à l'asset
        Asset assetRecord = [
            SELECT Id, Site__c
            FROM Asset
            WHERE Id = :assetId
            LIMIT 1
        ];

        if (assetRecord.Site__c == null) {
            return new List<PDS__c>();
        }

        // Récupérer les PDS liés au site
        return [
            SELECT Id, Name, Site__c, PPRO_ModeRelevePDS__c, 
            ModeRelevePDS__c, EtatPDS__c,
            PPRO_Etat_PDS__c, MatriculeCompteurActif__c
            FROM PDS__c
            WHERE Site__c = :assetRecord.Site__c
        ];
    }


    @AuraEnabled(cacheable=true)
    public static PdsDetailsWrapper getPdsDetails(String recordId) {
        PdsDetailsWrapper result = new PdsDetailsWrapper();
        try {
            pds__c currPds = [
                SELECT Id, CodeFluide__c, ConsommationMoyenneJournaliere__c, ModeRelevePDS__c, EtatPDS__c,
                       EmplacementCompteur__c, MatriculeCompteurActif__c, Site__c, Name
                FROM pds__c
                WHERE Id = :recordId
                LIMIT 1
            ];

            if (currPds != null) {
                result.fluide = getLabel(currPds.CodeFluide__c, 'CodeFluide__c');
                result.modeReleve = getLabel(currPds.ModeRelevePDS__c, 'ModeRelevePDS__c');
                result.etat = getLabel(currPds.EtatPDS__c, 'EtatPDS__c');
                result.emplacement = getLabel(currPds.EmplacementCompteur__c, 'EmplacementCompteur__c');
                result.conso = currPds.ConsommationMoyenneJournaliere__c != null ? currPds.ConsommationMoyenneJournaliere__c + ' m³' : '';
                result.pdsName = currPds.Name;

                if (currPds.Site__c != null) {
                    Site__c site = [SELECT Name FROM Site__c WHERE Id = :currPds.Site__c LIMIT 1];
                    result.siteName = site.Name;

                    Asset curAsset = [
                        SELECT Id, Matricule_compteur_actif__c, AccountId
                        FROM Asset
                        WHERE Site__c = :site.Id
                        LIMIT 1
                    ];
                    result.matricule = currPds.MatriculeCompteurActif__c != null ? currPds.MatriculeCompteurActif__c : '';
                }
            }
        } catch (Exception e) {
            result.error = e.getMessage();
        }
        return result;
    }

    // Méthode utilitaire pour récupérer le label d'une picklist
    private static String getLabel(String value, String fieldName) {
        return value != null ? getPicklistLabel('pds__c', fieldName, value) : '';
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

    public class PdsDetailsWrapper {
        @AuraEnabled public String fluide;
        @AuraEnabled public String modeReleve;
        @AuraEnabled public String etat;
        @AuraEnabled public String emplacement;
        @AuraEnabled public String conso;
        @AuraEnabled public String pdsName;
        @AuraEnabled public String siteName;
        @AuraEnabled public String matricule;
        @AuraEnabled public String error;
    }
    /* 
    @AuraEnabled(cacheable=true)
    public static Map<String, String> getRecordData(Id recordId) {
        Map<String, String> result = new Map<String, String>();
        system.debug('AJR getRecordData'+ recordId);
        //Récupère le PDS  
        PDS__c pds = [
            SELECT Id, ModeRelevePDS__c, ODYPDSID__c, Site__c
            FROM PDS__c
            WHERE Id = :recordId
            LIMIT 1
        ];

        if (pds.ModeRelevePDS__c <> '3' || pds.Site__c == null) {
            return result; 
        }
        List<Asset> assets = [SELECT Id, 
                                StatutService__c,
                                CreatedDate 
                                FROM Asset 
                                WHERE site__c=: pds.Site__c 
                                AND  StatutService__c != 'Inactif' LIMIT 1 ];
            if (assets.size() <= 0 ) {
                return result;
        }else {
            if (assets[0].StatutService__c != 'Inactif') {
                String servicePoint = '98' + String.valueOf(pds.ODYPDSID__c);
                String contractDate = assets[0].CreatedDate.formatGmt('yyyy-MM-dd');
                result.put('servicePoint', servicePoint);
                result.put('contractDate', contractDate);
                }
            }
        return  result; 
    } */
    @AuraEnabled(cacheable=true)
    public static Map<String, String> getRecordData(Id recordId, Id assetId) {
    System.debug('AJR getRecordData assetId: ' + assetId);

    Map<String, String> result = new Map<String, String>();

    // Récupération du PDS
    PDS__c pds = [
        SELECT Id, ModeRelevePDS__c, ODYPDSID__c, Site__c
        FROM PDS__c
        WHERE Id = :recordId
        LIMIT 1
    ];
    System.debug('AJR getRecordData: pds ' + pds);

    // Vérification des conditions
    if (pds.ModeRelevePDS__c != '3' || pds.Site__c == null) {
        return result;
    }

    // Récupération des assets actifs liés au site
    List<Asset> assets = [
        SELECT Id, StatutService__c, CreatedDate
        FROM Asset
        WHERE Site__c =: pds.Site__c
        AND StatutService__c != 'Inactif'
        AND id =: assetId
        ORDER BY CreatedDate ASC
        LIMIT 1
    ];
    System.debug('AJR getRecordData: assets ' + assets);

    if (!assets.isEmpty()) {
        Asset asset = assets[0];
        if (asset.StatutService__c != 'Inactif') {
            result.put('servicePoint', '98' + String.valueOf(pds.ODYPDSID__c));
            result.put('contractDate', asset.CreatedDate.formatGmt('yyyy-MM-dd'));
        }
    }

    System.debug('AJR getRecordData: result ' + result);
    return result;
}

    @AuraEnabled
    public static String getJwtToken(String servicePoint, Date contractDate) {
        system.debug('AJR getJwtToken'+ servicePoint+ contractDate  );
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        String endpoint = 'callout:PPRO_SmartCoach';
        req.setEndpoint(endpoint);
        req.setHeader('Content-Type', 'application/json');
        req.setMethod('POST');

        Map<String, Object> payload = new Map<String, Object>{
            'servicePoint' => servicePoint,
            'date' => DateTime.newInstance(contractDate, Time.newInstance(0, 0, 0, 0)).formatGmt('yyyy-MM-dd'),
            'service' => 'CM-SMART-COACH-PRO'
        };
        system.debug('AJR test payload:'+ payload);
        req.setBody(JSON.serialize(payload));
    try {
        HttpResponse res = http.send(req);

        if (res.getStatusCode() == 200) {
            Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            if (result.containsKey('token')) {
                return (String) result.get('token'); 
            } else {
                throw new AuraHandledException('Réponse sans champ "token".');
            }
        } else {
            throw new AuraHandledException('Erreur API : ' + res.getStatusCode() + ' - ' + res.getBody());
        }
    } catch (Exception e) {
        throw new AuraHandledException('Erreur appel SmartCoach : ' + e.getMessage());
    }
}
/*
    @AuraEnabled
    public static String generateFile(String jsonPds, String headers) {
       List<Consommation> consommations = (List<Consommation>) JSON.deserialize(jsonPds, List<Consommation>.class);
        // Initialiser la liste pour contenir les valeurs des lignes CSV
        List<String> csvRowValues = new List<String>();
        // Ajouter la ligne d'en-tête
        csvRowValues.add(headers);
      for (Consommation con : consommations) { 
            // Accédez aux propriétés en utilisant les nouveaux noms qui correspondent au JSON
            String dateReleve = con.horodateReleve != null ? con.horodateReleve : '';
            String modeDeReleve = con.typeReleve != null ? con.typeReleve : ''; 
            String indexValue = con.index != null ? con.index : ''; 
            String consoValue = con.consommation != null ? con.consommation : ''; 

            String rowStr = dateReleve + ';' + modeDeReleve + ';' + indexValue + ';' + consoValue;
            csvRowValues.add(rowStr);
        }
        // Joindre les lignes CSV en une seule chaîne
        String csvFileContent = '';
        for (String row : csvRowValues) {
            csvFileContent += row + '\n';
        }

        // Encoder le contenu CSV en base64 avec l'encodage UTF-8
        String base64Content = EncodingUtil.base64Encode(Blob.valueOf(csvFileContent));

        return  base64Content;
}*/
    public class Consommation {

    public String idCompteur;
    public String horodateReleve; 
    public String typeReleve;     
    public String sourceReleve;   
    public String index;        
    public String consommation;  
    }

    public class FlowResult {
        @AuraEnabled public String listePds;
        @AuraEnabled public String diametre;
    }

    @AuraEnabled
    public static FlowResult getHistoriquePds(String recordId) {
        system.debug('AJR getHistoriquePds'+ recordId);
        Map<String, Object> inputVariables = new Map<String, Object>();
        inputVariables.put('recordId', recordId);

        Flow.Interview.PPRO_WS10_HistoriquePDS flow =
            new Flow.Interview.PPRO_WS10_HistoriquePDS(inputVariables);
        flow.start();
       
        FlowResult result = new FlowResult();
        result.listePds = (String) flow.getVariableValue('listePDS');
        result.diametre = (String) flow.getVariableValue('diametre');

        return result;
    }

}