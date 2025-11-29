@isTest
private class PPRO_InfoBancaireController_Test {
    private static final String USERNAME = 'ppro.tsme.infobancaire@suez.com';
    private static final String USERNAME_ADMIN = 'suezpproadminuser.infobancaire@suez.com';
    
      @testSetup
    static void setupData(){
        User [] users = new User[]{};
        User portailUser = ILI_Cls001_Factoty_TST.createUser ('PPRO_User', new Map<String, Object>{'userName'=>USERNAME});
        UserRole role = new UserRole(Name = 'Test Role');
        insert role; 
        //users.add(portailUser);
        User execUser = ILI_Cls001_Factoty_TST.createUser ('System Administrator', new Map<String, Object>{'userName'=>USERNAME_ADMIN});
        execUser.UserRoleId = role.Id;
        users.add(execUser);
         insert users;
    
         Account[] comptes;
          //permission pour bypasser les flows
          String[] permissionBypass = new String[]{
            'PS_Demande_Bypass_VR','PS_EF_ByPass_VR','PS_Interlocuteur_Bypass_VR','PS_Site_Bypass_VR',
                'PS_Compte_Bypass_VR','PS_EF_Bypass_VR','PS_Flow_Compte','PS_Flow_Demande','PS_Global_FullAccess',
                'PS_Flow_EF','PS_Flow_Interlocuteur','PS_InterlocuteurPrincipal_ByPass_Flow', 'PPRO PS Standard'
           };
           execUser.isActive = true;
        PermissionSetAssignment[] permissionSetsAll = new PermissionSetAssignment[]{};
        PermissionSetAssignment[] permissionSets = ILI_Cls001_Factoty_TST.getPermissionSetAssignement(execUser.Id, permissionBypass);
     
        permissionSetsAll.addAll(permissionSets);
       
        insert permissionSetsAll;
    
        System.runAs(execUser){
            comptes = TestDataFactory.createAccount(1);
            comptes[0].OwnerId = execUser.Id;
            insert comptes[0];
            EntiteFacturation__c ef1 = TestDataFactory.createEntiteFacturation(comptes[0]);
            insert ef1;
            //ajout interlocuteur
             Contact interlocuteur = TestDataFactory.createContact(comptes[0]);
             //interlocuteur.Name ='User, Test';
            insert interlocuteur;
       
            //relier contact et User
            portailUser.ContactId = interlocuteur.Id;
            portailUser.CommunityNickName='pproUser';
            insert portailUser;
            String[] permissionByPassInterlocuteur = new String[]{
                'PS_Compte_Bypass_VR'
           };
               PermissionSetAssignment[] permissionSets2 = ILI_Cls001_Factoty_TST.getPermissionSetAssignement(portailUser.Id, permissionByPassInterlocuteur);
               insert permissionSets2;
        }
    
    }
     
    @isTest
    static void testGetInfosBancaires(){
        Test.startTest();
         String responseBody='{"codeRetour": "00","msgRetour": "OK","dateMajData": "02/09/2025 07:15:02","sourceData": "CACHE CLIENT","soldeGlobal": 0,\n'+
            '"contratPro": [{"codeOrigine": "Y","codeSysteme": "98","reference": "0357264918","identifiant": "1749","sucesseur": null,"identite": "MME M PERRINELLE, DAMIEN","codeInsee": "92064","telDomicile": null,\n'+
            '"telPortable": "+33 (0)6 59 98 99 80","telBureau": null,"eMail": "dperrinelle@hotmail.com","canalContact": "NA","destinataireFacture": "PERRINELLE, DAMIEN","adresseFacture1": "2 RUE ROBERT JOYEUX","adresseFacture2": "",\n'+
            '"adresseFacture3": "","cpFacture": "92150","villeFacture": "SURESNES","adresseSite1": "50 B AVENUE CLODOALD","adresseSite2": "","adresseSite3": "","cpSite": "92210","villeSite": "ST CLOUD","abonnementEfacture": false,\n'+
            '"dateEfacture": null, "modePaiement": "P","dateModePaiement": null,"mtDerniereFacture": 13.32,"mtSolde": 0,"codeSituation": "0","contratCarte": "Y952","typeClient": "PART",\n'+
            '"codeClasseClient": "PART","libelleClasseClient": "Particulier","grandCompte": false,"chorus": false,"siret": null,"codeApe": null,"dateSolde": "2025-09-02T00:00:00","nomRib": "PERRINELLE, DAMIEN","etablissement": "16606","guichet": "23112",\n'+
            '"compte": "84844176529","cleRib": "75","iban": "FR7616606231128484417652975","contratBanco": "17930","dateArrivee": "","acteurPrincipal": "1","civiliteActeurPrincipal": "MME M","codeCreation": null,"dateCreation": null,"codeModif": null,"dateModif": null}]}';
        SendAckMock mock = new SendAckMock(200, 'OK', responseBody);
        EntiteFacturation__c ef = new EntiteFacturation__c(Id=getFakeId(EntiteFacturation__c.sObjectType),ODYCompteID__c='1234567890');
        Asset contrat = new Asset (Id=getFakeId(Asset.sObjectType),EntiteFacturation__c=ef.Id);
        PPRO_InfoBancaireController.contratMock = contrat;
        Test.setMock(HttpCalloutMock.class, mock);
        Map<String, Object> results = PPRO_InfoBancaireController.getBankInfo('1234567890');
        Test.stopTest();
        Assert.areEqual('00', results.get('codeRetour'), 'not null');
    }
    
    @isTest
    static void testUpdateBankAccount(){
        User userTest  = [SELECT Id, ContactId FROM User WHERE username=:USERNAME];
         String result ;
        Test.startTest();
        System.runAs(userTest){
            String responseBody='{"cmRcliModBanc":{"input":{"CodeApplicationExterne":"CRM","IdCompte":"989350930887","Iban":"*********************890185","Titulaire":"DICKE"},"output":{"codeRetour":"1"}}}';
            SendAckMock mock = new SendAckMock(200, 'OK', responseBody);
            EntiteFacturation__c ef = new EntiteFacturation__c(Id=getFakeId(EntiteFacturation__c.sObjectType),ODYCompteID__c='1234567890');
            Asset contrat = new Asset (Id=getFakeId(Asset.sObjectType),EntiteFacturation__c=ef.Id);
            PPRO_InfoBancaireController.contratMock = contrat;
            Test.setMock(HttpCalloutMock.class, mock);
            result = PPRO_InfoBancaireController.updateBankAccount('FR7616606231128484417652975','PERRINELLE, DAMIEN', contrat.Id);
        }
        Test.stopTest();
         Map<String, Object> resultMap = (Map<String, Object>) JSON.deserializeUntyped(result);
        Map<String, Object> cmRcliModBancMap  = (Map<String, Object> )  resultMap.get('cmRcliModBanc');
        Map<String, Object> outputMap  = (Map<String, Object> )  cmRcliModBancMap.get('output');
        System.Assert.areEqual('1', (String) outputMap.get('codeRetour'), 'Expected codeRetour to be 1');
        Contact interlocuteur = [SELECT web_CODEMARQUE__c, web_CODECAMPAGNE__c, web_JOURNEY__c FROM Contact WHERE Id =: userTest.ContactId];
        Assert.areEqual(PPRO_Utils.CONTACT_CODE_CAMPAGNE_CONF_IBAN, interlocuteur.web_CODECAMPAGNE__c, 'parcours d\'envoi de mail à la modification des infos de facturation');
        Assert.areEqual(PPRO_Utils.CONTACT_CODE_JOURNEY_CONF_IBAN, interlocuteur.web_JOURNEY__c, 'parcours d\'envoi de mail à la modification des infos de facturation');
    }

    public static String getFakeId(Schema.SObjectType sot){
      Integer s_num = 1;
      String result = String.valueOf(s_num++);
      return sot.getDescribe().getKeyPrefix() + 
         '0'.repeat(12-result.length()) + result;
   }
}