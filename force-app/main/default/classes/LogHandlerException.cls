/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 19/11/2024
 * @last modified by  : Ariane TANGUY
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   10-25-2024   david.diop.ext@suez.com   Initial Version
**/
public class LogHandlerException extends Exception {
    
    public static void LogException(Exception e, String RecordId){
        
        String stackTrace = e.getStackTraceString().substringBefore('\n');
        String className = stackTrace.substringAfter('.').substringBefore('.');	
        String methodName = stackTrace.substringBefore(':').substringAfter(className).substringAfter('.');
        
        String queryLimit = 'SOQL Queries used / SOQL Queries allowed: ' + Limits.getQueries() + '/' + Limits.getLimitQueries();
        String dmlLimit = 'Number of records queried /  Number allowed: ' + Limits.getDmlRows() + '/' + Limits.getLimitDmlRows();
        String dmlStat = 'Number of DML statements used / Number allowed: ' +  Limits.getDmlStatements() + '/' + Limits.getLimitDmlStatements();   
        String cpuTime = 'Amount of CPU time (in ms) used / CPU usage time (in ms) allowed: ' + Limits.getCpuTime() + '/' + Limits.getLimitCpuTime();
        
        ErrorLog__c errLog = new ErrorLog__c();
        errLog.ExecutionGovernorLimit__c = String.format('{0}\n{1}\n{2}\n{3}',new List<string>{queryLimit, dmlLimit,dmlStat,cpuTime});
        errLog.ErrorMessage__c = e.getMessage();
        errLog.ErrorType__c = e.getTypeName();
        errLog.LineNumber__c = e.getLineNumber();
        errLog.StackTrace__c = e.getStackTraceString();
        errLog.MethodName__c=methodName;
        errLog.ClassName__c=className;
        errLog.RecordId__c = RecordId;
        database.insert(errLog);        
    } 
    
    public static void logCallouts (String errMsg,String resBody,String resCode,String reqBody,String url,String name,String recordId) {
        
        WebServiceLogs__c wsLog = new WebServiceLogs__c();
        wsLog.ErrorMsg__c = errMsg;
        wsLog.ResponseBody__c = resBody;
        wsLog.ResponseCode__c = resCode;
        wsLog.ResquestBody__c = reqBody;
        if(url.length() > 255){
            wsLog.Url__c = url.left(255);
        } else {
            wsLog.Url__c = url;
        }
        wsLog.Name = name;
        wsLog.RecordId__c = recordId;
        System.debug('logCallouts'+recordId);
        
        database.insert(wsLog);        
    }
}