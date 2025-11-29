global class SCH_UpdateMensualiseEF implements Schedulable {
    
    global void execute(SchedulableContext SC) {
        Bat_UpdateMensualiseEF batch = new Bat_UpdateMensualiseEF();
        Database.executeBatch(batch, 200); 
    }
}