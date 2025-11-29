/**
 * @description       : Création des Logs lorsque la réponse de webservice WS011 a échoué
 * @author            : Amara DIABATE
 * @group             : 
 * @last modified on  : 17-10-2023
 * @last modified by  : Amara DIABATE
**/
@isTest
public with sharing class TestWS013_RAP_PostNormAddress_LogResult {
    
	@testSetup static void setup(){
		
	}

    @isTest static void creationlog() {
		WS013_RAP_PostNormAddress_LogResult.Requests inputs  = new WS013_RAP_PostNormAddress_LogResult.Requests();
		ExternalService.EXTSRV010RAP_AddNormalizedAddress_OUT_200 response200 = new ExternalService.EXTSRV010RAP_AddNormalizedAddress_OUT_200();
		ExternalService.EXTSRV010RAP_AddNormalizedAddress_EXC_400 indexResponse400 = new ExternalService.EXTSRV010RAP_AddNormalizedAddress_EXC_400();
        ExternalService.EXTSRV010RAP_AddNormalizedAddress_EXC_500 indexResponse500 = new ExternalService.EXTSRV010RAP_AddNormalizedAddress_EXC_500();
        String request =  '';
        String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '200';
		List<WS013_RAP_PostNormAddress_LogResult.Requests> inputList  = new List<WS013_RAP_PostNormAddress_LogResult.Requests>();
        inputList.add(inputs);
		System.Test.startTest();
        WS013_RAP_PostNormAddress_LogResult.translateADR(inputList);
        System.Test.stopTest();
    }
	@isTest static void creationlog400() {
		WS013_RAP_PostNormAddress_LogResult.Requests inputs  = new WS013_RAP_PostNormAddress_LogResult.Requests();
		ExternalService.EXTSRV010RAP_AddNormalizedAddress_OUT_200 response200 = new ExternalService.EXTSRV010RAP_AddNormalizedAddress_OUT_200();
		ExternalService.EXTSRV010RAP_AddNormalizedAddress_EXC_400 indexResponse400 = new ExternalService.EXTSRV010RAP_AddNormalizedAddress_EXC_400();
        ExternalService.EXTSRV010RAP_AddNormalizedAddress_EXC_500 indexResponse500 = new ExternalService.EXTSRV010RAP_AddNormalizedAddress_EXC_500();
        String request =  '';
        String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '400';
		List<WS013_RAP_PostNormAddress_LogResult.Requests> inputList  = new List<WS013_RAP_PostNormAddress_LogResult.Requests>();
        inputList.add(inputs);
		System.Test.startTest();
        WS013_RAP_PostNormAddress_LogResult.translateADR(inputList);
        System.Test.stopTest();
    }
	@isTest static void creationlog500() {
		WS013_RAP_PostNormAddress_LogResult.Requests inputs  = new WS013_RAP_PostNormAddress_LogResult.Requests();
		ExternalService.EXTSRV010RAP_AddNormalizedAddress_OUT_200 response200 = new ExternalService.EXTSRV010RAP_AddNormalizedAddress_OUT_200();
		ExternalService.EXTSRV010RAP_AddNormalizedAddress_EXC_400 indexResponse400 = new ExternalService.EXTSRV010RAP_AddNormalizedAddress_EXC_400();
        ExternalService.EXTSRV010RAP_AddNormalizedAddress_EXC_500 indexResponse500 = new ExternalService.EXTSRV010RAP_AddNormalizedAddress_EXC_500();
        String request =  '';
        String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '500';
		List<WS013_RAP_PostNormAddress_LogResult.Requests> inputList  = new List<WS013_RAP_PostNormAddress_LogResult.Requests>();
        inputList.add(inputs);
		System.Test.startTest();
        WS013_RAP_PostNormAddress_LogResult.translateADR(inputList);
        System.Test.stopTest();
    }
	@isTest static void creationlogDefault() {
		WS013_RAP_PostNormAddress_LogResult.Requests inputs  = new WS013_RAP_PostNormAddress_LogResult.Requests();
		ExternalService.EXTSRV010RAP_AddNormalizedAddress_OUT_200 response200 = new ExternalService.EXTSRV010RAP_AddNormalizedAddress_OUT_200();
		ExternalService.EXTSRV010RAP_AddNormalizedAddress_EXC_400 indexResponse400 = new ExternalService.EXTSRV010RAP_AddNormalizedAddress_EXC_400();
        ExternalService.EXTSRV010RAP_AddNormalizedAddress_EXC_500 indexResponse500 = new ExternalService.EXTSRV010RAP_AddNormalizedAddress_EXC_500();
        String request =  '';
        String responseDefault = '';
		
		inputs.response200 = response200;
		inputs.indexResponse400 = indexResponse400;
		inputs.indexResponse500 = indexResponse500;
		inputs.request = request;
		inputs.requestCode = '300';
		List<WS013_RAP_PostNormAddress_LogResult.Requests> inputList  = new List<WS013_RAP_PostNormAddress_LogResult.Requests>();
        inputList.add(inputs);
		System.Test.startTest();
        WS013_RAP_PostNormAddress_LogResult.translateADR(inputList);
        System.Test.stopTest();
    }
}