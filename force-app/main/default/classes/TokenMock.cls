@IsTest
global class TokenMock implements HttpCalloutMock {
    global HttpResponse respond(HttpRequest req) {
        HttpResponse res = new HttpResponse();
        res.setStatusCode(200);
        res.setBody('{"access_token":"ABC123"}');
        return res;
    }
}