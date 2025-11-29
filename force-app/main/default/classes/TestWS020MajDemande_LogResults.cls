/**
 * @description       : 
 * @author            : David DIOP
 * @group             : 
 * @last modified on  : 06-27-2024
 * @last modified by  : David DIOP
 * DD 363501 Synchronisation des commentaires de Demande Iliade > Ody
**/
@isTest
private class  TestWS020MajDemande_LogResults {
    @testSetup static void setup(){

		
	}
    @isTest static void creationlog() {
		WS020MajDemande_LogResults.Requests inputs  = new WS020MajDemande_LogResults.Requests();
		String response200 = '1';
		ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_400 indexResponse400 = new ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_400();
        ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_500 indexResponse500 = new ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_500();
		ExternalService.EXTSRV008SicDemande_Postx20MajDemande_IN_body request =  new ExternalService.EXTSRV008SicDemande_Postx20MajDemande_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.majResponse400 = indexResponse400;
		inputs.majResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '200';
		List<WS020MajDemande_LogResults.Requests> inputList  = new List<WS020MajDemande_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS020MajDemande_LogResults.translateADR(inputList);
        Test.stopTest();
    }
    
    @isTest static void creationlogKo() {
		WS020MajDemande_LogResults.Requests inputs  = new WS020MajDemande_LogResults.Requests();
		String response200 = '0';
		ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_400 indexResponse400 = new ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_400();
        ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_500 indexResponse500 = new ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_500();
		ExternalService.EXTSRV008SicDemande_Postx20MajDemande_IN_body request =  new ExternalService.EXTSRV008SicDemande_Postx20MajDemande_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.majResponse400 = indexResponse400;
		inputs.majResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '200';
		List<WS020MajDemande_LogResults.Requests> inputList  = new List<WS020MajDemande_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS020MajDemande_LogResults.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlog400() {
		WS020MajDemande_LogResults.Requests inputs  = new WS020MajDemande_LogResults.Requests();
		String  response200 ;
        ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_400 indexResponse400 = new ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_400();
        ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_500 indexResponse500 = new ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_500();
		ExternalService.EXTSRV008SicDemande_Postx20MajDemande_IN_body request =  new ExternalService.EXTSRV008SicDemande_Postx20MajDemande_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.majResponse400 = indexResponse400;
		inputs.majResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '400';
		List<WS020MajDemande_LogResults.Requests> inputList  = new List<WS020MajDemande_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS020MajDemande_LogResults.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlog500() {
		WS020MajDemande_LogResults.Requests inputs  = new WS020MajDemande_LogResults.Requests();
		String  response200 ;
		ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_400 indexResponse400 = new ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_400();
        ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_500 indexResponse500 = new ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_500();
		ExternalService.EXTSRV008SicDemande_Postx20MajDemande_IN_body request =  new ExternalService.EXTSRV008SicDemande_Postx20MajDemande_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.majResponse400 = indexResponse400;
		inputs.majResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '500';
		List<WS020MajDemande_LogResults.Requests> inputList  = new List<WS020MajDemande_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS020MajDemande_LogResults.translateADR(inputList);
        Test.stopTest();
    }
	@isTest static void creationlogDefault() {
		WS020MajDemande_LogResults.Requests inputs  = new WS020MajDemande_LogResults.Requests();
		String  response200 ;
		ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_400 indexResponse400 = new ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_400();
        ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_500 indexResponse500 = new ExternalService.EXTSRV008SicDemande_Postx20MajDemande_EXC_500();
		ExternalService.EXTSRV008SicDemande_Postx20MajDemande_IN_body request =  new ExternalService.EXTSRV008SicDemande_Postx20MajDemande_IN_body();
		String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.majResponse400 = indexResponse400;
		inputs.majResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '300';
		List<WS020MajDemande_LogResults.Requests> inputList  = new List<WS020MajDemande_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS020MajDemande_LogResults.translateADR(inputList);
        Test.stopTest();
    }
}