/**
 * @description       : 
 * @author            : Maissa Seck
 * @group             : 
 * @last modified on  : 12-06-2022
 * @last modified by  : Maissa Seck
**/
@isTest
public class SendStatutAckMock implements HttpCalloutMock {
    /*public Integer statusCode;
    public String status;
    public String body;
    public SendStatutAckMock(Integer code, String status, String body){
        this.statusCode = code;
        this.status = status;
        this.body = body;
    }*/
    // Implement this interface method
    public HTTPResponse respond(HTTPRequest req) {
        // Optionally, only send a mock response for a specific endpoint
        // and method.
        //System.assertEquals( 'https://int.api.suez.com/rcd-rec/api/rcd/1.0/StatutObjet' , req.getEndpoint(),'test class');
        //System.assertEquals('POST', req.getMethod(),'test class');
        
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"Objet": "ACTEUR","CodeSysteme": "Sys1","IdMessage": "ID1","CodeRetour": "KO",\n'+
            '"CodeErreur": "CodeErr1","LibelléErreur": "LibErr1"},\n'+
            '{"Objet": "COMPTE","CodeSysteme": "sys2","IdMessage": "ID2","CodeRetour": "OK",\n'+
            '"CodeErreur": "CodeErr2","LibelléErreur": "LibErr2"}');
        res.setStatusCode(200);
        res.setStatus('OK');
        return res;
    }
}