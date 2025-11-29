/**
 * @description       : 
 * @author            : David DIOP
 * @group             : 
 * @last modified on  : 04-02-2024
 * @last modified by  : David DIOP
**/
@isTest
private class TestWS017_ConsulMandatPrelev_LogResults{
	@testSetup 
    static void setup(){}
    
    @isTest 
    static void creationlog() {
		WS017_ConsulMandatPrelev_LogResults.Requests inputs  = new WS017_ConsulMandatPrelev_LogResults.Requests();
		ExternalService.EXTSRV012MANDATSPRELEVEMENTS_GETx20x2fMandatsPrelevements_OUT_200 Response200 = new ExternalService.EXTSRV012MANDATSPRELEVEMENTS_GETx20x2fMandatsPrelevements_OUT_200();
		ExternalService.EXTSRV012MANDATSPRELEVEMENTS_GETx20x2fMandatsPrelevements_EXC_400 Response400 = new ExternalService.EXTSRV012MANDATSPRELEVEMENTS_GETx20x2fMandatsPrelevements_EXC_400();
		String Response500 = '';
		String mandatRequest =  '';
		String mandatResponseDefault = '';
		
		inputs.mandatResponse200 = Response200;
		inputs.mandatResponse400 = Response400;
		inputs.mandatResponse500 = Response500;
		inputs.mandatRequest = mandatRequest;
		inputs.requestCode = '200';
		List<WS017_ConsulMandatPrelev_LogResults.Requests> inputList  = new List<WS017_ConsulMandatPrelev_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS017_ConsulMandatPrelev_LogResults.translateADR(inputList);
        Test.stopTest();
    }
	@isTest 
    static void creationlog400() {
		WS017_ConsulMandatPrelev_LogResults.Requests inputs  = new WS017_ConsulMandatPrelev_LogResults.Requests();
		ExternalService.EXTSRV012MANDATSPRELEVEMENTS_GETx20x2fMandatsPrelevements_OUT_200 Response200 = new ExternalService.EXTSRV012MANDATSPRELEVEMENTS_GETx20x2fMandatsPrelevements_OUT_200();
		ExternalService.EXTSRV012MANDATSPRELEVEMENTS_GETx20x2fMandatsPrelevements_EXC_400 Response400 = new ExternalService.EXTSRV012MANDATSPRELEVEMENTS_GETx20x2fMandatsPrelevements_EXC_400();
		String Response500 = '';
		String mandatRequest =  '';
		String mandatResponseDefault = '';
		
		inputs.mandatResponse200 = Response200;
		inputs.mandatResponse400 = Response400;
		inputs.mandatResponse500 = Response500;
		inputs.mandatRequest = mandatRequest;
		inputs.requestCode = '400';
		List<WS017_ConsulMandatPrelev_LogResults.Requests> inputList  = new List<WS017_ConsulMandatPrelev_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS017_ConsulMandatPrelev_LogResults.translateADR(inputList);
        Test.stopTest();
    }
	@isTest 
    static void creationlogDefault() {
		WS017_ConsulMandatPrelev_LogResults.Requests inputs  = new WS017_ConsulMandatPrelev_LogResults.Requests();
		ExternalService.EXTSRV012MANDATSPRELEVEMENTS_GETx20x2fMandatsPrelevements_OUT_200 Response200 = new ExternalService.EXTSRV012MANDATSPRELEVEMENTS_GETx20x2fMandatsPrelevements_OUT_200();
		ExternalService.EXTSRV012MANDATSPRELEVEMENTS_GETx20x2fMandatsPrelevements_EXC_400 Response400 = new ExternalService.EXTSRV012MANDATSPRELEVEMENTS_GETx20x2fMandatsPrelevements_EXC_400();
		String Response500 = '';
		String mandatRequest =  '';
		String mandatResponseDefault = '';
		
		inputs.mandatResponse200 = Response200;
		inputs.mandatResponse400 = Response400;
		inputs.mandatResponse500 = Response500;
		inputs.mandatRequest = mandatRequest;
		inputs.requestCode = '401';
		List<WS017_ConsulMandatPrelev_LogResults.Requests> inputList  = new List<WS017_ConsulMandatPrelev_LogResults.Requests>();
        inputList.add(inputs);
		Test.startTest();
        WS017_ConsulMandatPrelev_LogResults.translateADR(inputList);
        Test.stopTest();
    }
}