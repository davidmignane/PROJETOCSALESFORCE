/**
 * @description       :
 * @author            : David DIOP
 * @group             :
 * @last modified on  : 07-15-2024
 * @last modified by  : David DIOP
 **/
@isTest
public  class WS021MajSitePatrimoine_LogResultsTST {
    @testSetup static void setup(){
        
    }
    @isTest
    static void creationlog() {
        WS021MajSitePatrimoine_LogResults.Requests inputs  = new WS021MajSitePatrimoine_LogResults.Requests();
        String response200 = '1';
        ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument indexResponse400 =
            new ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument();
        ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument indexResponse500 =
            new ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument();
        ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5frequest request =
            new ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5frequest();
        String responseDefault = '';
        
        inputs.response200 = response200;
        inputs.majResponse400 = indexResponse400;
        inputs.majResponse500 = indexResponse500;
        inputs.request = request;
        inputs.requestCode = '200';
        List<WS021MajSitePatrimoine_LogResults.Requests> inputList  = new List<WS021MajSitePatrimoine_LogResults.Requests>();
        inputList.add(inputs);
        Test.startTest();
        WS021MajSitePatrimoine_LogResults.translateADR(inputList);
        Test.stopTest();
    }
    @isTest
    static void creationlogKo() {
        WS021MajSitePatrimoine_LogResults.Requests inputs  = new WS021MajSitePatrimoine_LogResults.Requests();
        String response200 = '0';
        ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument indexResponse400 =
            new ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument();
        ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument indexResponse500 =
            new ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument();
        ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5frequest request =
            new ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5frequest();
        String responseDefault = '';
        
        inputs.response200 = response200;
        inputs.majResponse400 = indexResponse400;
        inputs.majResponse500 = indexResponse500;
        inputs.request = request;
        inputs.requestCode = '200';
        List<WS021MajSitePatrimoine_LogResults.Requests> inputList  = new List<WS021MajSitePatrimoine_LogResults.Requests>();
        inputList.add(inputs);
        Test.startTest();
        WS021MajSitePatrimoine_LogResults.translateADR(inputList);
        Test.stopTest();
    }
    @isTest
    static void creationlogKo400() {
        WS021MajSitePatrimoine_LogResults.Requests inputs  = new WS021MajSitePatrimoine_LogResults.Requests();
        String response200 = '0';
        ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument indexResponse400 =
            new ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument();
        ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument indexResponse500 =
            new ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument();
        ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5frequest request =
            new ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5frequest();
        String responseDefault = '';
        
        inputs.response200 = response200;
        inputs.majResponse400 = indexResponse400;
        inputs.majResponse500 = indexResponse500;
        inputs.request = request;
        inputs.requestCode = '400';
        List<WS021MajSitePatrimoine_LogResults.Requests> inputList  = new List<WS021MajSitePatrimoine_LogResults.Requests>();
        inputList.add(inputs);
        Test.startTest();
        WS021MajSitePatrimoine_LogResults.translateADR(inputList);
        Test.stopTest();
    }
    @isTest
    static void creationlogKo500() {
        WS021MajSitePatrimoine_LogResults.Requests inputs  = new WS021MajSitePatrimoine_LogResults.Requests();
        String response200 = '0';
        ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument indexResponse400 =
            new ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument();
        ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument indexResponse500 =
            new ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument();
        ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5frequest request =
            new ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5frequest();
        String responseDefault = '';
        
        inputs.response200 = response200;
        inputs.majResponse400 = indexResponse400;
        inputs.majResponse500 = indexResponse500;
        inputs.request = request;
        inputs.requestCode = '500';
        List<WS021MajSitePatrimoine_LogResults.Requests> inputList  = new List<WS021MajSitePatrimoine_LogResults.Requests>();
        inputList.add(inputs);
        Test.startTest();
        WS021MajSitePatrimoine_LogResults.translateADR(inputList);
        Test.stopTest();
    }
    @isTest
    static void creationlogKoDefault() {
        WS021MajSitePatrimoine_LogResults.Requests inputs  = new WS021MajSitePatrimoine_LogResults.Requests();
        String response200 = '0';
        ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument indexResponse400 =
            new ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument();
        ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument indexResponse500 =
            new ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5ferror_problemDetailDocument();
        ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5frequest request =
            new ExternalService.EXTSRV009SICPATRIMOINE_cmRcliMajPatx5frequest();
        String responseDefault = '';
        
        inputs.response200 = response200;
        inputs.majResponse400 = indexResponse400;
        inputs.majResponse500 = indexResponse500;
        inputs.request = request;
        inputs.requestCode = '300';
        List<WS021MajSitePatrimoine_LogResults.Requests> inputList  = new List<WS021MajSitePatrimoine_LogResults.Requests>();
        inputList.add(inputs);
        Test.startTest();
        WS021MajSitePatrimoine_LogResults.translateADR(inputList);
        Test.stopTest();
    }
}