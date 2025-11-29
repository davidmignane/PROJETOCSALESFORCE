/**
 * @description       : 
 * @author            : Khalidou Sow BA
 * @group             : 
 * @last modified on  : 08-01-2024
 * @last modified by  : David DIOP
**/
@isTest
public with sharing class TestDataFactory {
    public static Map<String, Schema.RecordTypeInfo> mapRTAccount = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName() ;
    public static Id rtEntrepriseCollective = mapRTAccount.get('EntrepriseCollectivite').getRecordTypeId();
    
    // Create one account
    public static Account createAccount() {
        
        Account a = new Account();
        a.Name = 'MAC, BOUFFE';
        a.Siret__c = '12345678912345';
        a.BillingStreet = '2 cheese street';
        a.BillingCity = 'MuricaCity';
        return a;
    }
    
    public static List<Account> createAccount(Integer recordNumber) {
        List<Account> accList = new List<Account>();
        
        for(Integer i=0;i<recordNumber;i++) {
            Account acc = new Account();
            acc.Name = 'TEST, ACCOUNT' + i;
            accList.add(acc);
        }        
        return accList;
    }
    public static Account getAccountEntrepriseCollective(){
        System.debug('mapRTAccount 1'+mapRTAccount);
        Account compte = new Account();
        compte.Name = 'MAC, BOUFFE';
        compte.BillingStreet = '2 cheese street';
        compte.BillingCity = 'MuricaCity';
        compte.recordTypeId= rtEntrepriseCollective;
        compte.Siret__c = '12345678912345';
         return compte;
    }
    
    // Create one contact
    public static Contact createContact(Account a) {
        
        Contact c = new Contact();
        c.Salutation = 'Mr.';
        c.FirstName = 'CHARLIE';
        c.LastName = 'WALDO';
        c.AccountId = a.id;
        c.Email = 'waldo@whereami.com';
        return c;
    }
    
    public static List<Contact> createContact(Integer recordNumber) {
        List<Contact> conList = new List<Contact>();
        
        for(Integer i=0;i<recordNumber;i++) {
            Contact con = new Contact();
            con.LastName = 'TEST ' + i;
            conList.add(con);
        }        
        return conList;
    }
    
    // Create one case
    public static Case createCase(Account a) {
        
        // Create a contact
        Contact i = CreateContact(a);
        insert i;
        
        Case c = new Case();
        c.Type = 'ASS';
        c.Origin = 'Phone';
        c.AccountId = a.id;
        c.ContactId = i.id;
        return c;
    }
    
    // Create one case
    public static Case createCase(Account a, Contact i) {
        
        Case c = new Case();
        c.Type = 'ASS';
        c.AccountId = a.id;
        c.ContactId = i.id;
        return c;
    }
    
    // create case record 
    public static List<Case> createCase(Integer recordNumber) {
        List<Case> caseList = new List<Case>();
        
        for(Integer i=0;i<recordNumber;i++) {
            Case cas = new Case();
            cas.SuppliedName = 'TEST ' + i;
            caseList.add(cas);
        }        
        return caseList;
    }

    // Create one DonneeParcours
    public static DonneeParcours__c createDonneeParcours(String etape,string parcours,String donneesParcours) {
        
        DonneeParcours__c dp = new DonneeParcours__c();
        dp.Etape__c = etape;
        dp.Statut__c = 'KO';
        dp.Parcours__c = parcours;
        dp.DonneesParcours__c = donneesParcours;
        return dp;
    }
    
    public static EntiteFacturation__c createEntiteFacturation(Account a){
        
        List<EntiteFacturation__c> efList = entiteFacts(1);        
        efList[0].CompteClient__c = a.id;
        efList[0].ODYCompteID__c = '83646363';
        return efList[0];
    }
    
    public static List<EntiteFacturation__c> entiteFacts(Integer recordNumber){
        
        List<EntiteFacturation__c> efList = new List<EntiteFacturation__c>();
        
        for(Integer i = 0; i < recordNumber; i++) {
            
            EntiteFacturation__c e = new EntiteFacturation__c();
            e.Name = 'ENTITE FACT ' + i;
            e.NomVoie__c = 'Rue' + i;
            e.NumeroVoie__c = i + '';
            e.Statut_de_l_occupant__c = 'Ne se prononce pas';
            e.CodePostal__c = '31100';
            e.Mail__c = 'test@test.com';
            e.Titulaire1Nom__c = 'TITULAIRE';
            e.TelBureau__c = '+33 (0)6 20 45 44 0'+i; 
            efList.add(e);
        }
        return efList;
    }
    
    public static List<EntiteFacturation__c> createEntiteFacturation(Integer recordNumber, List<Account> accList){
        
        List<EntiteFacturation__c> efList = entiteFacts(3);        
        for(Integer i = 0; i < recordNumber; i++) {
            efList[i].CompteClient__c = accList[i].id;
        }
        return efList;
    }
    
    // Create a system admin user
    public static User createAdminUser(){
        
        User u = new User(
            alias = 'admin',
            CommunityNickName = 'AdminTest',
            email = 'admin.test@suez.com',
            emailencodingkey = 'UTF-8',
            firstname = 'Admin',
            lastname = 'TEST',
            languagelocalekey = 'fr',
            localesidkey = 'fr_FR',
            profileid = [SELECT id 
                         FROM Profile 
                         WHERE Name = 'System Administrator' 
                         OR Name = 'Administrateur système'].id,
            timezonesidkey = 'Europe/Paris',
            username = 'admin.test@suez.com'
        );
        
        return u;
    }
    
    public static String getCityJson(){
        return '{'+
            '    "cities": {'+
            '        "city": ['+
            '            {'+
            '                "countryCode": "FRA",'+
            '                "zipCity": "31000 TOULOUSE",'+
            '                "languageCode": "fr",'+
            '                "city": "TOULOUSE",'+
            '                "cityFlags": "0",'+
            '                "inseeCode": "31555",'+
            '                "cityInfo2": null,'+
            '                "cityComplement": null,'+
            '                "zipCode": "31000",'+
            '                "qualityCode": "42"'+
            '            }'+
            '        ]'+
            '    }'+
            '}';
    }
    
    public static String getSteetJson(){
        return '{'+
            '    "Streets": {'+
            '        "Street": ['+
            '            {'+
            '                "countryCode": "FRA",'+
            '                "streetCity": "RUE ROQUE DE FILLOL 92800 PUTEAUX",'+
            '                "languageCode": "fr",'+
            '                "city": "PUTEAUX",'+
            '                "inseeCode": "92062",'+
            '                "cityComplement": null,'+
            '                "zipCode": "92800",'+
            '                "qualityCode": "53",'+
            '                "streetFlags": null,'+
            '                "hexaviaCode": "01751453",'+
            '                "streetInfo1": "FILLOL",'+
            '                "streetInfo2": "ROQUE DE",'+
            '                "streetName": "RUE ROQUE DE FILLOL",'+
            '                "streetNumber": null,'+
            '                "streetNumberExt": null,'+
            '                "streetComplement": null,'+
            '                "streetType": "RUE"'+
            '            }'+
            '        ]'+
            '    }'+
            '}';
    }
    
    public static String getAddVerifyJson(){
        return '{'+
            '    "addaddressResponse": {'+
            '        "returnCode": "00201",'+
            '        "returnMessage": "Adresse crÃ©Ã©e avec succÃ¨s",'+
            '        "address": ['+
            '            {'+
            '                "name": {'+
            '                    "nameComplement": null'+
            '                },'+
            '                "street": {'+
            '                    "hexaviaCode": 1751453,'+
            '                    "streetName": null,'+
            '                    "streetNumber": null,'+
            '                    "streetExt": null,'+
            '                    "streetComplement": null'+
            '                },'+
            '                "city": {'+
            '                    "zipCode": 92800,'+
            '                    "inseeCode": null,'+
            '                    "cityName": "PUTEAUX",'+
            '                    "cityComplement": null'+
            '                },'+
            '                "country": "FRANCE",'+
            '                "language": "FRA",'+
            '                "isDirectSave": true'+
            '            }'+
            '        ]'+
            '    }'+
            '}'+
            '';
    }
    
    public static String getAddNormalizedJson(){
        return '{'+
            '    "addSelectedAddressResponse": {'+
            '        "returnCode": "00203",'+
            '        "returnMessage": "Cette adresse existe dÃ©jÃ  dans le RAP",'+
            '        "address": {'+
            '            "IdRAP": 55198737,'+
            '            "name": null,'+
            '            "street": {'+
            '                "hexaviaCode": 1234400,'+
            '                "streetName": " VOIE IV",'+
            '                "streetNumber": 258'+
            '            },'+
            '            "city": {'+
            '                "zipCode": 31300,'+
            '                "inseeCode": 31300,'+
            '                "cityName": "COMMUNE V"'+
            '            },'+
            '            "country": "FRANCE",'+
            '            "language": "FRA",'+
            '            "isDirectSave": false'+
            '        }'+
            '    }'+
            '}'+
            '';
    }
    
    // Create site with name
    public static Site__c createSite(String Name) {
        
        Site__c c = new Site__c();
        c.Name = Name;
        return c;
    }
    
    // Create pds
    public static PDS__c createPDS(Site__c site) {
        
        PDS__c p = new PDS__c();
        p.Site__c = site.Id;
        p.Name = site.Name;
        return p;
    }
    
    // Create service souscrit
    public static Asset createServiceSouscrit(Account a, EntiteFacturation__c e, Site__c s) {
        
        Asset ss = new Asset();
        ss.Name = 'Eau et Ass';
        ss.AccountId = a.id;
        ss.EntiteFacturation__c = e.id;
        ss.Site__c = s.id;
        return ss;
    }
    
    // Create a user
    public static User createUser(){
        
        User u = new User();
        u.FirstName = 'Michael' + String.valueOf(Math.random() * 1000);
        u.LastName = 'Jockson' + String.valueOf(Math.random() * 1000);
        u.email = 'michael.jockson@123.com';
        u.username = 'michael.jockson@123.com';
        u.Alias = 'mjo';
        u.TimeZoneSidKey = 'GMT';
        u.LocaleSidKey = 'fr_FR_EURO';
        u.EmailEncodingKey = 'ISO-8859-1';
        u.LanguageLocaleKey = 'fr';        
        return u;
    }
}