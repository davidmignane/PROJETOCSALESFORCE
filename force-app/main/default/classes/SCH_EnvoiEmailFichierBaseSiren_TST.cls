@isTest
public class SCH_EnvoiEmailFichierBaseSiren_TST {
    
    @isTest
    public static void testSCH_EnvoiEmailFichierBaseSiren() {
        SCH_EnvoiEmailFichierBaseSiren.IdraportMock =  getFakeId(Report.SObjectType); 
        Datetime now = Datetime.now().addMinutes(1);
        String cronExpression = '0 ' + now.minute() + ' ' + now.hour() + ' ' + now.day() + ' ' + now.month() + ' ? ' + now.year();        
        Test.startTest();
        system.schedule('test schedule',cronExpression ,new SCH_EnvoiEmailFichierBaseSiren());
        Test.stopTest();
    }

     public static String getFakeId(Schema.SObjectType sot){
         Integer s_num = 1;
         String result = String.valueOf(s_num++);
         return sot.getDescribe().getKeyPrefix() + '0'.repeat(12-result.length()) + result;
    }
}