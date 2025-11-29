public with sharing class PPRO_Utils {

    public static final String CONTACT_CODE_CAMPAGNE_BIENVENUE= 'PEA1';
    public static final String CONTACT_CODE_JOURNEY_BIENVENUE= 'PRO1';
    public static final String CONTACT_CODE_CAMPAGNE_INFOS_PROFIL= 'PEA2';
    public static final String CONTACT_CODE_JOURNEY_INFOS_PROFIL ='PRO2';

    public static final String CONTACT_CODE_CAMPAGNE_COORD_FACTURATION ='PEA3';
    public static final String CONTACT_CODE_JOURNEY_COORD_FACTURATION ='PRO2';

    
    public static final String CONTACT_CODE_CAMPAGNE_CONF_IBAN ='PEA4';
    public static final String CONTACT_CODE_JOURNEY_CONF_IBAN ='PRO2';

    public static final String CONTACT_CODE_CAMPAGNE_RATTACHEMENT_CONTRAT ='PEA5';
    public static final String CONTACT_CODE_JOURNEY_RATTACHEMENT_CONTRAT ='PRO3';

    public static final String DEFAULT_URL = 'https://entreprises-eau.suez.fr';


    /**
     * Return all rows of a specific Custom Metadata type using its native getAll(),
     * converted to a Map keyed by DeveloperName, where each value is a Map of
     * field api name -> value.
     *
     * This method does NOT use SOQL. It relies on __mdt.getAll(), exposed via a
     * simple registry that you can extend per CMDT type.
     *
     * How to use:
     *   Map<String, Map<String, Object>> rows =
     *       PPRO_Utils.getAllCmdtAsMapByDeveloperName('PPRO_MDT003_CompanyBrands__mdt');
     *   Map<String, Object> one = rows.get('Some_DeveloperName');
     *
     * If the type is not registered below, the method returns an empty map.
     */
    @AuraEnabled(cacheable=true)
    public static Map<String, Map<String, Object>> getAllCmdtAsMapByDeveloperName(String cmdtApiName) {
        Map<String, Map<String, Object>> result = new Map<String, Map<String, Object>>();
        if (String.isBlank(cmdtApiName)) {
            return result;
        }

        // Dispatch to the concrete getAll() without SOQL
        Map<String, SObject> allRows;
        switch on cmdtApiName {
            when 'PPRO_MDT003_CompanyBrands__mdt' {
                allRows = (Map<String, SObject>) PPRO_MDT003_CompanyBrands__mdt.getAll();
            }
            when else {
                // Not registered -> return empty
                return result;
            }
        }
        if (allRows == null || allRows.isEmpty()) {
            return result;
        }

        // Build field list from describe so we can output a field map per row.
        Schema.SObjectType sObjType = Schema.getGlobalDescribe().get(cmdtApiName);
        if (sObjType == null) {
            return result;
        }
        Schema.DescribeSObjectResult d = sObjType.getDescribe();
        Map<String, Schema.SObjectField> fields = d.fields.getMap();
        List<String> fieldApiNames = new List<String>(fields.keySet());
        if (!fieldApiNames.contains('DeveloperName')) fieldApiNames.add('DeveloperName');
        if (!fieldApiNames.contains('MasterLabel')) fieldApiNames.add('MasterLabel');
        fieldApiNames.sort();

        // Convert each row to Map<field, value>, keyed by DeveloperName
        for (SObject row : allRows.values()) {
            String devName = (String) row.get('DeveloperName');
            if (String.isBlank(devName)) continue;

            Map<String, Object> rowMap = new Map<String, Object>();
            for (String f : fieldApiNames) {
                rowMap.put(f, row.get(f));
            }
            result.put(devName, rowMap);
        }

        return result;
    }
    
    @AuraEnabled(cacheable=true)
    public static   SObject getBrandConfig(String domaine){
        String domainName =(String.isBlank(Site.getBaseUrl()))?DEFAULT_URL:Site.getBaseUrl();
        URL urlObj = new URL(domainName);
        String baseUrl = urlObj.getProtocol() + '://' + urlObj.getHost();
        System.debug('Base URL: ' + baseUrl);

        Map<String, SObject> configMap = new Map<String, SObject>();
      
        Map<String, SObject> result = PPRO_MDT003_CompanyBrands__mdt.getAll();
       
        for(String key :  result.keySet() ){
            SObject cmdRecord =  result.get(key);
             String url = (String ) cmdRecord.get('PPRO_UrlBrand__c');
             if(!configMap.containsKey(url) && !String.isEmpty(url)){
                configMap.put(url, cmdRecord);
            } 
        }
       return configMap.get(baseUrl);
    }
    

     // Résultat renvoyé au Flow
    public class Response {
        @InvocableVariable
        public Boolean success;
        @InvocableVariable
        public String message;
        @InvocableVariable
        public Contact[] interlocuteurs;
    }


 

    @InvocableMethod(label='Alimenter champs MC' description='Déclenche l\'alimentation des champs du Contact pour le marketing à partir du Code Campagne, du Code Journey et de l’Entité de Facturation')
    public static List<Response> alimenterChampsContactMC(List<WrapperClass> requestList){
        Set<Id> efIds = new Set<Id>();
        Set<Id> contactIds = new Set<Id>();
        List<Contact> interlocuteurs = new List<Contact>();
        List<Response> results = new List<Response>();
        Response r = new Response();
         if (requestList == null || requestList.isEmpty()){
            r.success = false;
            r.message = 'Aucune requête fournie';
            results.add(r);
            return results;
        }
         // Charger l’utilisateur courant (ContactId + Raison sociale si besoin)
        User currentUser = [
            SELECT Id, ContactId, Contact.Account.Name
            FROM User
            WHERE Id = :UserInfo.getUserId()
            LIMIT 1
        ];

         for(WrapperClass wr : requestList){
            if (wr != null && wr.entiteFacturationId != null) {
                efIds.add(wr.entiteFacturationId);
            }
            if(wr != null && wr.contactId != null){
               
                contactIds.add(wr.contactId);
            }
           
        }
        Map<Id, EntiteFacturation__c> efById = new Map<Id, EntiteFacturation__c>();
        if (!efIds.isEmpty()) {
            efById = new Map<Id, EntiteFacturation__c>([
                SELECT Id, ODYCompteID__c, CompteClient__r.Name
                FROM EntiteFacturation__c
                WHERE Id IN :efIds
            ]);
        }

        Map<Id, Contact> contactIdsMap = new Map<Id, Contact>();
        if (!contactIds.isEmpty()) {
            contactIdsMap = new Map<Id, Contact>([
                SELECT  Account.Name
                FROM Contact
                WHERE Id IN :contactIds
            ]);
        }
        SObject mapBrands = getBrandConfig('');
        for(WrapperClass wr : requestList){
            Contact contact  = (contactIdsMap.get(wr.contactId) == null)? currentUser.Contact : contactIdsMap.get(wr.contactId);
            if(mapBrands != null){
                    contact.web_CODECAMPAGNE__c = wr.codeCampagne;
                    contact.web_JOURNEY__c = wr.codeJourney;
                    contact.web_SITEWEB__c =(String) mapBrands.get('PPRO_UrlBrand__c');
                    contact.Web_Marque__c =(String) mapBrands.get('Label');
                    contact.web_CODEMARQUE__c = (String) mapBrands.get('Code__c');
                    
                }
            if(wr.entiteFacturationId !=null && efById.containsKey(wr.entiteFacturationId)){
                    EntiteFacturation__c ef = efById.get(wr.entiteFacturationId);
                    contact.Web_Compte__c = ef.ODYCompteID__c;
                    contact.Web_RaisonSociale__c = ef.CompteClient__r.Name;
            }
            else {
                contact.Web_RaisonSociale__c = (contactIdsMap.get(wr.contactId) != null)? contactIdsMap.get(contact.Id).Account.Name:currentUser.Contact.Account.Name;
            }
            interlocuteurs.add(contact);
        }
        if(interlocuteurs.isEmpty()){
            r.success = false;
            r.message = 'Aucune contacts mise à jour';
            results.add(r);
            return results;
        }
        r.success = true;
        r.message = 'champs interlocuteurs mise à jour';
        r.interlocuteurs = interlocuteurs;
        results.add(r);
        
        return results;
    }
    
  

    
    public class WrapperClass {
       @InvocableVariable(required=true)
        public String codeCampagne;
        @InvocableVariable(required=true)
        public String codeJourney;
        @InvocableVariable
        public Id entiteFacturationId;
        @InvocableVariable
        public Id contactId;
    }

       
}