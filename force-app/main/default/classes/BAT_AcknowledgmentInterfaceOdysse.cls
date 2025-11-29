/**
 * @description       : 
 * @author            : Maissa Seck
 * @group             : 
 * @last modified on  : 06-06-2023
 * @last modified by  : David Mignane Diop
**/
public with sharing class BAT_AcknowledgmentInterfaceOdysse implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts {

    // public final InterfaceEntityBatchWrapper.BatchInputParameters params ;
    public String entity ;
    public static final String DATEFORMAT = 'yyyy-MM-dd\'T\'HH:mm:ss.SSS\'Z\'';
    public String entityName ;
    public String diffResolutionErreur ;
    public String diffResolutionAttente ;
    public String minAckDateTime ;
    public String host ;
    public String key ;
    public Integer nbrAckMax ;
    public Integer maxProcessedRecords ;
    public Map<Id, APIM_API_BodyWrapper> bodyAPI;
    public String statutFluxODY ;
    public String codeSysteme ;
    public String idMessage ;

    public BAT_AcknowledgmentInterfaceOdysse(String entity) {
        this.entity = entity ;
        System.debug('####   ####');
        bodyAPI = new Map<Id, APIM_API_BodyWrapper>();
        // params = parameters;
        // System.debug('++++++ Params: '+parameters);
        entityName = entity.substringBefore('Interface__c');
        statutFluxODY = 'StatutFlux'+entityName+'ODY__c';
        codeSysteme = 'TECH_Code_'+entityName+'_Systeme__c';
        idMessage = 'TECH_ID_Flux_'+entityName+'_Message__c';
        System.debug('++++++ EntityName: '+entityName);
    }
    public Database.querylocator start(Database.BatchableContext bc){
        System.debug('##### START #####');
        String query ;

        Map<String, Integer> metadata = new Map<String, Integer>();
        List<SYNC_MDT001_ParametrageSynchro__mdt> metas = [SELECT QualifiedApiName,Valeur__c FROM SYNC_MDT001_ParametrageSynchro__mdt where QualifiedApiName in ('DelaiResolutionMaxAttente','DelaiResolutionMaxErreur', 'NbAckMax', 'MaxProcessedRecords', 'MinAckDateTime', 'key', 'host') ];
        for (SYNC_MDT001_ParametrageSynchro__mdt meta : metas) {
            if (metas.size() > 0) {
            System.debug('ApiNAme++++++ '+meta.QualifiedApiName);
            if(meta.QualifiedApiName == 'MinAckDateTime'){
                minAckDateTime = meta.Valeur__c;
            }else if(meta.QualifiedApiName == 'host'){
                host = meta.Valeur__c;
            }else if(meta.QualifiedApiName == 'key'){
                key = meta.Valeur__c;
            }
            else {
                metadata.put(meta.QualifiedApiName,Integer.valueOf(meta.Valeur__c));
            }
        }
    }
        System.debug('entity ' +entityName);
        // String entityName = this.params.entity.substringBefore('Interface__c');
        
        try {
             diffResolutionErreur = System.now().addMinutes(- metadata?.get('DelaiResolutionMaxErreur')).formatGmt(DATEFORMAT) ;
             diffResolutionAttente = System.now().addMinutes(- metadata?.get('DelaiResolutionMaxAttente')).formatGmt(DATEFORMAT) ;
             nbrAckMax = metadata?.get('NbAckMax');
             //host = metadata?.get('host');
             //key = metadata?.get('key');
            //  minAckDateTime =  DateTime.newInstanceGMT(2022, 01, 01, 00, 00, 00).formatGmt(DATEFORMAT);
             maxProcessedRecords = metadata?.get('MaxProcessedRecords');
             System.debug('diffResolutionErreur '+diffResolutionErreur);
             System.debug('diffResolutionErreur '+diffResolutionErreur);
             System.debug('NbAckMax '+nbrAckMax);
             System.debug('MaxProcessedRecords '+maxProcessedRecords);
             System.debug('MinAckDateTime '+minAckDateTime);
             System.debug('Host '+host);
             System.debug('Key '+key);
            //AND CreationDate > DateResolutionErreur
            // AND CreationDate > DateResolutionAttente
            query =  'SELECT Id,TentativeImport__c, StatutAck__c, MsgErreur__c, DateAck__c, CreatedDate, LastModifiedDate,'+statutFluxODY+','+codeSysteme+','+idMessage+
                            ' FROM '+entity+
                            ' WHERE StatutAck__c = null '
                            + 'AND(('+statutFluxODY+' =\'ERREUR\' AND createdDate <= '+diffResolutionErreur+')'
                            + 'OR ('+statutFluxODY+' =\'ATTENTE\' AND createdDate <= '+diffResolutionAttente+')'
                            + 'OR '+statutFluxODY+' =\'IMPORTE\''
                            + 'OR '+statutFluxODY+' =\'BYPASS\')'
                            +'AND '+idMessage+' != null AND createdDate > '+minAckDateTime+''
                            +' LIMIT '+maxProcessedRecords+'';

        } catch (Exception e) {
            
            System.debug('Cause '+e.getCause());
            System.debug('message '+e.getMessage());
            System.debug('Line '+e.getLineNumber());
            
        }
        System.debug('##### QUERY #######' +query);
        System.debug('##### END STRT #####');
        System.debug('##### Query STRT ##### '+Database.getQueryLocator(query));
        return Database.getQueryLocator(query);

                
    }
    public void execute(Database.BatchableContext bc, List<Sobject> entities){
        System.debug('##### EXECUTE #####');
        SYNC_MDT001_ParametrageSynchro__mdt MaxParallelAckBatchesMeta = [SELECT QualifiedApiName,Valeur__c FROM SYNC_MDT001_ParametrageSynchro__mdt where QualifiedApiName ='MaxParallelAckBatches'  LIMIT 1];
        
        //List<AsyncApexJob> jobsList = [SELECT ApexClass.Name, Status FROM AsyncApexJob WHERE Status = 'Processing' AND JobType = 'BatchApex' AND ApexClass.Name LIKE '%Acknowledgment%'];
        
        List<AsyncApexJob> jobs = [SELECT ApexClass.Name, Status FROM AsyncApexJob WHERE Status NOT IN ('Completed', 'Aborted', 'Failed', 'Queued') AND JobType = 'BatchApex' AND ApexClass.Name LIKE '%Acknowledgment%'];
        System.debug('++++++Jobs+++++ '+jobs);
        if(jobs.size() <= integer.valueof(MaxParallelAckBatchesMeta.Valeur__c)){
        List<SObject> finalList = new List<SObject>();
        List<String> statusList = new List<String>{'IMPORTE', 'BYPASS', 'ATTENTE', 'ERREUR'};
        for(Sobject entity : entities){
            Boolean isStatusChanged = false;
            Boolean hasError = false;
            System.debug('### IN LOOP ###');
            SObject obj = (SObject) Type.forName('Schema', this.entity).newInstance();
            obj = (SObject) entity;
            String createDate =  ((Datetime) obj?.get('CreatedDate')).formatGmt(DATEFORMAT);
            if(String.valueOf(obj?.get(statutFluxODY)) == 'IMPORTE' || String.valueOf(obj?.get(statutFluxODY)) == 'BYPASS'){
                obj.put('StatutAck__c', 'OK');
                obj.put('MsgErreur__c', '');
                isStatusChanged = true;
            } else if ((String.valueOf(obj?.get(statutFluxODY)) == 'ATTENTE') || (String.valueOf(obj?.get(statutFluxODY)) == 'ERREUR' )){//(obj?.get(statutFluxODY) == 'ATTENTE' && obj?.get(CreatedDate) > diffResolutionAttente) || (obj?.get(statutFluxODY) == 'ERREUR' && obj ?.get(CreatedDate) > diffResolutionErreur)
                obj.put('StatutAck__c', 'KO');
                isStatusChanged = true;
                hasError = true;
        }// else if ((obj?.get(statutFluxODY) == 'TRAIT' || obj?.get(statutFluxODY) == 'PRET') && obj?.get(CreatedDate) > diffResolutionErreur){
            // obj.put('StatutAck__c', 'KO');
            // }}
             else {
                obj.put('MsgErreur__c', 'Enregistrement coincé dans un statut d\'intégration SF inattendu');
            }
            if(isStatusChanged){
                APIM_API_BodyWrapper body = new APIM_API_BodyWrapper();
                body.Objet = entityName.toUppercase();
                body.CodeSysteme = (String)obj?.get(codeSysteme) != null ? (String)obj?.get(codeSysteme) : '';
                body.IdMessage = (String)obj?.get(idMessage) != null ? (String)obj?.get(idMessage) : '';
                body.CodeRetour = (String)obj?.get('StatutAck__c');
                body.CodeErreur = hasError ? (String)obj?.get(statutFluxODY) : '';
                String msg = (String)obj?.get('MsgErreur__c') != null ? (String)obj?.get('MsgErreur__c') : '';
                if(msg.length()>2000){
                    msg = msg.SubString(0,2000);
                    System.debug('+++++++++Message++++++ '+msg);
                }else {
                    System.debug('+++++++++MessageElse++++++ '+msg);
                }
                body.LibelleErreur = hasError ? msg : '';
                bodyAPI.put((String)obj?.get('Id'), body);
                System.debug('##### Bodies #####: '+bodyAPI.values());
            }
            // obj.put('StatutAck__c', 'OK'); 
            // finalList.add(obj);
            // System.debug('##### List #####: '+finalList);
        }
        if(!Test.isRunningTest()){
        	sendStatutAckCallout();
            }
        // update finalList;
        // Long endT = System.Now().getTime()+5000;
        // while(System.Now().getTime() < endT){
        //     System.debug('+++++++++++Boucle+++++++++');
        // }
        bodyAPI.clear();
        } else {
            System.debug('+++++++JobExecute+++++++++++');
        }
        System.debug('##### EXECUTE END #####');

    }

    public void finish(Database.BatchableContext bc){
        System.debug('##### BATCH DONE EXECUTING #####');
    }

    public static WebServiceLogs__c createLogRecord(String responseCode,String requestBody,String name,String responseBody,String recordId,String errorMsg,String callnum ,Integer bodyPart ){
        WebServiceLogs__c log = new WebServiceLogs__c();
           log.ResponseCode__c = responseCode;
           log.ResquestBody__c = requestBody;
           log.Name = name;
           log.ResponseBody__c = responseBody;
           log.RecordId__c = recordId;
           log.ErrorMsg__c = errorMsg;
           log.callNum__c = callnum;
           log.bodyRequestPart__c = bodyPart;
           return  log;
   }
    
    public void sendStatutAckCallout(){
        System.debug('++++++++Body++++++ '+bodyAPI.values());
        if(!bodyAPI.values().isEmpty()){
            HttpRequest req = new HttpRequest();
           
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('KeyId', key);  
            req.setMethod('POST'); 
            req.setTimeout(120000);
            req.setEndpoint(host+'api/rcd/1.0/StatutObjet');
            Integer start = 0;
            // Integer i = 0;
            Integer last = start + nbrAckMax;
            List<APIM_API_BodyWrapper> bodyList = new List<APIM_API_BodyWrapper>();
            List<SObject> toUpdate = new List<SObject>();
            Boolean isSuccess;
            List<Id> ids = new List<Id>(bodyAPI.keySet());
            List<WebServiceLogs__c> logList = new List<WebServiceLogs__c>();
            Integer chrono = 0;
            while(start < bodyAPI.values().size()){
                System.debug('Start position : '+start);
                System.debug('End position : '+last);
                for(Integer i = start; i < last && i < bodyAPI.values().size(); i++){
                    bodyList.add(bodyAPI.values()[i]);
                }
                System.debug('Body List : '+bodyList);
                String body = JSON.serialize(bodyList);
                body = body.replaceAll('LibelleErreur','LibelléErreur');
                req.setBody(body);
                System.debug('Api Request: '+req.getBody() + ' - ' + req.getMethod());
                HttpResponse response =  new HttpResponse();
                Http h = new Http();
                response = h.send(req);
                System.debug('--------Response------: '+response.getBody());
                isSuccess = response.getStatusCode() == 200;
                Datetime myDate =  DateTime.now();
                String callnum = myDate.year()+'-'+myDate.month()+'-'+myDate.day()+'-'+myDate.hour()+'-'+myDate.minute()+'-'+myDate.second()+'-'+chrono;
                chrono++;
                //if (body.length() >130000){
                    Integer nbbodypart = Math.round(body.length()/130000);
                    for(Integer i = 0; i <= nbbodypart; i++){
                        String bodyRed ;
                        if(i < nbbodypart){
                             bodyRed = body.substring((i)*130000,(i+1)*130000);
                        }else {
                             bodyRed = body.substring((i)*130000,body.length());
                        }
                        
                        String error;
                        if(isSuccess){
                            error = '';
                        } else {
                            error = String.valueOf(response.getBody());
                        }
                        WebServiceLogs__c log = createLogRecord(String.valueOf(response.getStatusCode()),String.valueOf(bodyRed),'Acknowledgment',String.valueOf(response.getBody()),'',error, callnum, i+1);
                        logList.add(log);
                    }
                //}else{}
                //Integer nbbodypart = partie entiere(body.size()/130 000)
                if(isSuccess){
                    //WebServiceLogs__c log = createLogRecord(String.valueOf(response.getStatusCode()),String.valueOf(body),'Acknowledgment',String.valueOf(response.getBody()),'','','',0);
                    //logList.add(log);
                    //System.debug('--------logggg-----: '+log);
                    System.debug('--------Response Statut 200------: '+response.getBody());
                    System.debug('--------StatusCode------: '+response.getStatusCode());
                    for(Integer i = start; i < last && i < ids.size(); i++){
                        SObject obj = (SObject) Type.forName('Schema', this.entity).newInstance();
                        obj.put('Id', ids[i]); 
                        obj.put('DateAck__c', System.now()); 
                        obj.put('StatutAck__c', bodyAPI.get(ids[i]).CodeRetour); 
                        toUpdate.add(obj);
                    }
                    System.debug('--------List to Update Statut 200------: '+toUpdate);
                }
                else {
                    //WebServiceLogs__c log = createLogRecord(String.valueOf(response.getStatusCode()),String.valueOf(body),'Acknowledgment',String.valueOf(response.getBody()),'',String.valueOf(response.getBody()),'',0);
                   // logList.add(log);
                    //System.debug('--------logggg2-----: '+log);
                    System.debug('--------Response Error------: '+response.getBody());
                    System.debug('--------StatusCode------: '+response.getStatusCode());
                    //return 'Error_during_WS_Call';
                }
                
                bodyList.clear();
                //TSJ HotFix >
                //toUpdate.clear();
                //< TSJ HotFix.
                start = last;
                last = last + nbrAckMax;
                System.debug('Next Start position : '+start);
            }

            	List<Database.SaveResult> sr = Database.update(toUpdate);
                List<Database.SaveResult> sr2 = Database.insert(logList);
                System.debug('Result: '+sr);
            
           
             // update toUpdate;
        }
        }

}