@isTest
private class PPRO_PdfController_Test {
    
    @isTest
    static void getFactureTest(){
       String responseBody='{"codeRetour": "00" }';
       SendAckMock mock = new SendAckMock(200, 'OK', responseBody);
        Test.setMock(HttpCalloutMock.class, mock);
       Test.startTest();
          Map<String,String> response = PPRO_PdfController.getFacture('04949494','0394842383');
       Test.stopTest();
       System.debug('########## response '+response);
       Assert.areNotEqual(null, response, 'response not null');
    }
}