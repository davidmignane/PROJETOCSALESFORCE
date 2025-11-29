@isTest 
global class MockHttpCallout implements HttpCalloutMock {

        protected Integer code;
        protected String bodyAsString;
        
        global MockHttpCallout(Integer code, String body) {
            this.code = code;
            this.bodyAsString = body;
        }
        
        global HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(code);
            res.setBody(bodyAsString);
            return res;
        }
    
    
    }