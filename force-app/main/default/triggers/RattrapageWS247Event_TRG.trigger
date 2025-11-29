/**
* @description       : 
* @author            : siwar ben hamiada
* @last modified on  : 07-04-2025
* @last modified by  : 
* 
*
**/


trigger RattrapageWS247Event_TRG on BatchRattrapageWS247Event__e (after insert) {
    
    for (BatchRattrapageWS247Event__e event : Trigger.new) {
        String parcoursParam = event.parcours__c;
        if (String.isNotBlank(parcoursParam)) {
            Database.executeBatch(new BAT_RattrapageWS247(parcoursParam),5);
        } 
        
    }
    
}