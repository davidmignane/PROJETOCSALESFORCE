@IsTest
global class MarketingCloudMock implements HttpCalloutMock {
    
    
        protected Id idcontact;
        protected Id idcase;
     
        
        global MarketingCloudMock(Id idcontact,Id idcase) {
            this.idcontact = idcontact;
            this.idcase = idcase;
        }
    global HttpResponse respond(HttpRequest req) {

        // Construire la réponse JSON comme celle du vrai service
        String jsonResponse = 
        '{ "items": [' +
            '{' +
                '"values": {' +
                    '"emailsubject": "Bonjour siwar",' +
                    '"webviewurl": "www.siwar.com",' +
                    '"caseid": "'+idcase+'"' +
                      
                '},' +
                '"keys": {' +
                    '"jobid": "122720",' +
                    '"subscriberkey": "'+idcontact+'"' +
                '}' +
            '}' +
        '] }';

        HttpResponse res = new HttpResponse();
        res.setStatusCode(200);
        res.setBody(jsonResponse);
        return res;
    }
}