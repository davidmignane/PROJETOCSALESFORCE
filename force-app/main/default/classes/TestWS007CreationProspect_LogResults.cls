/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 04-20-2023
 * @last modified by  : David Mignane Diop
**/
@isTest
private class TestWS007CreationProspect_LogResults{

	@testSetup static void setup(){

		
	}
    @isTest static void creationlog() {
		WS007CreationProspect_LogResults.Requests inputs  = new WS007CreationProspect_LogResults.Requests();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_OUT_200 response200 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_OUT_200();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_EXC_400_problemDetailDocument indexResponse400 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_EXC_400_problemDetailDocument();
        ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_EXC_500_problemDetailDocument indexResponse500 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_EXC_500_problemDetailDocument();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_IN_body request =  new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '200';
		List<WS007CreationProspect_LogResults.Requests> inputList  = new List<WS007CreationProspect_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS007CreationProspect_LogResults.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlog400() {
		WS007CreationProspect_LogResults.Requests inputs  = new WS007CreationProspect_LogResults.Requests();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_OUT_200 response200 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_OUT_200();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_EXC_400_problemDetailDocument indexResponse400 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_EXC_400_problemDetailDocument();
        ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_EXC_500_problemDetailDocument indexResponse500 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_EXC_500_problemDetailDocument();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_IN_body request =  new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '400';
		List<WS007CreationProspect_LogResults.Requests> inputList  = new List<WS007CreationProspect_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS007CreationProspect_LogResults.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlog500() {
		WS007CreationProspect_LogResults.Requests inputs  = new WS007CreationProspect_LogResults.Requests();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_OUT_200 response200 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_OUT_200();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_EXC_400_problemDetailDocument indexResponse400 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_EXC_400_problemDetailDocument();
        ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_EXC_500_problemDetailDocument indexResponse500 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_EXC_500_problemDetailDocument();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_IN_body request =  new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '500';
		List<WS007CreationProspect_LogResults.Requests> inputList  = new List<WS007CreationProspect_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS007CreationProspect_LogResults.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlogDefault() {
		WS007CreationProspect_LogResults.Requests inputs  = new WS007CreationProspect_LogResults.Requests();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_OUT_200 response200 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_OUT_200();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_EXC_400_problemDetailDocument indexResponse400 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_EXC_400_problemDetailDocument();
        ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_EXC_500_problemDetailDocument indexResponse500 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_EXC_500_problemDetailDocument();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_IN_body request =  new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fabonnex2fv1x2fprospect_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '300';
		List<WS007CreationProspect_LogResults.Requests> inputList  = new List<WS007CreationProspect_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS007CreationProspect_LogResults.translateADR(inputList);
        Test.stopTest();
    }
}