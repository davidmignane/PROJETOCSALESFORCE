/**
 * @description       : 
 * @author            : David DIOP
 * @group             : 
 * @last modified on  : 12-26-2023
 * @last modified by  : David DIOP
**/
@isTest
private class TestAP13CaseLWCGetRecords{
    private static final String USERNAME = 'suezrcdadminuser@suez.com.env';
    @testSetup 
    static void setup(){
        User execUser = ILI_Cls001_Factoty_TST.createUser ('System Administrator', new Map<String, Object>{'userName'=>USERNAME});
      
        insert execUser;
        PermissionSet ps = new PermissionSet();
        String[] permissionBypass = new String[]{
            'PS_Demande_Bypass_VR','PS_EF_ByPass_VR','PS_Interlocuteur_Bypass_VR',
            'PS_Compte_Bypass_VR','PS_Flow_Compte','PS_Flow_Demande','PS_Global_FullAccess',
            'PS_Flow_EF','PS_Flow_Interlocuteur','PS_InterlocuteurPrincipal_ByPass_Flow','PS_Site_Bypass_VR'};
        PermissionSetAssignment[] permissionSets = ILI_Cls001_Factoty_TST.getPermissionSetAssignement(execUser.Id,permissionBypass);
        insert permissionSets;
        System.runAs(execUser){
        List<Account> accList = TestDataFactory.createAccount(10);
        insert accList;
        
        Entitefacturation__c entitefacturationcObj = new Entitefacturation__c (
            Name = 'test value', 
            ODYActeurID__c = 'test value', 
            ODYCompteID__c = 'test value', 
            CompteClient__c = accList[0].Id
        );
        insert entitefacturationcObj;
        
        Site__c sitecObj = new Site__c (
            Name = 'test value', 
            CompteClient__c = accList[0].Id, 
            ODYSiteID__c = 'test value', 
            TypeSite__c ='MAISON'
        );
        insert sitecObj;
        
        Pds__c pdscObj = new Pds__c (
            Name = 'test value', 
            EmplacementCompteur__c ='AC', 
            Site__c = sitecObj.Id
        );
        insert pdscObj;
        }
    }
    
    @isTest static void getEFListTest() {
		User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Account AccountRecord = [SELECT Id FROM Account LIMIT 1];
        AP13CaseLWCGetRecords.getEFList((String)AccountRecord.Id, '');
        }
    }
    
    @isTest static void getSiteListTest() {
		User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Account AccountRecord = [SELECT Id FROM Account LIMIT 1];
        Entitefacturation__c e = [SELECT Id FROM Entitefacturation__c LIMIT 1];
            Site__c site = new Site__c(Name = 'Test Site', MatriculeCompteurActif__c = 'MAT123');
        	insert site;
             Asset asset = new Asset(
            Name = 'Test Asset',
            EntiteFacturation__c = e.Id,
            Site__c = site.Id,
            StatutService__c = 'Actif',
            ODYCompteID__c = 'ODY123',
            AccountId = AccountRecord.Id
        );
            insert asset;
        // (string EFIdsList, string AccountId,List<EntiteFacturation__c> EfList)
        AP13CaseLWCGetRecords.getSiteList((String)e.Id, (String)AccountRecord.Id);
        }
    }
    
    @isTest static void getPDSListTest() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        Site__c siteSelected = [SELECT Id FROM Site__c LIMIT 1];
        AP13CaseLWCGetRecords.getPDSList(siteSelected.Id);
        }
    }
}