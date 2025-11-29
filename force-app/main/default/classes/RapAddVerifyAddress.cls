/**
 * @description       : 
 * @author            : David DIOP
 * @group             : 
 * @last modified on  : 05-06-2025
 * @last modified by  : David DIOP
 * 30/04/2025 - DD - 374898 - Contourner le RAP lorsque indisponible
**/
public with sharing class RapAddVerifyAddress {
    public RapAddVerifyAddress() {

    }

    @InvocableMethod(label='Add verify Address' description='Returns the address.' category='Address')
    public static List<AddVerifyddressResult> addVerifyAddresses(FlowRequest[] FlowInputsRequest ) 
    {   
        // recuperation des params 
        Map<String,String> payload = New Map<String,String>(); 
        String recordId = '';

        for(FlowRequest request : FlowInputsRequest) {
            if (request.hexaviaCode != null && request.hexaviaCode != '') {
                payload.put('hexaviaCode', request.hexaviaCode); 
            }

            if (request.streetName != null && request.streetName != '') {
                payload.put('streetName', request.streetName); 
            }

            if (request.nameComplement != null && request.nameComplement != '') {
               payload.put('nameComplement', request.nameComplement); 
            }

            if (request.streetNumber != null) {
                payload.put('streetNumber', String.valueOf(request.streetNumber)); 
            }

            if (request.streetExt != null && request.streetExt != '') {
                payload.put('streetExt', request.streetExt); 
            }

            if (request.streetComplement != null && request.streetComplement != '') {
                payload.put('streetComplement', request.streetComplement); 
            }

            if (request.zipCode != null && request.zipCode != '') {
                payload.put('zipCode', request.zipCode); 
            }

            if (request.inseeCode != null && request.inseeCode != '') {
                payload.put('inseeCode', request.inseeCode); 
            }

            if (request.cityName != null && request.cityName != '') {
                payload.put('cityName', request.cityName); 
            }

            if (request.cityComplement != null && request.cityComplement != '') {
                payload.put('cityComplement', request.cityComplement); 
            }

            if (request.country != null && request.country != '') {
                payload.put('country', request.country); 
            }  
            recordId = request.recordId;
        }
        List<AddVerifyddressResult> responseWrapper= new List<AddVerifyddressResult>();
        AddVerifyddressResult resultResponse = new AddVerifyddressResult();
        // appel de la methode addNormalizedAddress
        RapWrappers.AdressWrapper resp = RapService.addVerifyAddresses(payload,recordId); 
        if( resp != null ) {
            resultResponse.responseCode = resp?.responseCode; 
            if(resp?.responseCode == 200){
            RapWrappers.addaddressResponse responseRequest = resp?.addaddressResponse;
            resultResponse.returnCode     = responseRequest.returnCode; 
            resultResponse.returnMessage  = responseRequest.returnMessage; 
            resultResponse.numberResults  = responseRequest.numberResults; 
            resultResponse.address   = responseRequest.address;
            resultResponse.responseCode = 200;
            
            for(RapWrappers.address addressValue:responseRequest.address){
                if(addressValue.QualityCode!= null ){
                    resultResponse.qualityCode = addressValue.QualityCode;
                    resultResponse.hexaviaCode = addressValue.street.hexaviaCode;
                    resultResponse.streetName = addressValue.street.streetName;
                    resultResponse.streetNumber = addressValue.street.streetNumber;
                    resultResponse.streetComplement = addressValue.street.streetComplement;
                    resultResponse.zipCode = addressValue.city.zipCode;
                    resultResponse.inseeCode = addressValue.city.inseeCode;
                    resultResponse.cityName = addressValue.city.cityName;
                }
                if(addressValue.IdRAP!= null ){
                    resultResponse.IdRap = addressValue.IdRAP;
                    resultResponse.hexaviaCode = addressValue.street.hexaviaCode;
                    resultResponse.streetName = addressValue.street.streetName;
                    resultResponse.streetNumber = addressValue.street.streetNumber;
                    resultResponse.streetComplement = addressValue.street.streetComplement;
                    resultResponse.zipCode = addressValue.city.zipCode;
                    resultResponse.inseeCode = addressValue.city.inseeCode;
                    resultResponse.cityName = addressValue.city.cityName;
                    resultResponse.cityComplement = addressValue.city.cityComplement;
                }
            }
            if(resultResponse.streetComplement == null && resultResponse.IdRap == null){
                if(responseRequest.address[0]?.street?.streetComplement != null){
                    resultResponse.streetComplement = responseRequest.address[0].street.streetComplement.replaceAll('[^a-zA-Z0-9\\s+]',' ').toUppercase();
                }
            }
        }
            responseWrapper.add(resultResponse); 
            return responseWrapper;
        }else {
            return null;
        }
    }

    // Output call api Add Normalized Address
    public class AddVerifyddressResult {
        @InvocableVariable(label='Records for Output returnMessage' description='yourDescription' required=true)
        public String returnMessage;
         
        @InvocableVariable(label='Records for Output returnCode' description='yourDescription' required=true)
        public String returnCode;

        @InvocableVariable(label='Records for Output numberResults' description='yourDescription' required=true)
        public Integer numberResults; 

        @InvocableVariable(label='Records for Output address' description='yourDescription' required=true)
        public List<RapWrappers.address> address; 

        @InvocableVariable(label='Records for Output responseCode' description='yourDescription' required=true)
        public Integer responseCode; 

        @InvocableVariable(label='Records for Output qualityCode' description='yourDescription' required=true)
        public String qualityCode; 

        @InvocableVariable(label='Records for Output IdRap' description='yourDescription' required=true)
        public String IdRap; 

        @InvocableVariable(label='Records for Output hexaviaCode  ' description='yourDescription' required=true)
        public String hexaviaCode; 

        @InvocableVariable(label='Records for Output streetName  ' description='yourDescription' required=true)
        public String streetName; 

        @InvocableVariable(label='Records for Output streetNumber  ' description='yourDescription' required=true)
        public String streetNumber; 

        @InvocableVariable(label='Records for Output streetComplement  ' description='yourDescription' required=true)
        public String streetComplement; 

        @InvocableVariable(label='Records for Output zipCode  ' description='yourDescription' required=true)
        public String zipCode; 

        @InvocableVariable(label='Records for Output inseeCode  ' description='yourDescription' required=true)
        public String inseeCode; 

        @InvocableVariable(label='Records for Output cityName  ' description='yourDescription' required=true)
        public String cityName; 

        @InvocableVariable(label='Records for Output cityComplement' description='yourDescription' required=true)
        public String cityComplement; 

      }

    //Input Call Add Normalized Address
    public class FlowRequest 
    {
        @InvocableVariable()
        public String hexaviaCode;

        @InvocableVariable()
        public String streetName;

        @InvocableVariable()
        public String nameComplement ;

        @InvocableVariable()
        public Integer streetNumber ;

        @InvocableVariable()
        public String streetExt;

        @InvocableVariable()
        public String streetComplement;

        @InvocableVariable()
        public String zipCode ;

        @InvocableVariable()
        public String inseeCode;

        @InvocableVariable(required=true)
        public String cityName;

        @InvocableVariable()
        public String cityComplement;

        @InvocableVariable(required=true)
        public String country;

        @InvocableVariable
        public String recordId;
    }

}