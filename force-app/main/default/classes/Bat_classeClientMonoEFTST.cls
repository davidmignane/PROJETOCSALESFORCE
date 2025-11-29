@isTest
public class Bat_classeClientMonoEFTST {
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
        
        List<EntiteFacturation__c> efList = new List<EntiteFacturation__c>{
            new EntiteFacturation__c(CompteClient__c=accList[1].id, ClasseClient__c='PRO'),
            new EntiteFacturation__c(CompteClient__c=accList[1].id, ClasseClient__c='PRO'),
            new EntiteFacturation__c(CompteClient__c=accList[0].id, ClasseClient__c='ADM'),
            new EntiteFacturation__c(CompteClient__c=accList[0].id, ClasseClient__c='PRO')
        };
        insert efList;
        
        }
       
    }
    
    
    @isTest
    static void testBatchExecution() {
       User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        
        Test.startTest();
        Bat_classeClientMonoEF b = new Bat_classeClientMonoEF();
        Database.executeBatch(b, 10);
        
        Test.stopTest();
        }
    }
}