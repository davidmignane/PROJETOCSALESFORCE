/**
 * @description       : RelegationInterfaceEnAttente Test class
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public class RelegationInterfaceEnAttenteTest {
    
    @testSetup 
    static void dataSetup(){
        
        // Create an account
        Account a = TestDataFactory.createAccount();
        insert a;
        
        // And an acteur interface
        ActeurInterface__c ai = new ActeurInterface__c();
        ai.Compte__c = a.Id;
        ai.StatutFluxActeurODY__c = 'ERREUR';
        ai.DateImport__c = System.now().addDays(-5);
        ai.DateAck__c = System.now().addDays(-5);
        ai.TentativeImport__c = 0;
        ai.StatutAck__c = null;
        ai.External_ID__c = '1234567890';
        insert ai;
        
        // Create a case 
        Case c = TestDataFactory.createCase(a);
        insert c;
        
        // And a dossier interface
        DossierInterface__c di = new DossierInterface__c();
        di.Case__c = c.Id;
        di.StatutFluxDossierODY__c = 'ERREUR';
        di.DateImport__c = System.now().addDays(-5);
        di.DateAck__c = System.now().addDays(-5);
        di.TentativeImport__c = 0;
        di.StatutAck__c = null;
        di.CaseID__c = '0987654321';
        insert di;
    }

    /***
	* @description validateWaitingInterface test method
	*/
    @isTest 
    static void validateActeurTest(){
        
        List<RelegationInterfaceEnAttente.FlowInputs> inputData = new List<RelegationInterfaceEnAttente.FlowInputs>();
        RelegationInterfaceEnAttente.FlowInputs fi = new RelegationInterfaceEnAttente.FlowInputs();
        fi.objectName = 'ActeurInterface__c';
        fi.externalId = '1234567890';
        inputData.add(fi);
        
        List<RelegationInterfaceEnAttente.FlowOutput> outputData = RelegationInterfaceEnAttente.validateWaitingInterface(inputData);
        system.assertEquals('OK', outputData[0].result, 
                            'The treatment shouldve been succesful - This is wrong');
        
        // Check the ActeurInterface new status
        ActeurInterface__c ai = [SELECT id, StatutFluxActeurODY__c 
                                 FROM ActeurInterface__c 
                                 WHERE External_ID__c = '1234567890'];
        system.assertEquals('OBSOLETE', ai.StatutFluxActeurODY__c, 
                            'The status shouldve been updated to OBSOLETE - This is wrong');
    }

    /***
	* @description validateWaitingInterface test method
	*/
    @isTest 
    static void validateDossierTest(){
        
        List<RelegationInterfaceEnAttente.FlowInputs> inputData = new List<RelegationInterfaceEnAttente.FlowInputs>();
        RelegationInterfaceEnAttente.FlowInputs fi = new RelegationInterfaceEnAttente.FlowInputs();
        fi.objectName = 'DossierInterface__c';
        fi.externalId = '0987654321';
        inputData.add(fi);
        
        List<RelegationInterfaceEnAttente.FlowOutput> outputData = RelegationInterfaceEnAttente.validateWaitingInterface(inputData);
        system.assertEquals('OK', outputData[0].result, 
                            'The treatment shouldve been succesful - This is wrong');
        
        // Check the ActeurInterface new status
        DossierInterface__c di = [SELECT id, StatutFluxDossierODY__c 
                                  FROM DossierInterface__c 
                                  WHERE CaseID__c = '0987654321'];
        system.assertEquals('OBSOLETE', di.StatutFluxDossierODY__c, 
                            'The status shouldve been updated to OBSOLETE - This is wrong');
    }
}