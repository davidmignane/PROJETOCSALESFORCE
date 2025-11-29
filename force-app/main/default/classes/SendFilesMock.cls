/**
 * @description       : 
 * @author            : David DIOP
 * @group             : 
 * @last modified on  : 03-25-2024
 * @last modified by  : David DIOP
**/
@istest
public with sharing class SendFilesMock implements HttpCalloutMock {
    public Integer statusCode;
    public String status;
    public String body;
     public SendFilesMock(Integer code, String status, String body){
           this.statusCode = code;
           this.status = status;
           this.body = body;
    }
    public HttpResponse respond (HttpRequest request)
    {
        HttpResponse response = new HttpResponse();
        response.setHeader('Content-Type', 'application/pdf');
        response.setStatus(this.status);
        response.setStatusCode(this.statusCode);
        response.setBody(this.body);
        return response;
    }
}