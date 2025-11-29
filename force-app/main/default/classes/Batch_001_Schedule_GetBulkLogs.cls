// ========================================================================================================
// * Organisation  :  Iliade
// * File Name    :  Batch_001_Schedule_GetBulkLogs.cls
// * Description  : Planificateur pour le batch Batch_001_GetBulkLogs
// * Source    :   
// * Date      :  2/11/2022
// * Test Class :   Batch_001_GetBulkLogsTest;Batch_001_GetBulkLogsMock
// * Author    :  Thierry LAM
// ======================================================================================================== 
global class Batch_001_Schedule_GetBulkLogs implements Schedulable {
    global void execute(SchedulableContext ctx) {Database.executeBatch(new Batch_001_GetBulkLogs(),integer.valueof(system.label.Tech_Batch001_SizeScope));}
}