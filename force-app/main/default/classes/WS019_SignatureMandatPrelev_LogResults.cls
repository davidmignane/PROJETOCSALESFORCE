/**
 * @description       : 
 * @author            : David DIOP
 * @group             : 
 * @last modified on  : 04-03-2024
 * @last modified by  : David DIOP
**/
public with sharing class WS019_SignatureMandatPrelev_LogResults {
    public class Requests {
        @InvocableVariable(label='Mandat response 200')
        public ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevementsx2fsignature_OUT_200 mandatResponse200;

       @InvocableVariable(label='Mandat response 400')
       public ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevementsx2fsignature_EXC_400 mandatResponse400;

       @InvocableVariable(label='mandat response 500')
       public String mandatResponse500;
       
       @InvocableVariable(label='mandat response default')
       public String mandatResponseDefault;

       @InvocableVariable(label='mandat request')
       public ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevementsx2fsignature_IN_body mandatRequest; 

       @InvocableVariable(label='mandat name')
       public String  requestName;

       @InvocableVariable(label='mandat code')
       public String  requestCode;

       @InvocableVariable(label='mandat message')
       public String  errorMsg;
   }

   public class Results {
    @InvocableVariable
    public String outputString;
}
@InvocableMethod
public static List<Results> translateADR(List<Requests> requestList) {
    List<Results> responseWrapper = new List<Results>();
    List<creationLogEvent__e>  recordEvtList =  new List<creationLogEvent__e>();
    ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevementsx2fsignature_OUT_200 response200 =new  ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevementsx2fsignature_OUT_200() ;   
    ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevementsx2fsignature_EXC_400 response400 =new  ExternalService.EXTSRV012MANDATSPRELEVEMENTS_POSTx20x2fMandatsPrelevementsx2fsignature_EXC_400() ; 
    for (Requests req : requestList) { 
        response200 = req.mandatResponse200;
        if(req.requestCode == '200'){
            response200 = req.mandatResponse200;
            String stringOutput = JSON.serialize(response200);
            String stringRequest = JSON.serialize(req.mandatRequest);
            creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,stringRequest,req.requestName,stringOutput,'',req.errorMsg);
            recordEvtList.add(logRecord);
        }
        else if(req.requestCode == '400'){
            response400 = req.mandatResponse400;
            String stringOutput = JSON.serialize(response400);
            String stringRequest = JSON.serialize(req.mandatRequest);
            creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,stringRequest,req.requestName,stringOutput,'',req.errorMsg);
            recordEvtList.add(logRecord);
        }
        else {
            String stringRequest = JSON.serialize(req.mandatRequest);
            creationLogEvent__e logRecord = webServiceLogEvtCreate(req.requestCode,stringRequest,req.requestName,req.mandatResponseDefault,'',req.errorMsg);
            recordEvtList.add(logRecord);
        }
    }
    EventBus.publish(recordEvtList);
    return responseWrapper;
}
    public static creationLogEvent__e  webServiceLogEvtCreate(String responseCode,String requestBody,String name,String responseBody,String recordId,String errorMsg){
     creationLogEvent__e log = new creationLogEvent__e();
        log.ResponseCode__c = responseCode;
        log.ResquestBody__c = requestBody;
        log.Name__c = name;
        log.ResponseBody__c = responseBody;
        log.RecordId__c = recordId;
        log.ErrorMsg__c = errorMsg;
        return  log;
    }
}