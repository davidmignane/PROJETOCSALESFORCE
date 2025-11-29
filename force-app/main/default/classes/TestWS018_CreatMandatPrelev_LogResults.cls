/**
 * @description       : 
 * @author            : David DIOP
 * @group             : 
 * @last modified on  : 04-02-2024
 * @last modified by  : David DIOP
**/
@isTest   
public with sharing class TestWS018_CreatMandatPrelev_LogResults {
    
        @testSetup 
        static void setup(){}
        
        @isTest 
        static void creationlog() {
            WS018_CreationMandatPrelev_LogResults.Requests inputs  = new WS018_CreationMandatPrelev_LogResults.Requests();
            ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevements_OUT_200 Response200 = new ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevements_OUT_200();
            ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevements_EXC_400 Response400 = new ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevements_EXC_400();
            String Response500 = '';
            ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevements_IN_body mandatRequest =  new ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevements_IN_body();
            String mandatResponseDefault = '';
            
            inputs.mandatResponse200 = Response200;
            inputs.mandatResponse400 = Response400;
            inputs.mandatResponse500 = Response500;
            inputs.mandatRequest = mandatRequest;
            inputs.requestCode = '200';
            List<WS018_CreationMandatPrelev_LogResults.Requests> inputList  = new List<WS018_CreationMandatPrelev_LogResults.Requests>();
            inputList.add(inputs);
            Test.startTest();
            WS018_CreationMandatPrelev_LogResults.translateADR(inputList);
            Test.stopTest();
        }
        @isTest 
        static void creationlog400() {
            WS018_CreationMandatPrelev_LogResults.Requests inputs  = new WS018_CreationMandatPrelev_LogResults.Requests();
            ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevements_OUT_200 Response200 = new ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevements_OUT_200();
            ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevements_EXC_400 Response400 = new ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevements_EXC_400();
            String Response500 = '';
            ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevements_IN_body mandatRequest =  new ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevements_IN_body();
            String mandatResponseDefault = '';
            
            inputs.mandatResponse200 = Response200;
            inputs.mandatResponse400 = Response400;
            inputs.mandatResponse500 = Response500;
            inputs.mandatRequest = mandatRequest;
            inputs.requestCode = '400';
            List<WS018_CreationMandatPrelev_LogResults.Requests> inputList  = new List<WS018_CreationMandatPrelev_LogResults.Requests>();
            inputList.add(inputs);
            Test.startTest();
            WS018_CreationMandatPrelev_LogResults.translateADR(inputList);
            Test.stopTest();
        }
        @isTest 
        static void creationlogDefault() {
            WS018_CreationMandatPrelev_LogResults.Requests inputs  = new WS018_CreationMandatPrelev_LogResults.Requests();
            ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevements_OUT_200 Response200 = new ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevements_OUT_200();
            ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevements_EXC_400 Response400 = new ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevements_EXC_400();
            String Response500 = '';
            ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevements_IN_body mandatRequest =  new ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevements_IN_body();
            String mandatResponseDefault = '';
            
            inputs.mandatResponse200 = Response200;
            inputs.mandatResponse400 = Response400;
            inputs.mandatResponse500 = Response500;
            inputs.mandatRequest = mandatRequest;
            inputs.requestCode = '401';
            List<WS018_CreationMandatPrelev_LogResults.Requests> inputList  = new List<WS018_CreationMandatPrelev_LogResults.Requests>();
            inputList.add(inputs);
            Test.startTest();
            WS018_CreationMandatPrelev_LogResults.translateADR(inputList);
            Test.stopTest();
        }
    }