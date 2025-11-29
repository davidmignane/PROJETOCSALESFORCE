@isTest
global class FactureHttpMock implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {
        // Simuler la réponse JSON attendue par le Flow
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setStatusCode(200);
        res.setBody('{"listeFactures":"[]","dateProchaineFacture":"2025-12-01","soldeCourantCompte":"100.00","RecordOdyCompteId":"ODY123"}');
        return res;
    }
}