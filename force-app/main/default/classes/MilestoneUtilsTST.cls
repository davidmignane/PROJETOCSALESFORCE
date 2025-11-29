@IsTest
public class MilestoneUtilsTST {
    private static final String USERNAME = 'suezrcdadminuser@suez.com.env';
    @testSetup 
    static void setup(){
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
        List<Account> accs = TestDataFactory.createAccount(1);
        insert accs;
        
        TypeDemande__c  typeDemande = new TypeDemande__c();
        typeDemande.DemandeUsager__c = true;
        typeDemande.SousType__c = 'Information';
        typeDemande.SsType__c = 'Relance de dossier';
        typeDemande.Type__c = 'DEG';
        typeDemande.EntiutFacturationObligatoire__c = false;
        typeDemande.NatureDemande__c = 'Demande';
        typeDemande.PDSObligatoire__c = false;
        typeDemande.ReclamationFPEE__c = false;
        typeDemande.SiteObligatoire__c = false;
        typeDemande.ReferenceExterne__c = 'ABCD';
        typeDemande.Categorie__c = 'Eau';
        typeDemande.Demande_Client__c = true;
        typeDemande.Synchro_ODY__c = true;
        insert typeDemande;
        
        List<EntiteFacturation__c> EFList =     TestDataFactory.entiteFacts(1);
        EFList[0].CompteClient__c = accs[0].Id;
        EFList[0].NumeroVoie__c = '12';
        EFList[0].NomVoie__c = 'voie';
        EFList[0].Client_Prospect__c ='Client Actif';
        insert EFList;
        
        Entitlement e = new Entitlement();
        e.Name = 'Support Back Office';
        e.AccountId = accs[0].Id;
        insert e;
        
        List<Entitlement> entitlements = [SELECT Id, SlaProcessId 
                                          FROM Entitlement 
                                          WHERE Name = 'Support Back Office' 
                                          LIMIT 1];
        
        List<SlaProcess> lstEntitlementProcess = [SELECT Id, Name 
                                                  FROM SlaProcess 
                                                  WHERE Name='Case - type INF - Back Office V6' 
                                                  AND IsActive = true 
                                                  LIMIT 1];
        if (lstEntitlementProcess.size() > 0){
            System.debug('lstEntitlementProcess');
            entitlements[0].SlaProcessId = lstEntitlementProcess[0].Id;
            update entitlements[0];        
        }
        
        Case c = TestDataFactory.createCase(accs[0]);
        c.RecordTypeId = [SELECT id FROM RecordType WHERE DeveloperName = 'Demande'].id;
        c.TypologieDemande__c = typeDemande.Id;
        c.Type = 'DEG';
        c.SousType__c = 'Information';
        c.ssType__c = 'Relance de dossier';
        c.Origin = 'Phone';
        c.TECH_SynchroStatus__c = 'A synchroniser';
        c.TransfertBackOffice__c = true;
        c.EntitlementId   = entitlements[0].Id;
        c.EntiteDeFacturationDemande__c = EFList[0].Id; 
        c.SlaStartDate = System.now();
        c.Description = 'test';
        insert c;
        }
    }
    
    @isTest 
    static void testcompleteMilestoneOK() {
        User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=: USERNAME][0];
        System.runAs(userTest){
        List<Case> CaseRecordList = [SELECT Id, TransfertBackOffice__c, EntitlementId 
                                     FROM Case 
                                     WHERE Type = 'DEG' 
                                     LIMIT 1];
        CaseRecordList[0].Status = 'Clôturée Traitée sans contact sortant';
        update  CaseRecordList;
        
        List<Id> caseIds = new List<Id>();
        for (Case cL : CaseRecordList){
            caseIds.add(cL.Id);
        }
        milestoneUtils.completeMilestone(caseIds, '', System.now());
        }
    }
}