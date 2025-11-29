/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 02-18-2025
 * @last modified by  : David DIOP
 * DD 363501 Synchronisation des commentaires de Demande Iliade > Ody
**/
trigger creationDossierEvt_TRG on creationDossierEvent__e (after insert) {
    System.debug('caseRecord test');
    List<Case> caseList = new List<Case>();
    for (creationDossierEvent__e event : Trigger.new) {
        Case caseRecord =  New Case();
        caseRecord.Id = event.recordId__c;
        caseRecord.ODYDossierID__c = event.dossierId__c;
        if(String.isNotBlank(event.Tech_SynchroStatus__c)){
            caseRecord.Tech_SynchroStatus__c = event.Tech_SynchroStatus__c; 
           /* if(event.Tech_SynchroStatus__c == 'KO' && event.Tech_LastModifiedCommentByUserId__c != null  && String.isNotBlank(String.valueOf(event.Tech_LastModifiedCommentByUserId__c))){
                caseRecord.Tech_LastModifiedCommentByUserId__c =  event.Tech_LastModifiedCommentByUserId__c;
            }*/
        }
        if(event.firstSyncDate__c != null  ){
            caseRecord.FirstSyncDate__c = event.firstSyncDate__c; 
        }
        if(event.Message_de_synchronisation__c != null &&  String.isNotBlank(event.Message_de_synchronisation__c)){
            caseRecord.Message_de_synchronisation__c = event.Message_de_synchronisation__c;
        }
        caseList.add(caseRecord);
        System.debug('caseRecord'+caseRecord);
    }
    System.debug('caseRecord'+caseList);
    upsert caseList;
}