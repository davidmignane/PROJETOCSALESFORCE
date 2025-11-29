/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 04-20-2023
 * @last modified by  : David Mignane Diop
**/
@isTest
private class TestWS009CreationReleve_LogResults{

	@testSetup static void setup(){

		
	}
	@isTest static void creationlog() {
		WS009CreationReleve_LogResults.Requests inputs  = new WS009CreationReleve_LogResults.Requests();
		ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_OUT_200 response200 = new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_OUT_200();
		ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_EXC_400_problemDetailDocument indexResponse400 = new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_EXC_400_problemDetailDocument();
		ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_EXC_500_problemDetailDocument  indexResponse500 = new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_EXC_500_problemDetailDocument();
		ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_IN_body request =  new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '200';
		List<WS009CreationReleve_LogResults.Requests> inputList  = new List<WS009CreationReleve_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS009CreationReleve_LogResults.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlog400() {
		WS009CreationReleve_LogResults.Requests inputs  = new WS009CreationReleve_LogResults.Requests();
		ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_OUT_200 response200 = new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_OUT_200();
		ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_EXC_400_problemDetailDocument indexResponse400 = new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_EXC_400_problemDetailDocument();
        ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_EXC_500_problemDetailDocument indexResponse500 = new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_EXC_500_problemDetailDocument();
		ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_IN_body request =  new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '400';
		List<WS009CreationReleve_LogResults.Requests> inputList  = new List<WS009CreationReleve_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS009CreationReleve_LogResults.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlog500() {
		WS009CreationReleve_LogResults.Requests inputs  = new WS009CreationReleve_LogResults.Requests();
		ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_OUT_200 response200 = new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_OUT_200();
		ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_EXC_400_problemDetailDocument indexResponse400 = new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_EXC_400_problemDetailDocument();
		ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_EXC_500_problemDetailDocument indexResponse500 = new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_EXC_500_problemDetailDocument();
		ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_IN_body request =  new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '500';
		List<WS009CreationReleve_LogResults.Requests> inputList  = new List<WS009CreationReleve_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS009CreationReleve_LogResults.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlogDefault() {
		WS009CreationReleve_LogResults.Requests inputs  = new WS009CreationReleve_LogResults.Requests();
		ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_OUT_200 response200 = new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_OUT_200();
		ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_EXC_400_problemDetailDocument indexResponse400 = new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_EXC_400_problemDetailDocument();
        ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_EXC_500_problemDetailDocument indexResponse500 = new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_EXC_500_problemDetailDocument();
		ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_IN_body request =  new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20Releve_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '300';
		List<WS009CreationReleve_LogResults.Requests> inputList  = new List<WS009CreationReleve_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS009CreationReleve_LogResults.translateADR(inputList);
        Test.stopTest();
    }

}