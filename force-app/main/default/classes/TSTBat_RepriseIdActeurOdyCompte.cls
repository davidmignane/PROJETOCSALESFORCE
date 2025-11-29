/**
* @description       : 
* @author            : Siwar ben hamida
* @group             : 
* @last modified on  : 03-27-2025
* @last modified by  : siwar ben hamida
*
**/
@isTest
public class TSTBat_RepriseIdActeurOdyCompte {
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
        Account a = TestDataFactory.createAccount();
        a.RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'EntrepriseCollectivite' LIMIT 1].id;
        a.ODY_Acteur_ID__c = null;
        insert a;
        
        
        list<EntiteFacturation__c> EFLIST = new list<EntiteFacturation__c>();
         for (Integer i = 0; i < 4; i++) {
            
            EFLIST.add(new EntiteFacturation__c(
                Name = 'EF ' + i + ' - ' + a.Id,
                CompteClient__c = a.Id,
                ODYActeurID__c ='123'+ i,
                ClasseClient__c='COLLEC'
            ));
        }
    
        insert EFLIST;
        
        EntiteFacturation__c EF = [SELECT Id, ODYActeurID__c from EntiteFacturation__c where  ODYActeurID__c = '1231'];
        EF.ClasseClient__c = 'ADM';
        
        Update EF;
        }
    }
        
    @isTest
    static void testBatchExecution() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Test.startTest();
        Bat_RepriseIdActeurOdyCompte batch = new Bat_RepriseIdActeurOdyCompte();
        Database.executeBatch(batch);
        Test.stopTest();
        }
        
        
}
}