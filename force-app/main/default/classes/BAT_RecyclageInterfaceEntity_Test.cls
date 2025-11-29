/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 03-21-2023
 * @last modified by  : Maissa Seck
**/
/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 03-21-2023
 * @last modified by  : Maissa Seck
**/
@isTest
public with sharing class BAT_RecyclageInterfaceEntity_Test {
    @testSetup static void makeData(){
        List<ActeurInterface__c> acteurList = new List<ActeurInterface__c>();
        
        List<Account> accList = TestDataFactory.createAccount(10);
        insert accList;

        for (Account acc : accList) {
            ActeurInterface__c actInter = new ActeurInterface__c();
            actInter.Compte__c = acc.Id;
            actInter.StatutFluxActeurODY__c = 'ERREUR';
            actInter.DateImport__c = System.now().addDays(-5);
            actInter.TentativeImport__c = 0;
            actInter.StatutAck__c = null;
            acteurList.add(actInter);
        }
        insert acteurList;

    }

    @isTest static void runBatchWithInterfaceActeur(){
        List<SYNC_MDT001_ParametrageSynchro__mdt> mdt = [SELECT QualifiedApiName,Valeur__c FROM SYNC_MDT001_ParametrageSynchro__mdt where QualifiedApiName in ('DelaiRejeuAttente','DelaiRejeuErreur','DelaiResolutionMaxErreur','DelaiResolutionMaxAttente') ];
        String entity = 'ActeurInterface__c';

    
        InterfaceEntityBatchWrapper.BatchInputParameters params = new InterfaceEntityBatchWrapper.BatchInputParameters(entity,mdt);

        Test.startTest();
            BAT_RecyclageInterfaceEntity rc = new BAT_RecyclageInterfaceEntity(entity);

            Id jobId =  Database.executeBatch(rc);
            System.assertNotEquals(null, jobId,'');
       
        Test.stopTest();
        
    }
}