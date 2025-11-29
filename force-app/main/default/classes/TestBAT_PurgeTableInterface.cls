/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 07-12-2023
 * @last modified by  : David Mignane Diop
 * 
 * TSJ : 2023-08-11 : "disconnection from Stat Log Tables"
**/
@isTest
private class TestBAT_PurgeTableInterface{
    public static final String DATEFORMAT =  'yyyy-MM-dd\' \'HH:mm:ss';
	@testSetup 
		static void setup(){
            
		List<CompteInterface__c> comptes = new List<CompteInterface__c>();
        
        List<Account> accounts = TestDataFactory.createAccount(10);
        insert accounts;
        String profondeur = System.now().addDays(-62).formatGmt(DATEFORMAT);
        for (Account account : accounts) {
            CompteInterface__c compte = new CompteInterface__c();
            compte.Compte__c = account.Id;
            compte.StatutFluxCompteODY__c = 'ERREUR';
			compte.StatutAck__c = null;
			compte.MsgErreur__c = 'Error Message';
            compte.TentativeImport__c = 0;
            compte.TECH_ID_Flux_Compte_Message__c = '5464sdfdsfdsf';
            compte.DateAck__c = date.valueOf(profondeur);
            comptes.add(compte);
        }
        insert comptes;

	}

	@isTest static void testMethod1() {
		String entityName = 'COMPTE';
		Test.startTest();

        BAT_PurgeTableInterface bai = new BAT_PurgeTableInterface(entityName);   
        database.executebatch(bai);

        Test.stopTest();        
	}
}