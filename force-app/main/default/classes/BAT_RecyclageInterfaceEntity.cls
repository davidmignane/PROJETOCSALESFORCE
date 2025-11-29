/**
 * @description       : 
 * @author            : Maissa Seck
 * @group             : 
 * @last modified on  : 02-21-2023
 * @last modified by  : David Mignane Diop
**/
public with sharing class BAT_RecyclageInterfaceEntity implements Database.Batchable<sObject>{
  
    //public final InterfaceEntityBatchWrapper.BatchInputParameters params ;
    public String entityName ;
    public String entity ;

    public BAT_RecyclageInterfaceEntity (String entity) {
        //params = parameters;
        this.entity = entity ;
        entityName = entity.substringBefore('Interface__c');
    }

    public Database.querylocator start(Database.BatchableContext bc){
        String query ;
        List<String> metadataTypesName = new List<String>{'DelaiRejeuAttente','DelaiRejeuErreur','DelaiResolutionMaxAttente','DelaiResolutionMaxErreur'};
        List<SYNC_MDT001_ParametrageSynchro__mdt> mdt = [SELECT QualifiedApiName,Valeur__c 
                                                        FROM SYNC_MDT001_ParametrageSynchro__mdt 
                                                        WHERE QualifiedApiName 
                                                        IN :metadataTypesName ];
        Map<String, Integer> metadata = new Map<String, Integer>();
        for (SYNC_MDT001_ParametrageSynchro__mdt meta : mdt) {
            metadata.put(meta.QualifiedApiName,Integer.valueOf(meta.Valeur__c));
        }
        //DYNAMIC STATUT FIELD COMPOSITION   'StatutFlux{ObjectName}ODY__c'
        String statutFluxODY = 'StatutFlux'+entityName+'ODY__c';
        String dtFormat = 'yyyy-MM-dd\'T\'HH:mm:ss.SSS\'Z\'';
        
        try {
            
            String diffRejeuErreur = System.now().addMinutes(- metadata?.get('DelaiRejeuErreur')).formatGmt(dtFormat) ;
            String diffRejeuAttente = System.now().addMinutes(- metadata?.get('DelaiRejeuAttente')).formatGmt(dtFormat) ;
            String diffResolutionAttente = System.now().addMinutes(- metadata?.get('DelaiResolutionMaxAttente')).formatGmt(dtFormat) ;
            String diffResolutionErreur = System.now().addMinutes(- metadata?.get('DelaiResolutionMaxErreur')).formatGmt(dtFormat) ;
    
            //DYNAMIC QUERY BUILDING 
            query =  'SELECT Id,TentativeImport__c,LastModifiedDate,'+statutFluxODY+
                            ' FROM '+entity+
                            ' WHERE ((((' +statutFluxODY+' = \'ERREUR\' AND DateImport__c < '+ diffRejeuErreur + ')OR ('+statutFluxODY+' = \'PRET\' AND DateImport__c = null))'
                            +' AND CreatedDate > '+ diffResolutionErreur +' ) '
                            +' OR (' +statutFluxODY+' =\'ATTENTE\' AND DateImport__c < '+ diffRejeuAttente  +' AND CreatedDate > '+ diffResolutionAttente +' )) '
                            +'AND StatutAck__c = null';

        } catch (Exception e) {
            System.debug('Cause '+e.getCause());
            System.debug('message '+e.getMessage());
            System.debug('Line '+e.getLineNumber());
        }

        return Database.getQueryLocator(query);

                
    }
        
    public void execute(Database.BatchableContext bc, List<Sobject> entities){
        //List<AsyncApexJob> jobs = [SELECT ApexClass.Name, Status FROM AsyncApexJob WHERE Status NOT IN ('Completed', 'Aborted', 'Failed', 'Queued') AND JobType = 'BatchApex' AND ApexClass.Name LIKE '%Recyclage%' LIMIT 2];
        //System.debug('++++++Jobs+++++ '+jobs);
        //if(jobs.size() <= 1){
        //INCREMENT NUMBER OF TRIES
        List<SObject> finalList = new List<SObject>();
        for(Sobject entit : entities){
            SObject obj = (SObject) Type.forName('Schema', entity).newInstance();
            obj = (SObject) entit;
            Decimal prevVal = (Decimal) (obj?.get('TentativeImport__c') == null ? 0  : obj ?.get('TentativeImport__c') );
            obj.put('TentativeImport__c', prevVal+1); 
            finalList.add(obj);
        }
        update finalList;
        /* }else {
            System.debug('+++++++JobExecute+++++++++++');
        } */
    }

    public void finish(Database.BatchableContext bc){
        System.debug('########## BATCH DONE EXECUTING');
        //List<sObject> listName = [SELECT Id,TentativeImport__c,StatutFluxActeurODY__c FROM ActeurInterface__c];
       // System.debug('updated: '+listName);

    }


}