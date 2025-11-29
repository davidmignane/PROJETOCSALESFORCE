@istest
public class SendAckMock  implements HttpCalloutMock{
public Integer statusCode;
    public Integer statusCode2;
    public String status;
    public String status2;
    public String body;
    public String body2;
     public SendAckMock(Integer code, String status, String body){
           this.statusCode = code;
           this.status = status;
           this.body = body;
    }
    public HttpResponse respond (HttpRequest request)
    {
        HttpResponse response = new HttpResponse();
        response.setHeader('Content-Type', 'application/json');
        response.setStatus(this.status);
        response.setStatusCode(this.statusCode);
        response.setBody(this.body);
        System.debug('###### resp1 '+this.body);
        return response;
    }
}