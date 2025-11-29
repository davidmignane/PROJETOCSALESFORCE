/**
 * @description       : Création des Logs lorsque la réponse de webservice WS011 a échoué
 * @author            : Siwar ben hamida
 * @group             : 
 * @last modified on  : 11-10-2023
 * @last modified by  : siwar ben hamida
**/
@isTest
private class TestWS011ParcursDepart_LogResults{

	@testSetup static void setup(){

		
	}
    @isTest static void creationlog() {
		WS011ParcoursDepart_LogResults.Requests inputs  = new WS011ParcoursDepart_LogResults.Requests();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_OUT_200 response200 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_OUT_200();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_EXC_400_problemDetailDocument indexResponse400 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_EXC_400_problemDetailDocument();
        ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_EXC_500_problemDetailDocument indexResponse500 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_EXC_500_problemDetailDocument();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_IN_body request =  new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '200';
		List<WS011ParcoursDepart_LogResults.Requests> inputList  = new List<WS011ParcoursDepart_LogResults.Requests>();
        inputList.add(inputs);
		System.Test.startTest();
        WS011ParcoursDepart_LogResults.translateADR(inputList);
        System.Test.stopTest();
    }
	@isTest static void creationlog400() {
		WS011ParcoursDepart_LogResults.Requests inputs  = new WS011ParcoursDepart_LogResults.Requests();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_OUT_200 response200 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_OUT_200();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_EXC_400_problemDetailDocument indexResponse400 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_EXC_400_problemDetailDocument();
        ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_EXC_500_problemDetailDocument indexResponse500 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_EXC_500_problemDetailDocument();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_IN_body request =  new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '400';
		List<WS011ParcoursDepart_LogResults.Requests> inputList  = new List<WS011ParcoursDepart_LogResults.Requests>();
        inputList.add(inputs);
		System.Test.startTest();
        WS011ParcoursDepart_LogResults.translateADR(inputList);
        System.Test.stopTest();
    }
	@isTest static void creationlog500() {
		WS011ParcoursDepart_LogResults.Requests inputs  = new WS011ParcoursDepart_LogResults.Requests();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_OUT_200 response200 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_OUT_200();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_EXC_400_problemDetailDocument indexResponse400 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_EXC_400_problemDetailDocument();
        ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_EXC_500_problemDetailDocument indexResponse500 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_EXC_500_problemDetailDocument();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_IN_body request =  new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '500';
		List<WS011ParcoursDepart_LogResults.Requests> inputList  = new List<WS011ParcoursDepart_LogResults.Requests>();
        inputList.add(inputs);
		System.Test.startTest();
        WS011ParcoursDepart_LogResults.translateADR(inputList);
        System.Test.stopTest();
    }
	@isTest static void creationlogDefault() {
		WS011ParcoursDepart_LogResults.Requests inputs  = new WS011ParcoursDepart_LogResults.Requests();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_OUT_200 response200 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_OUT_200();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_EXC_400_problemDetailDocument indexResponse400 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_EXC_400_problemDetailDocument();
        ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_EXC_500_problemDetailDocument indexResponse500 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_EXC_500_problemDetailDocument();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_IN_body request =  new ExternalService.EXTSRV009SICABONNE2_POSTx20x2fparcoursdepartx2fv1x2fdemandeDepart_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '300';
		List<WS011ParcoursDepart_LogResults.Requests> inputList  = new List<WS011ParcoursDepart_LogResults.Requests>();
        inputList.add(inputs);
		System.Test.startTest();
        WS011ParcoursDepart_LogResults.translateADR(inputList);
        System.Test.stopTest();
    }
}