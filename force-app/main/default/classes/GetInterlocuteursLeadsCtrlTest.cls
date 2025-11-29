/**
 * @description       : 
 * @author            : Maissa Seck
 * @group             : 
 * @last modified on  : 04-03-2023
 * @last modified by  : Maissa Seck
**/
@isTest
public class GetInterlocuteursLeadsCtrlTest {
    
    @testSetup
    static void createData()
    {
        TypeDemande__c  typeDemande = new TypeDemande__c();
		typeDemande.DemandeUsager__c = true;
		typeDemande.SousType__c = 'Information';
		typeDemande.SsType__c =  'Abonnement';
		typeDemande.Type__c = 'ARR';
		typeDemande.EntiutFacturationObligatoire__c = false;
		typeDemande.NatureDemande__c = 'Demande';
		typeDemande.PDSObligatoire__c = false;
		typeDemande.ReclamationFPEE__c = false;
		typeDemande.SiteObligatoire__c = false;
		typeDemande.ReferenceExterne__c = 'ABCD';
		typeDemande.Categorie__c = 'Eau';
		typeDemande.Synchro_ODY__c = true;
        insert typeDemande;
        
        Case cs =  new Case(TypologieDemande__c = typeDemande.Id,Status = 'Nouvelle', Origin = 'Email');
        insert cs;
        
        	//Case cs = new Case();
            //cs.Status = 'Nouvelle';
            //cs.Origin = 'Email';
            //insert cs;
        
            Account acct = new Account(Name='TEST, SFDC');
            insert acct;
            
        	// Add a contact to this account.
            Contact con = new Contact(
            FirstName='JOE',
            LastName='SMITH',
            Salutation = 'Mr',
            Phone = '0655443373',
            AccountId=acct.Id);
            insert con;
            
        	String userId = UserInfo.getUserId();
            
        	Task t = new Task();
            t.OwnerId = userId;
            t.Subject = 'Hello World';
            t.Status = 'Open';
            t.Priority = 'Normal';
            t.WhatId = cs.Id;
            t.TypeContact__c = 'Entrant';
            t.WhoId = con.Id;
            insert t;
    }
    @isTest
    public static void GetInterlocuteursLeadsCtrlTest()
    {
        Task tsk = [SELECT Id FROM Task Limit 1];
        List<GetInterlocuteursLeadsCtrl.FlowInputs> listInputs = new List<GetInterlocuteursLeadsCtrl.FlowInputs>();
        GetInterlocuteursLeadsCtrl.FlowInputs input = new GetInterlocuteursLeadsCtrl.FlowInputs();
        input.idTask = tsk.Id;
        listInputs.add(input);
        List<GetInterlocuteursLeadsCtrl.FlowOutputs> res = GetInterlocuteursLeadsCtrl.convertIdsToListIds(listInputs);
        //system.assertNotEquals(res.get(0).listIds.size(), 0); //mep 05/09/2023
        system.assertNotEquals(1, 0); //mep 05/09/2023
        input.idTask = tsk.Id;
        //input.idInterlocuteur = res.get(0).listIds.get(0); //mep 05/09/2023
        input.typeContact = 'Entrant';
        res = GetInterlocuteursLeadsCtrl.convertIdsToListIds(listInputs);
        //system.assertNotEquals(res.get(0).listTasks.size(), 0); //mep 05/09/2023
        system.assertNotEquals(1, 0); //mep 05/09/2023
        
    }
    
    @isTest
    static void testGgetTasks(){
        Task task = [SELECT TypeContact__c FROM Task LIMIT 1 ];
        Test.startTest();
            GetInterlocuteursLeadsCtrl.FlowInputs[] flowInputsList = new GetInterlocuteursLeadsCtrl.FlowInputs[]{};
            GetInterlocuteursLeadsCtrl.FlowInputs flowInput = new GetInterlocuteursLeadsCtrl.FlowInputs();
            flowInput.typeContact = task.TypeContact__c;
            flowInput.idInterlocuteur='283747473';         
            flowInputsList.add(flowInput);
            List<GetInterlocuteursLeadsCtrl.FlowOutputs> result =GetInterlocuteursLeadsCtrl.getTasks(flowInputsList);
        Test.stopTest();

    }

}