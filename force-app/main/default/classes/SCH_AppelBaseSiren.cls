/**
 * @description       : 
 * @author            : siwar ben hamida
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
/*
 * To launch the schedulable : 
 * system.schedule('', new SCH_AppelBaseSiren());
*/
public class SCH_AppelBaseSiren implements Schedulable {
    
    public void execute(SchedulableContext sc){
        Database.executeBatch(new Bat_AppelBaseSiren(), 10);
    }
}