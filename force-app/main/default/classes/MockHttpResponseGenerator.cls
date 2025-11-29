@isTest
global class MockHttpResponseGenerator implements HttpCalloutMock {
    global HttpResponse respond(HttpRequest req) {
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setStatusCode(200);
        // Simuler la réponse JSON attendue par le Flow ou l’External Service
        res.setBody('{"status":"SUCCESS","message":"Facture créée","idFacture":"F12345"}');
        return res;
    }
}