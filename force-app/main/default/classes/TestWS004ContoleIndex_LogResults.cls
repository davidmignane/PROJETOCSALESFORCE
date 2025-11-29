/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 04-20-2023
 * @last modified by  : David Mignane Diop
**/
@isTest
private class TestWS004ContoleIndex_LogResults{

	@testSetup static void setup(){

		
	}
	@isTest static void creationlog() {
		WS004ContoleIndex_LogResults.Requests inputs  = new WS004ContoleIndex_LogResults.Requests();
		ExternalService.EXTSRV006SICPATRIMOINE_GETx20Index_OUT_200 response200 = new ExternalService.EXTSRV006SICPATRIMOINE_GETx20Index_OUT_200();
		String indexResponse400 = '';
		String indexResponse500 = '';
		String request =  '';
		String responseDefault = '';
		
		inputs.indexResponse200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.indexRequest = request;
		inputs.requestCode = '200';
		List<WS004ContoleIndex_LogResults.Requests> inputList  = new List<WS004ContoleIndex_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS004ContoleIndex_LogResults.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlog400() {
		WS004ContoleIndex_LogResults.Requests inputs  = new WS004ContoleIndex_LogResults.Requests();
		ExternalService.EXTSRV006SICPATRIMOINE_GETx20Index_OUT_200 response200 = new ExternalService.EXTSRV006SICPATRIMOINE_GETx20Index_OUT_200();
		String indexResponse400 = '';
		String indexResponse500 = '';
		String request =  '';
		String responseDefault = '';
		
		inputs.indexResponse200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.indexRequest = request;
		inputs.requestCode = '400';
 		List<WS004ContoleIndex_LogResults.Requests> inputList  = new List<WS004ContoleIndex_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS004ContoleIndex_LogResults.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlog500() {
		WS004ContoleIndex_LogResults.Requests inputs  = new WS004ContoleIndex_LogResults.Requests();
		ExternalService.EXTSRV006SICPATRIMOINE_GETx20Index_OUT_200 response200 = new ExternalService.EXTSRV006SICPATRIMOINE_GETx20Index_OUT_200();
		String indexResponse400 = '';
		String indexResponse500 = '';
		String request =  '';
		String responseDefault = '';
		
		inputs.indexResponse200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.indexRequest = request;
		inputs.requestCode = '500';
		List<WS004ContoleIndex_LogResults.Requests> inputList  = new List<WS004ContoleIndex_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS004ContoleIndex_LogResults.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlogDefault() {
		WS004ContoleIndex_LogResults.Requests inputs  = new WS004ContoleIndex_LogResults.Requests();
		ExternalService.EXTSRV006SICPATRIMOINE_GETx20Index_OUT_200 response200 = new ExternalService.EXTSRV006SICPATRIMOINE_GETx20Index_OUT_200();
		String indexResponse400 = '';
		String indexResponse500 = '';
		String request =  '';
		String responseDefault = '';
		
		inputs.indexResponse200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.indexRequest = request;
		inputs.requestCode = '300';
		List<WS004ContoleIndex_LogResults.Requests> inputList  = new List<WS004ContoleIndex_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS004ContoleIndex_LogResults.translateADR(inputList);
        Test.stopTest();
    }

}