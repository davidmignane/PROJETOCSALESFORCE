/**
 * @description       : Création des Logs lorsque la réponse de webservice WS016
 * @author            : Siwar ben hamida
 * @group             : 
 * @last modified on  : 04-02-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@isTest
private class TestWS016ParcoursArrivee_LogResults{

	@testSetup static void setup(){

		
	}
    @isTest static void creationlog() {
		WS016ParcoursArrivee_LogResults.Requests inputs  = new WS016ParcoursArrivee_LogResults.Requests();
		ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_OUT_200 response200 = new ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_OUT_200();
		ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_EXC_400_problemDetailDocument indexResponse400 = new ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_EXC_400_problemDetailDocument();
        ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_EXC_500_problemDetailDocument indexResponse500 = new ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_EXC_500_problemDetailDocument();
		ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_IN_body request =  new ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '200';
		List<WS016ParcoursArrivee_LogResults.Requests> inputList  = new List<WS016ParcoursArrivee_LogResults.Requests>();
        inputList.add(inputs);
		System.Test.startTest();
        WS016ParcoursArrivee_LogResults.translateADR(inputList);
        System.Test.stopTest();
    }
	@isTest static void creationlog400() {
		WS016ParcoursArrivee_LogResults.Requests inputs  = new WS016ParcoursArrivee_LogResults.Requests();
		ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_OUT_200 response200 = new ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_OUT_200();
		ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_EXC_400_problemDetailDocument indexResponse400 = new ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_EXC_400_problemDetailDocument();
        ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_EXC_500_problemDetailDocument indexResponse500 = new ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_EXC_500_problemDetailDocument();
		ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_IN_body request =  new ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '400';
		List<WS016ParcoursArrivee_LogResults.Requests> inputList  = new List<WS016ParcoursArrivee_LogResults.Requests>();
        inputList.add(inputs);
		System.Test.startTest();
        WS016ParcoursArrivee_LogResults.translateADR(inputList);
        System.Test.stopTest();
    }
	@isTest static void creationlog500() {
		WS016ParcoursArrivee_LogResults.Requests inputs  = new WS016ParcoursArrivee_LogResults.Requests();
		ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_OUT_200 response200 = new ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_OUT_200();
		ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_EXC_400_problemDetailDocument indexResponse400 = new ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_EXC_400_problemDetailDocument();
        ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_EXC_500_problemDetailDocument indexResponse500 = new ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_EXC_500_problemDetailDocument();
		ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_IN_body request =  new ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '500';
		List<WS016ParcoursArrivee_LogResults.Requests> inputList  = new List<WS016ParcoursArrivee_LogResults.Requests>();
        inputList.add(inputs);
		System.Test.startTest();
        WS016ParcoursArrivee_LogResults.translateADR(inputList);
        System.Test.stopTest();
    }
	@isTest static void creationlogDefault() {
		WS016ParcoursArrivee_LogResults.Requests inputs  = new WS016ParcoursArrivee_LogResults.Requests();
		ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_OUT_200 response200 = new ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_OUT_200();
		ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_EXC_400_problemDetailDocument indexResponse400 = new ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_EXC_400_problemDetailDocument();
        ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_EXC_500_problemDetailDocument indexResponse500 = new ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_EXC_500_problemDetailDocument();
		ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_IN_body request =  new ExternalService.EXTSRV009SICABONNENEW_POSTx20x2ftraiterArriveeClient_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '300';
		List<WS016ParcoursArrivee_LogResults.Requests> inputList  = new List<WS016ParcoursArrivee_LogResults.Requests>();
        inputList.add(inputs);
		System.Test.startTest();
        WS016ParcoursArrivee_LogResults.translateADR(inputList);
        System.Test.stopTest();
    }
}