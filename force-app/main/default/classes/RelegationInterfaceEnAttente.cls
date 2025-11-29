/**
 * @description       : Pour un objet donné, valide tous les records interface en attente
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 2024-06-06
 * @last modified by  : Ariane TANGUY
**/
public class RelegationInterfaceEnAttente  {
    
    /***
    * @description Main method
    * @param externalIdList - list des external id
    * @param objectName - nom de l'objet interface associé
    * @return string - OK / KO
    */
    @InvocableMethod(label = 'Validate failed interface obj' description = 'Validate failed interface obj')
    public static List<FlowOutput> validateWaitingInterface(List<FlowInputs> inputData) {
        
        // Output
        List<FlowOutput> outputData = new List<FlowOutput>();
        
        // Format today's date 
        String todaysDate = system.today().year() + '-' + 
            system.today().month().format().leftPad(2, '0') + '-' + 
            system.today().day().format().leftPad(2, '0') + 'T' + 
            system.now().hour().format().leftPad(2, '0') + ':' + 
            system.now().minute().format().leftPad(2, '0') + ':' + 
            system.now().second().format().leftPad(2, '0') + '.000+02:00';
        
        // Check object name validity
        String objectName = inputData[0].objectName;
        String status = 'StatutFlux' + objectName.substringBefore('Interface__c') + 'ODY__c';
        Boolean isValid = Schema.getGlobalDescribe().containsKey(String.valueOf(objectName));
        
        // If valid
        if(isValid) {
            
            // Format the external ids
            String externalIdString = '(';
            for(Integer i = 0; i<inputData.size(); i++){
                externalIdString += '\'' + inputData[i].externalId + '\'';
                if(i < inputData.size() - 1){
                    externalIdString += ', ';
                }
                FlowOutput o = new FlowOutput();
                o.result = 'OK';
                outputData.add(o);
            }
            externalIdString += ')';
            
            //TSJ : Bulkify logic
            String query = 'SELECT Id, ' + status +
                ' FROM ' + objectName + 
                ' WHERE DateAck__c < ' + todaysDate + 
                ' AND ' + (objectName == 'DossierInterface__c' ? 'CaseID__c' : (objectName == 'ActeurInterface__c' ? 'External_ID__c' : 'ExternalId__c')) + 
                ' IN ' + externalIdString + 
                ' AND ' + status + ' != \'OBSOLETE\'';
            system.debug('-- query ' + query);
            
            List<sObject> interfaceObjList = Database.query(query);
            for (SObject i : interfaceObjList) { 
                i.put(status, 'OBSOLETE');
            }
            system.debug('-- ' + interfaceObjList);
            update interfaceObjList;
        }
        return outputData;
    }
    
    /***
    * @description Input from the flow
    */
    public class FlowInputs {
        
        @InvocableVariable
        public String objectName; 
        @InvocableVariable
        public String externalId;      
    }
    
    /***
    * @description Output for the flow
    */
    public class FlowOutput {     
        
        @InvocableVariable
        public String result;
    }
}