/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 06-06-2024
 * @last modified by  : Ariane TANGUY
**/
public with sharing class SYNC_RecyclageInterfaceEntity implements Schedulable {
    
    public String interfaceName;
    
    public SYNC_RecyclageInterfaceEntity(String entity) {
        System.debug('#### SYNC_RecyclageInterfaceEntity  ####');
        System.debug('#### entity '+entity);
        
        this.interfaceName = entity;
    }
    
    public void execute(SchedulableContext sc){
        BAT_RecyclageInterfaceEntity recycler = new BAT_RecyclageInterfaceEntity(interfaceName);
        Database.executeBatch(recycler, 20);
    }
    
    public static void scheduleJob(String entitySobjectName,String cron) {
        try {
            System.debug('#### entitySobjectName #### '+ entitySobjectName);
            Boolean isValidSobject = Schema.getGlobalDescribe().containsKey(String.valueOf(entitySobjectName));
            System.debug('#### isValidSobject #### '+ isValidSobject);
            
            if (isValidSobject) {
                String entityNameIdentifier  = entitySobjectName.substringBefore('__c');
                String jobName = 'SYNC_BAT000_' + entityNameIdentifier + '_' + System.now().millisecond();
                SYNC_RecyclageInterfaceEntity recycler = new SYNC_RecyclageInterfaceEntity(entitySobjectName);
                System.schedule(jobName, cron, recycler );
            } else {
                throw new InterfaceRecyclageAnomalies.ScheduleBatchException();
            }
        } catch (Exception e) {
            System.debug('Cause '+e.getCause());
            System.debug('message '+e.getMessage());
            System.debug('Line '+e.getLineNumber());
        }
        System.debug('#### SYNC_RecyclageInterfaceEntity  ####');
    }
}