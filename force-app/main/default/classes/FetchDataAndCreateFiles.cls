/**
 * @description       :
 * @author            : David DIOP
 * @group             :
 * @last modified on  : 03-28-2024
 * @last modified by  : David DIOP
**/
public with sharing class FetchDataAndCreateFiles {
    public FetchDataAndCreateFiles(){
 
    }
    public class InputVariable {
        @InvocableVariable(required=true)
        public String recordId;
    }
    public class ReturnVariables{
        @InvocableVariable
        public String statusCode;
    }
    @InvocableMethod()
    public  static List<ReturnVariables> getData(List<InputVariable> Inputs) {
        List<ReturnVariables> response = new  List<ReturnVariables>();
        For(InputVariable input:inputs){
            ReturnVariables returnVaria =new  ReturnVariables();
 
            Case demandeRecord = [ SELECT Id,CaseNumber,Web_ID_GED__c,Web_ID2_GED__c,Web_ID3_GED__c FROM Case  WHERE Id =:input.recordId];
            List<String> webIdList = new List<String>();
            if(demandeRecord != null){
                if(demandeRecord.Web_ID_GED__c != null && String.isNotBlank(demandeRecord.Web_ID_GED__c) && String.isNotEmpty(demandeRecord.Web_ID_GED__c)){
                webIdList.add(demandeRecord.Web_ID_GED__c);
                }
                if(demandeRecord.Web_ID2_GED__c != null && String.isNotBlank(demandeRecord.Web_ID2_GED__c) && String.isNotEmpty(demandeRecord.Web_ID2_GED__c)){
                webIdList.add(demandeRecord.Web_ID2_GED__c);
                }
                if(demandeRecord.Web_ID3_GED__c != null && String.isNotBlank(demandeRecord.Web_ID3_GED__c) && String.isNotEmpty(demandeRecord.Web_ID3_GED__c)){
                webIdList.add(demandeRecord.Web_ID3_GED__c);
                }
            }
            Integer numero = 1;
            for(String webId : webIdList){
                callDocumentDownloadApi(input.recordId,numero,webId);
                numero = numero+1;
            }
 
           
            response.add(returnVaria);
        }
        return response;
    }
    @future(callout=true)
    public static void  callDocumentDownloadApi(String recordId,Integer numero,string webId){
        Case demandeRecord = [ SELECT Id,CaseNumber,Web_ID_GED__c,Web_ID2_GED__c,Web_ID3_GED__c FROM Case  WHERE Id =:recordId];
        List<SYNC_MDT001_ParametrageSynchro__mdt> metas = [SELECT QualifiedApiName,Valeur__c FROM SYNC_MDT001_ParametrageSynchro__mdt where QualifiedApiName  in ('Key','ged_host')];
        String keyId ;
        String host ;
       
         for (SYNC_MDT001_ParametrageSynchro__mdt meta : metas) {
            if (metas.size() > 0) {
            System.debug('ApiNAme++++++ '+meta.QualifiedApiName);
            if(meta.QualifiedApiName == 'Key'){
                keyId = meta.Valeur__c;
            }else if(meta.QualifiedApiName == 'ged_host'){
                host = meta.Valeur__c;
            }
        }
         }

        List<Attachment> attList = new List<Attachment>();
        List<ContentVersion> conVerList = new List<ContentVersion>();
        //for(String webId : webIdList){
            String documentId =  webId ;
            //'bde63e99-de44-4581-8d87-821054fc3c00';
            String DemandeName = demandeRecord.CaseNumber+'_pieceJointe_'+numero;
 //73b562bf-3c02-475d-899c-181e08d65fdb
 //bde63e99-de44-4581-8d87-821054fc3c00
            Http http = new Http();
            HttpRequest req2 = new HttpRequest();
            req2.setEndpoint(host+'api/Document/'+documentId+'/Download');
            req2.setMethod('GET');
            req2.setHeader('KeyId', keyId);
            req2.setHeader('Content-Type', 'application/pdf;image/jpeg');
            //req2.setCompressed(true);
            HTTPResponse res2 = http.send(req2);
            System.debug(res2.getBody());
            System.debug(res2.getStatusCode());
            if(res2.getStatusCode() == 200){
                blob fileContent = res2.getBodyAsBlob();
                System.debug('typeee'+res2.getHeader('Content-Type'));
                String extensionFile='';
                if(res2.getHeader('Content-Type') == 'application/pdf'){
                   extensionFile = '.pdf';
                }
                if(res2.getHeader('Content-Type') == 'image/jpeg'){
                    extensionFile = '.jpeg';
                 }
                 if(res2.getHeader('Content-Type') == 'image/png'){
                    extensionFile = '.png';
                 }
                 if(res2.getHeader('Content-Type') == 'application/msword'){
                    extensionFile = '.doc';
                 }
                 
                
            ContentVersion conVer = new ContentVersion();
            conVer.ContentLocation = 'S'; // to use S specify this document is in Salesforce, to use E for external files
            conVer.PathOnClient = DemandeName+extensionFile; // The files name, extension is very important here which will help the file in preview.
            conVer.Title = DemandeName; // Display name of the files
            conVer.VersionData = fileContent;
            insert conVer;
            conVerList.add(conVer);
            // First get the content document Id from ContentVersion
            Id conDoc = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:conVer.Id].ContentDocumentId;
            //Create ContentDocumentLink
            ContentDocumentLink cDe = new ContentDocumentLink();
            cDe.ContentDocumentId = conDoc;
            cDe.LinkedEntityId = demandeRecord.Id; // you can use objectId,GroupId etc
            cDe.ShareType = 'I'; // Inferred permission, checkout description of ContentDocumentLink object for more details
            insert cDe;
            }
    }
}