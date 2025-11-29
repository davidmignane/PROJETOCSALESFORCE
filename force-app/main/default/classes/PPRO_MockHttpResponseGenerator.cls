// Classe mock pour les tests de callout HTTP
@isTest
global class PPRO_MockHttpResponseGenerator implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"token":"mocked-jwt-token"}');
        res.setStatusCode(200);
        return res;
    }
}