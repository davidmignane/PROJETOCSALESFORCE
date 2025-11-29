@isTest global with sharing class RapCalloutMock implements HttpCalloutMock {
    String type { get; set; }
    Integer statusCode { get; set; }

    public RapCalloutMock(String responseType,Integer status){
        type = responseType;
        statusCode = status;
    }

    global HTTPResponse respond(HTTPRequest req) {
        //System.assertEquals('https://int.api.suez.com:8065/api/rap/v1/addresses/addVerifyAdress?hexaviaCode=1751453&streetName=&NameCompelement=&streetNumber=&streetExt=&streetComplement=&zipCode=92800&inseeCode=&cityName=PUTEAUX&cityComplement=&country=FRANCE&language=FRA', req.getEndpoint());
        //System.assertEquals('GET', req.getMethod());
        System.debug('ENDPOINT '+req.getEndpoint());

        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        if (type == 'CITY') {
            res.setBody(TestDataFactory.getCityJson());
        }else if(type == 'STREET') {
            System.debug('STREET');
            res.setBody(TestDataFactory.getSteetJson());
        }else if(type == 'ADDVERIFY') {
            System.debug('ADDVERIFY');
            res.setBody(TestDataFactory.getAddVerifyJson());
        }else if(type == 'ADDNORMALIZE') {
            System.debug('ADDNORMALIZE');
            res.setBody(TestDataFactory.getAddNormalizedJson());
        }else {
            res.setBody('{"example":"test"}');
        }
        res.setStatusCode(statusCode);
        return res;
    }

}