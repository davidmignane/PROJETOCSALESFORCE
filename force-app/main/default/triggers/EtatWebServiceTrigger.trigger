/**
 * @description       : Trigger sur l'object EtatWebService, permettant de monitorer l'etat des WS
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
trigger EtatWebServiceTrigger on EtatWebService__c (after update) {
    
    // AFTER TRIGGER
    if(Trigger.isAfter){
        
        // AFTER UPDATE TRIGGER
        if(Trigger.isUpdate){
            EtatWebServiceTriggerHandler.afterUpdate(Trigger.oldMap, Trigger.New);
        }
    }
}