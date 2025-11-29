/**
 * @description       : 
 * @author            : Madicke BALDE
 * @group             : 
 * @last modified on  : 10-09-2025
 * @last modified by  : Aymen MTIR
**/
public with sharing class PPRO_InfoBancaireController {
   @TestVisible
    private static Asset  contratMock;
    @AuraEnabled(cacheable=false)
    public static String updateBankAccount(String iban, String titulaire, Id recordId) {

        String idCompte; // TODO reprendre la classe pour aller cherche l'ODY id du compte
        String responseBody = '';
        try {
            Asset asset =(contratMock == null)? [SELECT Id, Name, EntiteFacturation__c, EntiteFacturation__r.ODYCompteID__c FROM Asset WHERE Id = :recordId LIMIT 1]:contratMock;
            HttpRequest request = new HttpRequest();
            request.setEndpoint('callout:PPRO_NC009_MAJIBAN'); 
            request.setMethod('POST');
            // Construct the JSON body
            Map<String, Object> inputMap = new Map<String, Object>();
            inputMap.put('CodeApplicationExterne', 'CRM');
            inputMap.put('IdCompte', '98'+asset.EntiteFacturation__r.ODYCompteID__c); 
            inputMap.put('Iban', iban);
            inputMap.put('Titulaire', titulaire);

            Map<String, Object> cmRcliModBancMap = new Map<String, Object>();
            cmRcliModBancMap.put('input', inputMap);

            Map<String, Object> requestBodyMap = new Map<String, Object>();
            requestBodyMap.put('cmRcliModBanc', cmRcliModBancMap);

            String jsonBody = JSON.serialize(requestBodyMap);
            request.setBody(jsonBody);

            Http http = new Http();
            HttpResponse response = http.send(request);

            if (response.getStatusCode() == 200) {
                responseBody = response.getBody();
                System.debug('API Response: ' + responseBody);
                Map<String, Object> responseBodyMap = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
             
                Map<String, Object> cmRcliModBancMapResponse  = (Map<String, Object> ) responseBodyMap.get('cmRcliModBanc');
                Map<String, Object> outputMap  = (Map<String, Object> ) cmRcliModBancMapResponse.get('output');
                String codeRetour = (String) outputMap.get('codeRetour');
                if(codeRetour == '1'){
                    PPRO_Utils.WrapperClass wr = new PPRO_Utils.WrapperClass();
                    wr.codeCampagne = PPRO_Utils.CONTACT_CODE_CAMPAGNE_CONF_IBAN;
                    wr.codeJourney = PPRO_Utils.CONTACT_CODE_JOURNEY_CONF_IBAN;
                    wr.entiteFacturationId = asset.EntiteFacturation__c;
                    List<PPRO_Utils.Response> responses = PPRO_Utils.alimenterChampsContactMC(new List<PPRO_Utils.WrapperClass>{wr});
                    System.debug('######## responses '+responses);
                    if(responses[0].success){
                         update responses[0].interlocuteurs;
                    }
                }
                //TODO  parse responseBody : success/failure structure
            } else {
                System.debug('API Error: ' + response.getStatusCode() + ' - ' + response.getStatus());
                System.debug('API Error Body: ' + response.getBody());
                throw new AuraHandledException('API Callout Failed: ' + response.getStatusCode() + ' - ' + response.getStatus() + '. Body: ' + response.getBody());
            }

        } catch (System.CalloutException e) {
            System.debug('Callout Exception: ' + e.getMessage());
            throw new AuraHandledException('Callout Error: ' + e.getMessage());
        } catch (Exception e) {
            System.debug('General Exception: ' + e.getMessage());
            throw new AuraHandledException('An unexpected error occurred: ' + e.getMessage());
        }
        return responseBody;
    }

   
    
    @AuraEnabled
    public static Map<String, Object> getBankInfo(String idContrat) {
        Asset contrat = (contratMock == null)? [SELECT Id, Name, EntiteFacturation__r.ODYCompteID__c FROM Asset WHERE Id = :idContrat LIMIT 1]: contratMock;
        HttpRequest request = new HttpRequest();
        request.setEndpoint('callout:PPRO_ContratClient_NC');
        request.setMethod('POST');
        Map<String, Object> requestBody = new Map<String, Object>();
        requestBody.put('reference', new List<String>{ contrat.EntiteFacturation__r.ODYCompteID__c });
        Map<String, Object> paging = new Map<String, Object>();
        paging.put('numberResultsByPage', 2);
        paging.put('pageStartIndex', 0);
        requestBody.put('paging', paging);
        requestBody.put('adresseSite', '');
        request.setBody(JSON.serialize(requestBody));
        Http http = new Http();
        HttpResponse response = http.send(request);
        if (response.getStatusCode() != 200) {
            System.debug(response.getStatusCode());
            throw new AuraHandledException('Failed to call API: ' + response.getStatus());
            
        }
        return (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
    }
}