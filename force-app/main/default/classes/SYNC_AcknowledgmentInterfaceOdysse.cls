/**
 * @description       : 
 * @author            : Maissa Seck
 * @group             : 
 * @last modified on  : 01-13-2023
 * @last modified by  : Maissa Seck
**/
public with sharing class SYNC_AcknowledgmentInterfaceOdysse implements Schedulable {

    public String interfaceSObjectName;
    public SYNC_AcknowledgmentInterfaceOdysse(String entity) {
        this.interfaceSObjectName = entity;
}

    // List<SYNC_MDT001_ParametrageSynchro__mdt> mdt = [SELECT QualifiedApiName,Valeur__c FROM SYNC_MDT001_ParametrageSynchro__mdt where QualifiedApiName in ('DelaiResolutionMaxAttente','DelaiResolutionMaxErreur', 'NbAckMax', 'MaxProcessedRecords', 'MinAckDateTime', 'key', 'host') ];
    
    public void execute(SchedulableContext sc){  
        // InterfaceEntityBatchWrapper.BatchInputParameters params = new InterfaceEntityBatchWrapper.BatchInputParameters(interfaceSObjectName,mdt);
        // if (mdt.size() > 0) {
            // BAT_AcknowledgmentInterfaceOdysse accuse = new BAT_AcknowledgmentInterfaceOdysse(params);
            // ID batchprocessid = Database.executeBatch(accuse);
            // AsyncApexJob aaj = [SELECT Id, Status, JobItemsProcessed, TotalJobItems, NumberOfErrors FROM AsyncApexJob WHERE ID =: batchprocessid ];
            // List <AsyncApexJob> job = [SELECT ApexClass.Name, Status FROM AsyncApexJob WHERE Status NOT IN ('Completed', 'Aborted', 'Failed') AND ApexClass.Name = '%Acknowledgment%' LIMIT 1];
            // if(job.isEmpty()){
            // System.debug('+++++No Job++++++++');
            BAT_AcknowledgmentInterfaceOdysse accuse = new BAT_AcknowledgmentInterfaceOdysse(interfaceSObjectName);
            Database.executeBatch(accuse, 50000);
        // }
        // }
    }
}