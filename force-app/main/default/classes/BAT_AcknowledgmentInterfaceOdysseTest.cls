/**
 * @description       : 
 * @author            : Maissa Seck
 * @group             : 
 * @last modified on  : 01-11-2023
 * @last modified by  : Maissa Seck
**/
@isTest
public with sharing class BAT_AcknowledgmentInterfaceOdysseTest {
    @testSetup static void setup(){
		List<CompteInterface__c> comptes = new List<CompteInterface__c>();
        
        List<Account> accounts = TestDataFactory.createAccount(10);
        insert accounts;

        for (Account account : accounts) {
            CompteInterface__c compte = new CompteInterface__c();
            compte.Compte__c = account.Id;
            compte.StatutFluxCompteODY__c = 'ERREUR';
			compte.StatutAck__c = null;
			compte.MsgErreur__c = 'Error Message';
            // compte.DateImport__c = dt.date();
            compte.TentativeImport__c = 0;
            compte.TECH_ID_Flux_Compte_Message__c = '5464sdfdsfdsf';
            comptes.add(compte);
        }
        insert comptes;
        for (CompteInterface__c ci : comptes) {

            Test.setCreatedDate(ci.Id, System.now().addMinutes(-2000));

        }
		
	}

	@isTest static void testBatchCompteInterfaceOK() {
		// code_block
        List<CompteInterface__c> listName = [SELECT Id, StatutFluxCompteODY__c From CompteInterface__c];
        System.debug('++++++Cmptes: '+listName);
		//List<SYNC_MDT001_ParametrageSynchro__mdt> mdt = [SELECT QualifiedApiName,Valeur__c FROM SYNC_MDT001_ParametrageSynchro__mdt where QualifiedApiName in ('DelaiResolutionMaxAttente','DelaiResolutionMaxErreur','NbAckMax', 'MaxProcessedRecords', 'MinAckDateTime') ];
        //  System.debug('++++++ mdt: '+mdt);
		String entityName = 'CompteInterface__c';
		// InterfaceEntityBatchWrapper.BatchInputParameters params = new InterfaceEntityBatchWrapper.BatchInputParameters(entityName,mdt);
		Test.startTest();
        String chron = '0 0 * * * ?';  
        SYNC_AcknowledgmentInterfaceOdysse sac = new SYNC_AcknowledgmentInterfaceOdysse(entityName);
        //database.executebatch(smc);   
        BAT_AcknowledgmentInterfaceOdysse bai = new BAT_AcknowledgmentInterfaceOdysse(entityName);   
        database.executebatch(bai);
        System.schedule('Test Sched', chron, sac);
        List<CronTrigger> scheduledJob = [SELECT Id, CronJobDetailId,CronJobDetail.Name, NextFireTime, StartTime, EndTime, CronExpression FROM CronTrigger WHERE CronJobDetail.Name LIKE 'CompteInterface%'];
            System.assert(true, scheduledJob.size() == 0 );
        Test.stopTest();        
    
	}
    @isTest static void sendStatutAckCalloutTest(){
        APIM_API_BodyWrapper body2 = new APIM_API_BodyWrapper();
                body2.Objet = 'TEST';
                body2.CodeSysteme =  '98';
                body2.IdMessage =  '5464sdfdsfdsf';
                body2.CodeRetour = 'OK';
                body2.CodeErreur =  '';
                body2.LibelleErreur =  '';
       Map<Id, APIM_API_BodyWrapper>   bodyAPI2 =  new Map<Id, APIM_API_BodyWrapper>();
                //bodyAPI2.put('testId', body2);
    List<CompteInterface__c> listName = [SELECT Id, StatutFluxCompteODY__c From CompteInterface__c];
        bodyAPI2.put(listName[0].Id, body2);
    // List<SYNC_MDT001_ParametrageSynchro__mdt> mdt = [SELECT QualifiedApiName,Valeur__c FROM SYNC_MDT001_ParametrageSynchro__mdt where QualifiedApiName in ('DelaiResolutionMaxAttente','DelaiResolutionMaxErreur','NbAckMax') ];
    String entityName = 'CompteInterface__c';
    // InterfaceEntityBatchWrapper.BatchInputParameters params = new InterfaceEntityBatchWrapper.BatchInputParameters(entityName,mdt);
    String body = '[{"Objet": "ACTEUR","CodeSysteme": "Sys1","IdMessage": "ID1","CodeRetour": "KO",\n'+
            '"CodeErreur": "CodeErr1","LibelléErreur": "LibErr1"},\n'+
            '{"Objet": "COMPTE","CodeSysteme": "sys2","IdMessage": "ID2","CodeRetour": "OK",\n'+
            '"CodeErreur": "CodeErr2","LibelléErreur": "LibErr2"}]';
            Test.startTest();
            //SendStatutAckMock mck = new SendStatutAckMock(200, 'OK', body);
            //Test.setMock(HttpCalloutMock.class, mck);  new SendStatutAckMock
            Test.setMock(HttpCalloutMock.class, new SendStatutAckMock());
            BAT_AcknowledgmentInterfaceOdysse bc = new BAT_AcknowledgmentInterfaceOdysse(entityName);
        	bc.bodyAPI = bodyAPI2;
        	bc.nbrAckMax = 200;
        	bc.key = 'test';
        	bc.host = 'test';
            bc.sendStatutAckCallout();
        Test.stopTest();

    }


}