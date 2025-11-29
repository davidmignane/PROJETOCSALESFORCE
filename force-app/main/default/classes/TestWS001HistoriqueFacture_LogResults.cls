/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 04-20-2023
 * @last modified by  : David Mignane Diop
**/
@isTest
private class TestWS001HistoriqueFacture_LogResults{

	@testSetup static void setup(){

		
	}
	@isTest static void creationlog() {
		WS001HistoriqueFacture_LogResults.Requests inputs  = new WS001HistoriqueFacture_LogResults.Requests();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_OUT_200 response200 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_OUT_200();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_EXC_400_problemDetailDocument indexResponse400 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_EXC_400_problemDetailDocument();
        ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_EXC_500_problemDetailDocument  indexResponse500 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_EXC_500_problemDetailDocument();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_IN_body request =  new ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '200';
		List<WS001HistoriqueFacture_LogResults.Requests> inputList  = new List<WS001HistoriqueFacture_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS001HistoriqueFacture_LogResults.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlog400() {
		WS001HistoriqueFacture_LogResults.Requests inputs  = new WS001HistoriqueFacture_LogResults.Requests();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_OUT_200 response200 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_OUT_200();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_EXC_400_problemDetailDocument indexResponse400 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_EXC_400_problemDetailDocument();
        ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_EXC_500_problemDetailDocument indexResponse500 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_EXC_500_problemDetailDocument();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_IN_body request =  new ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '400';
		List<WS001HistoriqueFacture_LogResults.Requests> inputList  = new List<WS001HistoriqueFacture_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS001HistoriqueFacture_LogResults.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlog500() {
		WS001HistoriqueFacture_LogResults.Requests inputs  = new WS001HistoriqueFacture_LogResults.Requests();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_OUT_200 response200 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_OUT_200();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_EXC_400_problemDetailDocument indexResponse400 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_EXC_400_problemDetailDocument();
        ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_EXC_500_problemDetailDocument indexResponse500 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_EXC_500_problemDetailDocument();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_IN_body request =  new ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '500';
		List<WS001HistoriqueFacture_LogResults.Requests> inputList  = new List<WS001HistoriqueFacture_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS001HistoriqueFacture_LogResults.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlogDefault() {
		WS001HistoriqueFacture_LogResults.Requests inputs  = new WS001HistoriqueFacture_LogResults.Requests();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_OUT_200 response200 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_OUT_200();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_EXC_400_problemDetailDocument indexResponse400 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_EXC_400_problemDetailDocument();
        ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_EXC_500_problemDetailDocument indexResponse500 = new ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_EXC_500_problemDetailDocument();
		ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_IN_body request =  new ExternalService.EXTSRV009SICABONNE2_POSTx20x2ffacturex2fv1x2ffacture_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '300';
		List<WS001HistoriqueFacture_LogResults.Requests> inputList  = new List<WS001HistoriqueFacture_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS001HistoriqueFacture_LogResults.translateADR(inputList);
        Test.stopTest();
    }

}