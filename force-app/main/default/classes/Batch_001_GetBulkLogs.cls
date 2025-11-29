// ========================================================================================================
// * Organisation  :  Iliade
// * File Name    :  Batch_001_GetBulkLogs.cls
// * Description  : Récupére les logs des BULK JOB non traités
// * Source    :     appelé depuis Batch_001_Schedule_GetBulkLogs.cls 
// * Date      :  2/11/2022
// * Test Class :   Batch_001_GetBulkLogsTest;Batch_001_GetBulkLogsMock
// * Author    :  Thierry LAM
// ========================================================================================================
global class Batch_001_GetBulkLogs implements Database.Batchable<sObject>, Database.AllowsCallouts {
    
    global IntegrationLogs__c[] start(Database.BatchableContext BC){
        //Récupéreration du scope des job id pour recupérer les logs associés
        List<IntegrationLogs__c> JobIdLst = [SELECT Id,Statut__c,JobID__c 
                                             FROM IntegrationLogs__c 
                                             WHERE Statut__c =: system.label.Tech_Batch001_StatusScope 
                                             AND NombreLigneSoumise__c > 0];
        return JobIdLst;
    }
    @TestVisible
    private static String idLogLibraryMock;
    @TestVisible private static   Map<id,IntegrationLogs__c> IntLogsMapMock = New Map<id,IntegrationLogs__c>();
    global void execute(Database.BatchableContext BC, IntegrationLogs__c[] scope){
        if(!scope.isEmpty()){
            Map<Id,JobInfoRecord> CurJobRecordsMap = New Map<Id,JobInfoRecord>();
            List<ContentVersion> ContVersionLst = New List<ContentVersion>();
            List<ContentDocumentLink> ContDocLinkLst = New List<ContentDocumentLink>();
            Map<id,IntegrationLogs__c> IntLogsMap = New Map<id,IntegrationLogs__c>();
            Map<String,String> JobIntLogMap = New Map<String,String>();
            
            //Récupération de l'ID de job library
            String LogLibraryId = (idLogLibraryMock == null)? [SELECT Id FROM ContentWorkspace WHERE Name =: system.label.Tech_Batch001_LogLibraryName LIMIT 1].Id:idLogLibraryMock;
            for(IntegrationLogs__c CurIntLog : scope){
                //Récupération des logs associées aux job id
                IntegrationLogs__c MyIntLog = (IntegrationLogs__c) CurIntLog;
                String CurJobId = MyIntLog.JobID__c;
                String Operation = 'GetJobInfo';
                String ResultsJobInfo = '';
                
                ResultsJobInfo = DoCallout(Operation,CurJobId);
                JobInfoRecord CurJobInfoRecord = New JobInfoRecord();
                CurJobInfoRecord = (JobInfoRecord) JSON.deserialize(ResultsJobInfo, JobInfoRecord.class);
                CurJobRecordsMap.put(CurJobId,CurJobInfoRecord);
                
                String ResultsSuccesslog = '';
                String ResultsFailedlog = '';
                if(CurJobInfoRecord.numberRecordsProcessed>0){
                    if(CurJobInfoRecord.numberRecordsFailed==0){
                        //Récupération des logs de succès
                        Operation = 'GetJobSuccess';
                        ResultsSuccesslog = DoCallout(Operation,CurJobId);
                        
                    }else if(CurJobInfoRecord.numberRecordsProcessed == CurJobInfoRecord.numberRecordsFailed){
                        //Récupération des logs d'échecs
                        Operation = 'GetJobFailed';
                        ResultsFailedlog = DoCallout(Operation,CurJobId);
                        
                    }else{
                        //Récupération des logs de succès et échecs
                        ResultsSuccesslog = DoCallout('GetJobSuccess',CurJobId);
                        ResultsFailedlog = DoCallout('GetJobFailed',CurJobId);
                    }
                    //Stockage des logs dans contentversion
                    if(!String.isBlank(ResultsSuccesslog)){
                        ContVersionLst.add(new ContentVersion(Title = 'SuccessLogs_'+CurJobInfoRecord.ODYObject+'_'+CurJobId,
                                                              PathOnClient='SuccessLogs_'+CurJobId+'.csv',
                                                              VersionData = Blob.valueOf(ResultsSuccesslog)));
                    }
                    if(!String.isBlank(ResultsFailedlog)){
                        ContVersionLst.add(new ContentVersion(Title = 'FailedLogs_'+CurJobInfoRecord.ODYObject+'_'+CurJobId,
                                                              PathOnClient='FailedLogs_'+CurJobId+'.csv',
                                                              VersionData = Blob.valueOf(ResultsFailedlog)));
                    }
                    JobIntLogMap.put(CurJobId,CurIntLog.id);
                }
            }
            if(ContVersionLst != null && !ContVersionLst.isEmpty()){
                
                insert ContVersionLst;
                
                //Création du lien avec la librairie log pour chaque contentversion
                for(ContentVersion CurContentVersion : [SELECT Id,ContentDocumentId,PathOnClient FROM ContentVersion WHERE Id IN:ContVersionLst]){
                    ContDocLinkLst.add(new ContentDocumentLink(ContentDocumentId = CurContentVersion.ContentDocumentId,ShareType = 'I',Visibility = 'AllUsers',LinkedEntityId = LogLibraryId));
                    string CurTypeJob = CurContentVersion.PathOnClient.replaceAll('.csv', '');
                    string CurJobId = CurTypeJob.substringAfter('_');
                    //Association des logs aux integrationlogs
                    if(IntLogsMap.containsKey(CurJobId)){
                        if (CurTypeJob == 'SuccessLogs_'+CurJobId)
                            IntLogsMap.get(CurJobId).TECH_FichierSuccesLogId__c = CurContentVersion.ContentDocumentId;
                        if(CurTypeJob == 'FailedLogs_'+CurJobId)
                            IntLogsMap.get(CurJobId).TECH_FichierFailedLogId__c = CurContentVersion.ContentDocumentId;
                    }   
                    else{
                        IntLogsMap.put(CurJobId,new IntegrationLogs__c(JobID__c = CurJobId, id = JobIntLogMap.get(CurJobId),
                                                                       TECH_FichierSuccesLogId__c = CurTypeJob == 'SuccessLogs_'+CurJobId ? CurContentVersion.ContentDocumentId : null,
                                                                       TECH_FichierFailedLogId__c = CurTypeJob == 'FailedLogs_'+CurJobId ? CurContentVersion.ContentDocumentId : null,                                               
                                                                       NombreEnregistrement__c = CurJobRecordsMap.get(CurJobId).numberRecordsProcessed,
                                                                       NombreEchecs__c = CurJobRecordsMap.get(CurJobId).numberRecordsFailed,
                                                                       DureeTraitement__c = CurJobRecordsMap.get(CurJobId).totalProcessingTime/1000,
                                                                       Objet__c = CurJobRecordsMap.get(CurJobId).ODYObject,
                                                                       DateIntegration__c = CurJobRecordsMap.get(CurJobId).createdDate,
                                                                       Statut__c = system.label.Tech_Batch001_CompleteStatus));
                    }
                } 
            }
        if(!Test.isRunningTest()){
              if(ContDocLinkLst != null && !ContDocLinkLst.isEmpty() )
                insert ContDocLinkLst;
              
             if(IntLogsMap.values() != null && !IntLogsMap.values().isEmpty())
                upsert IntLogsMap.values();     
        }else {
              IntLogsMapMock=IntLogsMap;
        }
           
    
                      
        }
    }
    
    global void finish(Database.BatchableContext BC){
        System.debug('######## finish');
    }
    
    public static String DoCallout(String Operation,String JobId) {
        //Do callout to BULK REST API
        String Response = '';
        String APIVersion = system.label.Tech_Batch001_API_Version;
        String ServiceDataURL = '/services/data/'+APIVersion+'/jobs/ingest/'; // API to get all jobs
        if (Operation == 'GetJobInfo') ServiceDataURL = ServiceDataURL + JobId; // API to get job info
        if (Operation == 'GetJobSuccess') ServiceDataURL = ServiceDataURL + JobId + '/successfulResults/'; // API to get success job
        if (Operation == 'GetJobFailed') ServiceDataURL = ServiceDataURL + JobId + '/failedResults/'; // API to get failed job
        
        HttpRequest req = new HttpRequest();  
        req.setEndpoint(Url.getOrgDomainUrl().toExternalform()+ ServiceDataURL);
        req.setMethod('GET');
        req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
        try{
            Http h = new Http();
            HttpResponse res = h.send(req);
            if(res.getStatusCode() == 200){
                Response = res.getBody();
                Response = Response.replace('"object":', '"ODYObject":');
            }
        }catch (Exception e) {
            System.debug('Error : ' + e.getMessage() + 'at line number: ' + e.getLineNumber() );    
        }
        return Response;
    }
    public class JobInfoRecord {
        public String id;
        public String operation;
        public String ODYObject;
        public String createdById;
        public DateTime createdDate;
        public String systemModstamp;
        public String state;
        public String concurrencyMode;
        public String contentType;
        public String apiVersion;
        public String jobType;
        public String lineEnding;
        public String columnDelimiter;
        public Integer numberRecordsProcessed;
        public Integer numberRecordsFailed;
        public Integer retries;
        public Decimal totalProcessingTime;
        public Decimal apiActiveProcessingTime;
        public Decimal apexProcessingTime;
        
        public JobInfoRecord (){}
    } 
}