/**
 * @description       : Création des Logs lorsque la réponse de webservice WS012 a échoué
 * @author            : Amara DIABATE
 * @group             : 
 * @last modified on  : 16-10-2023
 * @last modified by  : Amara DIABATE
**/
@isTest
private with sharing class TestWS012_RAP_GetAddress_LogResult {
   
    @testSetup static void setup(){	
	}
    
    @isTest static void creationlog() {
		WS012_RAP_GetAddress_LogResult.Requests inputs  = new WS012_RAP_GetAddress_LogResult.Requests();
		ExternalService.EXTSRV010RAP_GetAddresses_OUT_200 response200 = new ExternalService.EXTSRV010RAP_GetAddresses_OUT_200();
		String indexResponse400 = '';
		String indexResponse500 = '';
		String request =  '';
		String responseDefault = '';
		
		inputs.indexResponse200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.indexRequest = request;
		inputs.requestCode = '200';
		List<WS012_RAP_GetAddress_LogResult.Requests> inputList  = new List<WS012_RAP_GetAddress_LogResult.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS012_RAP_GetAddress_LogResult.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlog400() {
		WS012_RAP_GetAddress_LogResult.Requests inputs  = new WS012_RAP_GetAddress_LogResult.Requests();
		ExternalService.EXTSRV010RAP_GetAddresses_OUT_200 response200 = new ExternalService.EXTSRV010RAP_GetAddresses_OUT_200();
		String indexResponse400 = '';
		String indexResponse500 = '';
		String request =  '';
		String responseDefault = '';
		
		inputs.indexResponse200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.indexRequest = request;
		inputs.requestCode = '400';
 		List<WS012_RAP_GetAddress_LogResult.Requests> inputList  = new List<WS012_RAP_GetAddress_LogResult.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS012_RAP_GetAddress_LogResult.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlog500() {
		WS012_RAP_GetAddress_LogResult.Requests inputs  = new WS012_RAP_GetAddress_LogResult.Requests();
		ExternalService.EXTSRV010RAP_GetAddresses_OUT_200 response200 = new ExternalService.EXTSRV010RAP_GetAddresses_OUT_200();
		String indexResponse400 = '';
		String indexResponse500 = '';
		String request =  '';
		String responseDefault = '';
		
		inputs.indexResponse200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.indexRequest = request;
		inputs.requestCode = '500';
		List<WS012_RAP_GetAddress_LogResult.Requests> inputList  = new List<WS012_RAP_GetAddress_LogResult.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS012_RAP_GetAddress_LogResult.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlogDefault() {
		WS012_RAP_GetAddress_LogResult.Requests inputs  = new WS012_RAP_GetAddress_LogResult.Requests();
		ExternalService.EXTSRV010RAP_GetAddresses_OUT_200 response200 = new ExternalService.EXTSRV010RAP_GetAddresses_OUT_200();
		String indexResponse400 = '';
		String indexResponse500 = '';
		String request =  '';
		String responseDefault = '';
		
		inputs.indexResponse200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.indexRequest = request;
		inputs.requestCode = '300';
		List<WS012_RAP_GetAddress_LogResult.Requests> inputList  = new List<WS012_RAP_GetAddress_LogResult.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS012_RAP_GetAddress_LogResult.translateADR(inputList);
        Test.stopTest();
    }
}