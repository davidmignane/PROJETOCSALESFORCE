@isTest public with sharing class DimeloService_Test {
    @TestSetup
    static void makeData(){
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
        
        Case newCase = new Case();
        newCase.Nature__c = 'Demande';
        newCase.Status = 'Nouveau';
        newCase.Subject = 'Demande';
        newCase.Origin = 'Email';
        newCase.Priority = 'Low' ;
        newCase.TypologieDemande__c = typeDemande.Id;
        insert newCase;

        Group testGroup = new Group(Name='HautsDeFrance', type='Queue');
        insert testGroup;

        Transcodification__c transco = new Transcodification__c();
        transco.Type__c = 'DimeloEmailRouting';
        transco.input1__c = 'formationmulticanal.suez-eau-france@serviceclient.toutsurmoneau.fr';
        transco.output1__c = 'HautsDeFrance';
        insert transco;
    }

    @IsTest
    static void createTaskTest(){
        
        System.Test.startTest();
            List<Task> taskList = DimeloService.createTask([select id from case limit 1].Id, Date.today(), null, 'Some subject');
            Assert.isTrue(taskList.size() > 0, '');
            System.Test.stopTest();
        
    }

    @IsTest
    static void getQueueByNameTest(){
        
        System.Test.startTest();
            String queueId = DimeloService.getQueueIdByName('HautsDeFrance');
            Assert.isTrue(queueId !=null, '');
            System.Test.stopTest();
    }

    @IsTest
    static void createEmailMessageRecordTest(){
        
        System.Test.startTest();
            List<EmailMessage> emailmessages = DimeloService.createEmailMessageRecord([select id from case limit 1].Id, 'test@suez.com', 'subject', 'body');
            Assert.isTrue(emailmessages.size() > 0, '');
            System.Test.stopTest();
    }
    @IsTest
    static void getRoutingTrancoTest(){
        
        System.Test.startTest();
            String transco = DimeloService.getRoutingTranco('formationmulticanal.suez-eau-france@serviceclient.toutsurmoneau.fr');
            Assert.isTrue(transco == 'HautsDeFrance', '');
            System.Test.stopTest();
    }
}