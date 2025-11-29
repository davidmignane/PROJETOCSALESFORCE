/**
 * @description       : 
 * @author            : Amal Jridi
 * @group             : 
 * @last modified on  : 09-13-2025
 * @last modified by  : Amal Jridi
 * @AJR -383427- Portail
**/
// ========================================================================================================
// * Organisation   :     Portail Pro
// * File Name      :     PPRO_HandleConsommation.cls
// * Description    :     Requête pour LWC consommation
// * Source         :     appelé depuis LWC 
// * Date           :     08/08/2025
// * Test Class     :     PPRO_HandleConsommationTest  
// * Author         :     Amal Jridi
// ========================================================================================================
public with sharing class PPRO_HandleConsommation {

    @AuraEnabled(cacheable=true)
    public static Map<String, String> getRecordData(Id recordId) {
        Map<String, String> result = new Map<String, String>();
        //Récupère le PDS  
        PDS__c pds = [
            SELECT Id, ModeRelevePDS__c, ODYPDSID__c, Site__c
            FROM PDS__c
            WHERE Id = :recordId
            LIMIT 1
        ];
        //system.debug('AJR dans getRecordData'+ pds);
        if (pds.ModeRelevePDS__c <> '3' || pds.Site__c == null) {
            return result; // retourne map vide
        }
        //system.debug('AJR dans getRecordData'+ recordId);
        List<Asset> assets = [SELECT Id, 
                                StatutService__c,
                                CreatedDate 
                                FROM Asset 
                                WHERE site__c=: pds.Site__c 
                                AND  StatutService__c != 'Inactif' LIMIT 1 ];
        //system.debug('AJR dans getRecordData'+ assets);
            if (assets.size() <= 0 ) {
            //system.debug('AJR dans getRecordData 2:'+ result);
                return result;
        }else {
           // system.debug('AJR dans StatutService__c 3:'+ assets);
            if (assets[0].StatutService__c != 'Inactif') {
                 // Formate les données demandées
                String servicePoint = '98' + String.valueOf(pds.ODYPDSID__c);
                String contractDate = assets[0].CreatedDate.formatGmt('yyyy-MM-dd');
                result.put('servicePoint', servicePoint);
                result.put('contractDate', contractDate);
                }
            }
        return  result; 
    }

    @AuraEnabled(cacheable=true)
    public static Map<String, String> getSiteDetails(Id recordId) {
        Map<String, String> result = new Map<String, String>();
        try {
        // Récupère le PDS avec la relation vers le Site
        PDS__c pds = [
            SELECT Site__r.Name
            FROM PDS__c
            WHERE Id = :recordId
            LIMIT 1
        ];
        if (pds.Site__r != null && pds.Site__r.Name != null) {
            result.put('siteName', pds.Site__r.Name);
        }
    } catch (Exception e) {
        result.put('error', e.getMessage());
    }
    return result;
    }

   @AuraEnabled
    public static String getJwtToken(String servicePoint, Date contractDate) {
        system.debug('AJR dans getJwtToken' + servicePoint + contractDate);
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        String endpoint = 'callout:PPRO_SmartCoach';
        system.debug('AJR testendpoint'+ endpoint);
        req.setEndpoint(endpoint);
        req.setMethod('POST');
        system.debug('AJR req'+ req);

        //Corps JSON
        Map<String, Object> payload = new Map<String, Object>{
            'servicePoint' => servicePoint,
            'date' => DateTime.newInstance(contractDate, Time.newInstance(0, 0, 0, 0)).formatGmt('yyyy-MM-dd'),
            'service' => 'CM-SMART-COACH-PRO'
        };
        system.debug('AJR test payload:'+ payload);
        req.setBody(JSON.serialize(payload));
    try {
        HttpResponse res = http.send(req);

        System.debug('AJR Status: ' + res.getStatus());
        System.debug('AJR Body: ' + res.getBody());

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
}
    public class Consommation {

    public String horodateReleve; 
    public String typeReleve;     // Correspond à "typeReleve" dans le JSON
    public String sourceReleve;   // Correspond à "sourceReleve" dans le JSON (peut être null)
    public String index;          // Correspond à "index" dans le JSON
    public String consommation;  
    }
}