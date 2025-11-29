/**
 * @description       :Rattrapage WS247 Event Factory 
 * @author            : david.diop.ext@suez.com
 * @group             :
 * @last modified on  : 09-05-2025
 * @last modified by  : David mignane DIOP
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   09-05-2025   david.diop.ext@suez.com   Initial Version
 * 05/09/2025 - DD - 385408- Empecher l'exécution concurrent de 2 instances du batch de Rattapage 
 **/
public with sharing class SYNC_RattrapageWS247EventFactory implements Schedulable{
    List<String> ParcoursList = new List<String>{'Prospect','DeposeIndex','Depart','Arrivee','DiagAss','Sirene'};
    public void execute(SchedulableContext sc){
        List<BatchRattrapageWS247Event__e> rattrapageEventRecord = new List<BatchRattrapageWS247Event__e>();
        for (String parcours : ParcoursList) {
            BatchRattrapageWS247Event__e rattrapageEvent = new BatchRattrapageWS247Event__e(
                Parcours__c = parcours
            );
            rattrapageEventRecord.add(rattrapageEvent);
        }
        EventBus.publish(rattrapageEventRecord);
    }
}