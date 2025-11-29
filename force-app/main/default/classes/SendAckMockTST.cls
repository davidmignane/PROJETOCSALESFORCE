/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 09-03-2025
 * @last modified by  : David mignane DIOP 
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   09-03-2025   david.diop.ext@suez.com   Initial Version
**/
@istest
public class SendAckMockTST implements HttpCalloutMock{
	public Integer statusCode;
    public Integer statusCode2;
    public String status;
    public String status2;
    public List<String> body;
    public List<Integer> statusCodes;
    public List<String> statuses;
    public String body2;
    public Integer callCount = 0;
     public SendAckMockTST(Integer code,Integer statusCode2, String status,String status2, List<String> body){
           /*this.statusCode = code;
           this.statusCode2 = statusCode2;
           this.status = status;
           this.status2 = status2;*/
         
		this.statusCodes = new List<Integer>{code, statusCode2};
        this.statuses = new List<String>{status, status2};

          this.body = body;
    }
    public HttpResponse respond (HttpRequest request)
    {
        HttpResponse response = new HttpResponse();
        response.setHeader('Content-Type', 'application/json');
        /*response.setStatus(this.status);
        response.setStatusCode(this.statusCode);*/
        if(callCount <  this.body.size() ){
            response.setStatus(this.statuses[callCount]);
        	response.setStatusCode(this.statusCodes[callCount]);
            response.setBody(this.body[callCount]);
        } else {
            response.setStatus('too many calls');
        	response.setStatusCode(400);
            response.setBody('{"error":"trop"}');
        }
        callCount++;
        System.debug('callCount : ' + response);
        return response;
    }
}