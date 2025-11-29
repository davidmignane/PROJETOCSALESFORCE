/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 04-19-2023
 * @last modified by  : David Mignane Diop
**/
@isTest
private class TestWS004CreationDossier_LogResults{

	@testSetup static void setup(){

		
	}
	
    @isTest static void creationlog() {
		WS004CreationDossier_LogResults.Requests inputs  = new WS004CreationDossier_LogResults.Requests();
		ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_OUT_200 response200 = new ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_OUT_200();
		ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_EXC_400 indexResponse400 = new ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_EXC_400();
        ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_EXC_500 indexResponse500 = new ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_EXC_500();
		ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_IN_body request =  new ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '200';
		List<WS004CreationDossier_LogResults.Requests> inputList  = new List<WS004CreationDossier_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS004CreationDossier_LogResults.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlog400() {
		WS004CreationDossier_LogResults.Requests inputs  = new WS004CreationDossier_LogResults.Requests();
		ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_OUT_200 response200 = new ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_OUT_200();
		ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_EXC_400 indexResponse400 = new ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_EXC_400();
        ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_EXC_500 indexResponse500 = new ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_EXC_500();
		ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_IN_body request =  new ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '400';
		List<WS004CreationDossier_LogResults.Requests> inputList  = new List<WS004CreationDossier_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS004CreationDossier_LogResults.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlog500() {
		WS004CreationDossier_LogResults.Requests inputs  = new WS004CreationDossier_LogResults.Requests();
		ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_OUT_200 response200 = new ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_OUT_200();
		ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_EXC_400 indexResponse400 = new ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_EXC_400();
        ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_EXC_500 indexResponse500 = new ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_EXC_500();
		ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_IN_body request =  new ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '500';
		List<WS004CreationDossier_LogResults.Requests> inputList  = new List<WS004CreationDossier_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS004CreationDossier_LogResults.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlogDefault() {
		WS004CreationDossier_LogResults.Requests inputs  = new WS004CreationDossier_LogResults.Requests();
		ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_OUT_200 response200 = new ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_OUT_200();
		ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_EXC_400 indexResponse400 = new ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_EXC_400();
        ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_EXC_500 indexResponse500 = new ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_EXC_500();
		ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_IN_body request =  new ExternalService.EXTSRV008SicDemande_POSTx20x2fdossier_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '300';
		List<WS004CreationDossier_LogResults.Requests> inputList  = new List<WS004CreationDossier_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS004CreationDossier_LogResults.translateADR(inputList);
        Test.stopTest();
    }
}