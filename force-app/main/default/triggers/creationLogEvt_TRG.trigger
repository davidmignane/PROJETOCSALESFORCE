/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 11-27-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 * 31/10/2024 - DD - 367677 - Retravailler le flow de synchro EF Ajout message synchro
 * 18/02/2025 - ATA - 367679 : Harmonisation des WSL
**/
trigger creationLogEvt_TRG on creationLogEvent__e (after insert) {
    
    List<WebServiceLogs__c> LogList = new List<WebServiceLogs__c>();
    List<EntiteFacturation__c> EFList = new List<EntiteFacturation__c>();
    
    for (creationlogEvent__e event : Trigger.new) {
        
        WebServiceLogs__c logRecord = WS_CreateLogRecord.webServiceLogCreate(event.ResponseCode__c, 
                                                                             event.ResponseBody__c, 
                                                                             event.ResquestBody__c, 
                                                                             event.Name__c, 
                                                                             event.ErrorMsg__c, 
                                                                             event.RecordId__c
                                                                             );
        LogList.add(logRecord);
        
        //IdPrefix
        if(String.isNotBlank(event.RecordId__c)){
            String IdPrefix = String.valueOf(event.RecordId__c).substring(0,3);
            
            if(IdPrefix == 'a05'){
                EntiteFacturation__c EfRecord =  New EntiteFacturation__c();
                EfRecord.Id = event.RecordId__c;
                EfRecord.TECH_SynchroStatus__c = event.Tech_SynchroStatus__c;
                EfRecord.FirstSyncDate__c = system.today();
                EfRecord.TECH_Bypass__c = True;
                EfRecord.MessageDeSynchronisation__c = event.MessageDeSynchronisation__c;
                EfRecord.ILI_TECH_IsChangedClasseClient__c = event.ILI_TECH_IsChangedClasseClient__c;
                EFList.add(EfRecord);
            }
        }
    }
    
    upsert LogList; 
    if(EFList.size() > 0 ) {
        upsert EFList;
    }
}