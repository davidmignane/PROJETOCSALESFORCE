@isTest
public class Bat_UpdateMensualiseEF_TST {
  private static final String USERNAME = 'suezrcdadminuser@suez.com.env';
    @testSetup
    static void setupTestData() {
        User execUser = ILI_Cls001_Factoty_TST.createUser ('System Administrator', new Map<String, Object>{'userName'=>USERNAME});
      
        insert execUser;
        PermissionSet ps = new PermissionSet();
        String[] permissionBypass = new String[]{
            'PS_Demande_Bypass_VR','PS_EF_ByPass_VR','PS_Interlocuteur_Bypass_VR',
            'PS_Compte_Bypass_VR','PS_Flow_Compte','PS_Flow_Demande','PS_Global_FullAccess',
            'PS_Flow_EF','PS_Flow_Interlocuteur','PS_InterlocuteurPrincipal_ByPass_Flow'};
        PermissionSetAssignment[] permissionSets = ILI_Cls001_Factoty_TST.getPermissionSetAssignement(execUser.Id,permissionBypass);
        insert permissionSets;
        System.runAs(execUser){
      List<Account> accList = TestDataFactory.createAccount(2);
      insert accList;
        
        
        list<EntiteFacturation__c> EFLIST = new list<EntiteFacturation__c>();
         for (Integer i = 0; i < 4; i++) {
            
            EFLIST.add(new EntiteFacturation__c(
                Name = 'EF '+ i,
                CompteClient__c = accList[1].Id,
                Mensualise__c =''
                
            ));
        }
      insert EFLIST;
        
        list<Asset> ASSLIST = new list<Asset>();
         for (Integer i = 0; i < 4; i++) {
            
            ASSLIST.add(new Asset(
                Name = 'EF '+ i,
                AccountId =accList[1].Id,
                EntiteFacturation__c = EFLIST[1].Id,
                CompteMensualise__c ='Oui'
                
            ));
        }
        
         insert ASSLIST;
      
        }
    }
     @isTest
    static void testBatchExecution() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Test.startTest();
        Bat_UpdateMensualiseEF batch = new Bat_UpdateMensualiseEF();
        Database.executeBatch(batch);
        Test.stopTest();
        }
        
        
}
}