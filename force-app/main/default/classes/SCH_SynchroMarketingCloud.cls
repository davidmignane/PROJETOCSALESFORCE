/**
 * @description       : 
 * @author            : siwar ben hamida
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
/*
 * To launch the schedulable : 
 * system.schedule('', new SCH_SynchroMarketingCloud());
*/
global class SCH_SynchroMarketingCloud implements Schedulable {
    
  global void execute(SchedulableContext sc){
      
           Bat_SynchroMarketingCloud b = new Bat_SynchroMarketingCloud();
           Database.executeBatch(b); 
    }
}