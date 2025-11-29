// ========================================================================================================
// * Organisation  :  Iliade
// * File Name    :  Batch_001_GetBulkLogsMock.cls
// * Description  : Mock pour les API BULK REST API pour Iliade 
// * Source    :  
// * Date      :  17/11/2022
// * Test Class :   
// * Author    :  Thierry LAM
// ========================================================================================================
@isTest
public class Batch_001_GetBulkLogsMock {
    Public class GetBulkRestAPIJobInfoSuccessFailedMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest request) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setStatus('OK');
            res.setBody(GetJobInfoBody(2,1));
            System.debug('###HttpResponse = ' + res.getbody());
            return res;
        }
    }
    Public class GetBulkRestAPIJobInfoSuccessOnlyMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest request) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setStatus('OK');
            res.setBody(GetJobInfoBody(1,0));
            System.debug('###HttpResponse = ' + res);
            return res;
        }
    }
    Public class GetBulkRestAPIJobInfoFailedOnlyMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest request) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setStatus('OK');
            res.setBody(GetJobInfoBody(1,1));
            System.debug('###HttpResponse = ' + res);
            return res;
        }
    }
    private static String GetJobInfoBody(Integer RecordsProcessed, Integer RecordsFailed) {
        return '{"id":"75026000008i18aAAA","operation":"insert","object":"ActeurInterface__c","createdById":"00526000009QBGRAA4","createdDate":"2022-11-17T21:45:32.000+0000","systemModstamp":"2022-11-17T21:47:11.000+0000","state":"JobComplete","concurrencyMode":"Parallel","contentType":"CSV","apiVersion":54.0,"jobType":"V2Ingest","lineEnding":"CRLF","columnDelimiter":"COMMA","numberRecordsProcessed":'+RecordsProcessed+',"numberRecordsFailed":'+RecordsFailed+',"retries":0,"totalProcessingTime":485,"apiActiveProcessingTime":368,"apexProcessingTime":291}';
    }
}