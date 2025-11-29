public with sharing class SmartCoachController {

@AuraEnabled(cacheable=true)
    public static Map<String, String> getPdsDetails(Id recordId) {
        Map<String, String> result = new Map<String, String>();

        // Récupère le PDS
        PDS__c pds = [
            SELECT Id, ModeRelevePDS__c, ODYPDSID__c, Site__c
            FROM PDS__c
            WHERE Id = :recordId
            LIMIT 1
        ];
        if (pds.ModeRelevePDS__c != '3' || pds.Site__c == null) {
            return result; // retourne map vide
        }
        
       List<Asset> assets = [SELECT Id, StatutService__c,CreatedDate FROM Asset WHERE site__c=: pds.Site__c WITH SECURITY_ENFORCED LIMIT 1  ];
            if (assets.size() <= 0 ) {
                return result;
        }else {
            if (assets[0].StatutService__c != 'Inactif') {
                 // Formate les données demandées
                String servicePoint = '98' + String.valueOf(pds.ODYPDSID__c);
                String contractDate = assets[0].CreatedDate.formatGmt('yyyy-MM-dd');
                result.put('servicePoint', servicePoint);
                result.put('contractDate', contractDate);
                system.debug('AJR dans result'+ result);
                }
            }
        return  result; 
    }


    @AuraEnabled
    public static String getJwtToken(String servicePoint, Date contractDate) {
        Http http = new Http();
        HttpRequest req = new HttpRequest();

        //  Endpoint
        req.setEndpoint('https://int.api.smartcoach.3slab.fr/v1/identities/login');
        req.setMethod('POST');

        //  Headers requis
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('apiKey', 'bKLePv0qcURGILitifhKCBAuczgTD2De'); // 🟢 Très important

        //  Corps de la requête
       Map<String, Object> payload = new Map<String, Object>{
        'servicePoint' => servicePoint,
        'date' => DateTime.newInstance(contractDate, Time.newInstance(0, 0, 0, 0)).formatGmt('yyyy-MM-dd'),
        'service' => 'CM-SMART-COACH-PRO'
    };


        req.setBody(JSON.serialize(payload));

        try {
            HttpResponse res = http.send(req);
            String Token; 
            if (res.getStatusCode() == 200) {
                Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                if (result.containsKey('token')) {
                    //Token = 'eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdnAiOiI5ODkzNzg1NjcwNzQiLCJjYXQiOiIyMDIwLTAxLTAxIiwicHJqIjoiTFlPTk5BSVNFIiwibXAiOiJGYWxzZSIsInVzZXJuYW1lIjoiOTg5Mzc4NTY3MDc0XzIwMjAtMDEtMDEiLCJoYXNRbWF4IjoiRmFsc2UiLCJhdmVyYWdlRGFpbHlXYXRlclVzYWdlIjoiMCIsImV4cCI6MTc1MDc3NzM5Mn0.ZwlU9_esF5EX9Gwnbk1O09jhv92nHOKu8I7Xe64XTd8KB7W8KTFXA9VdXF3g7FCoy7zvLur0eHjse1vJmMRPOlawxnPElaCrtm-eLzS3pKmwCbXVis5WcHEQEGR9NlEsLdkkD_Tv7Vppf2dY6JpsnEdVJFYm3E9vRqgolOOiB7_JeYvNeTcUCHBIlmYbXAnLgVqteuP9eVqSVDClps4dGJhICiVpkwfM8TmIdTRwHwAmK0OlRsUT7DumsHUPwbJCyB1gdCwBFRP_-1yfhp8GYTCGLjkjLOTgavW_kqSl5qDEJR4GlNMhJdy2J9l3pvTA4nlF8QVwCfgUTx5g0Kn5qRv8VqUPj4n7dWBHjxXAsKeczgM_SlSHAEjBREEH2bWcTi2Etwa19xHEOKL4N-BNjv-TSe7FRQTZGOuyZ-ymYMZnnJ7D68P8BRj0YGv_pUbDSWH4MH49QdZeOOUPQzqbrtsHtoPSfihRdX5QH1lcHH60NKE5cYV6jUEOKKLUe_4CxWGrZshOZwtWtDrPdPKuKSSuZQk0y2leQkqZlkv2qhBYfjRz8_jex__yKRxnG33WC9lnj349mH4mAubqY88j-S0Fb6NfCLQ-nD-HASRZ2RHa87KyPxoCxyt1c91EJLBIfhw2l9vVhqsd0X4gi50298LewckaQH3Gd-2WbA_NEQE';
                    return (String) result.get('token'); //Token; 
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
}