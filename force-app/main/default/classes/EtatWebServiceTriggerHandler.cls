/**
 * @description       : Batch d'analyse de l'historique des comptes pour les EF flaggées B
 * @author            : Ariane TANGUY
 * @last modified on  : 09-05-2025
 * @last modified by  : siwar ben hamida
 * 27/11/2024 - sbh - Ajout de platform event qui déclench le batch de rattrapage WS247
 * 03/02/2025 - IJA - 364424/374654 - Parcours Siret 24/7
 **/
public class EtatWebServiceTriggerHandler {
    
    /***
     * @description Vérification des parcours lors de la modification du WS
     * @param
     * @return NA
     */
    public static void afterUpdate(Map<id, EtatWebService__c> oldEWSMap, List<EtatWebService__c> newEWSList) {
        for(EtatWebService__c e : newEWSList){
            // Parcours CREATION PROSPECT
            if((e.CreationProspect__c != oldEWSMap.get(e.id).CreationProspect__c ||
                e.MajClientModPerso2__c != oldEWSMap.get(e.id).MajClientModPerso2__c || e.RAP__c != oldEWSMap.get(e.id).RAP__c) &&
            e.MajClientModPerso2__c && e.CreationProspect__c && e.RAP__c){
                // Lancement des batch de rattrapage
                //SBH
                BatchRattrapageWS247Event__e WS247Evt = instancierEvent('Prospect');
                Database.SaveResult results = EventBus.publish(WS247Evt);
                if (results.isSuccess()) {
                    System.debug('Successfully published event.' + results);
                } else {
                    System.debug('error event ');
                }
            }
            
            //Parcours DEPOSE D'INDEX
            if((e.CreationDossier__c != oldEWSMap.get(e.id).CreationDossier__c ||
                e.Creation_Releve__c !=  oldEWSMap.get(e.id).Creation_Releve__c) &&
                e.Creation_Releve__c  &&
            e.CreationDossier__c){
                // Lancement du batch de rattrapage
                BatchRattrapageWS247Event__e  WS247Evt = instancierEvent('DeposeIndex');
                Database.SaveResult results = EventBus.publish(WS247Evt);
                if (results.isSuccess()) {
                    System.debug('Successfully published event.' + results);
                } else {
                    String errorMessage;
                    for (Database.Error err : results.getErrors()) {
                        errorMessage = err.getStatusCode() + ' - ' + err.getMessage();
                        System.debug('error event ' + errorMessage);
                    }
                }
            }
            
            //Parcours DEPART
            if(e.Parcours_Depart__c != oldEWSMap.get(e.id).Parcours_Depart__c && e.Parcours_Depart__c){
                
                // Lancement du batch de rattrapage
                BatchRattrapageWS247Event__e  WS247Evt = instancierEvent('Depart');
                Database.SaveResult results = EventBus.publish(WS247Evt);
                if (results.isSuccess()) {
                    System.debug('Successfully published event.' + results);
                } else {
                    String errorMessage;
                    for (Database.Error err : results.getErrors()) {
                        errorMessage = err.getStatusCode() + ' - ' + err.getMessage();
                        System.debug('error event ' + errorMessage);
                    }
                }
            }
            //Parcours Arrivée
            if((e.Consultation_Mandat__c != oldEWSMap.get(e.id).Consultation_Mandat__c ||
                e.Creation_Mandat__c != oldEWSMap.get(e.id).Creation_Mandat__c  ||
                e.Parcours_Arrivee__c != oldEWSMap.get(e.id).Parcours_Arrivee__c ||
                e.Signature_Mandat__c != oldEWSMap.get(e.id).Signature_Mandat__c) &&
            e.Consultation_Mandat__c && e.Creation_Mandat__c && e.Parcours_Arrivee__c && e.Signature_Mandat__c){
                
                // Lancement du batch de rattrapage
                BatchRattrapageWS247Event__e  WS247Evt = instancierEvent('Arrivee');
                Database.SaveResult results = EventBus.publish(WS247Evt);
                if (results.isSuccess()) {
                    System.debug('Successfully published event.' + results);
                } else {
                    String errorMessage;
                    for (Database.Error err : results.getErrors()) {
                        errorMessage = err.getStatusCode() + ' - ' + err.getMessage();
                        System.debug('error event ' + errorMessage);
                    }
                }
            }
            
            //Parcours DiagAss
            if ((e.CreationProspect__c != oldEWSMap.get(e.id).CreationProspect__c ||
                e.MajClientModPerso2__c != oldEWSMap.get(e.id).MajClientModPerso2__c  ||
                e.CreationDossier__c != oldEWSMap.get(e.id).CreationDossier__c  ||
                e.RAP__c != oldEWSMap.get(e.id).RAP__c) &&
            e.CreationProspect__c && e.MajClientModPerso2__c && e.CreationDossier__c && e.RAP__c ){
                
                // Lancement du batch de rattrapage
                BatchRattrapageWS247Event__e  WS247Evt = instancierEvent('DiagAss');
                Database.SaveResult results = EventBus.publish(WS247Evt);
                if (results.isSuccess()) {
                    System.debug('Successfully published event.' + results);
                } else {
                    String errorMessage;
                    for (Database.Error err : results.getErrors()) {
                        errorMessage = err.getStatusCode() + ' - ' + err.getMessage();
                    }
                }
            }
            
            // Parcours SIRENE
            if(e.Sirene__c != oldEWSMap.get(e.id).Sirene__c && e.Sirene__c){
                
                BatchRattrapageWS247Event__e  WS247Evt = instancierEvent('Sirene');
                Database.SaveResult results = EventBus.publish(WS247Evt);
                if (results.isSuccess()) {
                    System.debug('Successfully published event.' + results);
                } else {
                    String errorMessage;
                    for (Database.Error err : results.getErrors()) {
                        errorMessage = err.getStatusCode() + ' - ' + err.getMessage();
                        System.debug('error event ' + errorMessage);
                    }
                }
            }
        }
    }
    
    public static BatchRattrapageWS247Event__e instancierEvent(String parcoursParam){
        BatchRattrapageWS247Event__e BatchRattrapageWS247EvT = new BatchRattrapageWS247Event__e();
        BatchRattrapageWS247EvT.parcours__c = parcoursParam;
        return BatchRattrapageWS247EvT;
    }
}