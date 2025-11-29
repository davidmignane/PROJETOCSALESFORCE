/**
 * @author Madicke BALDE
 * @desciption classe de planification du batch de suppression des enregistrements WebServiceLog__c
 */
public with sharing class SchedulePurgeWebServiceLogs_Cls implements Schedulable {
   public void execute(SchedulableContext sc){
      BAT_PurgeLogs batch = new BAT_PurgeLogs();
      Database.executeBatch(batch,2000);
   }
}