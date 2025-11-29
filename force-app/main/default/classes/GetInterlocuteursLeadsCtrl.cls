public with sharing class GetInterlocuteursLeadsCtrl{
    
    @InvocableMethod(label='Convert To List Ids' description='Convert To List Ids')
    public static List<FlowOutputs> convertIdsToListIds(List<FlowInputs> inputData) {
        List<FlowOutputs> listOutput = new List<FlowOutputs>();
        if(inputData.get(0).idInterlocuteur != null)
        {
            listOutput = getTasks(inputData); 
            return listOutput;
        }
        else
        {
            List<String> idsTask = new List<String>();
            for(FlowInputs input : inputData)
            {
                idsTask.add(input.idTask);
            }
            List<Task> listTasks = [SELECT Id , TaskWhoIds FROM Task WHERE Id IN: idsTask];
            for(Task tsk : listTasks)
            {
                FlowOutputs output = new FlowOutputs();
                output.listIds = tsk.TaskWhoIds;
                listOutput.add(output);
            }
            System.debug('inputData: '+inputData.get(0).idTask);
            return listOutput;            
        }
       
    }
    
    public static List<FlowOutputs> getTasks(List<FlowInputs> inputData) {
        
        List<Task> listTasksByTypeContact = new List<Task>();
        listTasksByTypeContact = [SELECT Id , TaskWhoIds, TypeContact__c, createdDate FROM Task WHERE TypeContact__c =: inputData.get(0).typeContact];   
        List<Task> listTasksByTypeContactAndInterloc = new List<Task>();
        for(Task tsk: listTasksByTypeContact)
            {
                List<String> listWhoids = tsk.TaskWhoIds;
                if(listWhoids.contains(inputData.get(0).idInterlocuteur))
                    {
                        listTasksByTypeContactAndInterloc.add(tsk);
                    }                
            }
            List<FlowOutputs> listOutput = new List<FlowOutputs>();
            FlowOutputs res = new FlowOutputs();
            res.listTasks = listTasksByTypeContactAndInterloc;
            listOutput.add(res);
            return listOutput;


    }
     public class FlowInputs{
    
        @InvocableVariable
        public String idTask;
        @InvocableVariable
        public String idInterlocuteur;
        @InvocableVariable
        public String typeContact;        
    }
    
    //output details which goes from apex to flow
    public class FlowOutputs{     
        @InvocableVariable
        public List<String> listIds;
        @InvocableVariable
        public List<Task> listTasks;
    }

}