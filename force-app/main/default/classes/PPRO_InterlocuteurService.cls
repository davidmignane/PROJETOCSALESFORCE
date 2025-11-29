/**
 * @description classe service pour l'objet interlocuteur
 * @author Madicke BALDE
 */
public with sharing class PPRO_InterlocuteurService {
    
    @AuraEnabled(cacheable=true)
    public static User getInfosInterlocuteur(Id idInterlocuteur){
        User u= [SELECT Id, Name, Contact.FirstName,Contact.Title,
                               Contact.Langue__c,Contact.Email, 
                               Contact.TelephoneEtranger__c,Contact.LastName,
                               Contact.MobilePhone, Contact.Salutation,Contact.RecordTypeId,
                               Contact.ModeContactPriviligie__c, 
                               Contact.OtherPhone, Contact.Phone  FROM User WHERE Id =: idInterlocuteur];
        
    
      return u;
    }
    
    @AuraEnabled
    public static Map<String,Object> updateInfosInterlocuteur(String  sObjectInterlocuteur){
        Map<String, Object> result = new Map<String, Object>();
        result.put('error', false);
        try {
             Contact interlocuteur = (Contact) JSON.deserialize(sObjectInterlocuteur, Contact.class);
             PPRO_Utils.WrapperClass wr = new PPRO_Utils.WrapperClass();
             wr.contactId = interlocuteur.Id;
             wr.codeCampagne = PPRO_Utils.CONTACT_CODE_CAMPAGNE_INFOS_PROFIL;
             wr.codeJourney = PPRO_Utils.CONTACT_CODE_JOURNEY_INFOS_PROFIL;
             List<PPRO_Utils.Response> responses = PPRO_Utils.alimenterChampsContactMC(new List<PPRO_Utils.WrapperClass>{wr});
             Contact[] contactTuUpdate = responses[0].interlocuteurs;
             if(responses[0].success){
                 Map<String, Object> fieldsMap = responses[0].interlocuteurs[0].getPopulatedFieldsAsMap();
                for (String fieldName : fieldsMap.keySet()) {
                    // Ignorer l'Id pour éviter les conflits
                    if (fieldName != 'Id' && fieldName !='Account') {
                        interlocuteur.put(fieldName, fieldsMap.get(fieldName));
                    }
                }

             }
             update interlocuteur;
        } catch (Exception e) {
             result.put('error', true);
             result.put('msg', e.getMessage());
        }
       return result;
    }
 
}