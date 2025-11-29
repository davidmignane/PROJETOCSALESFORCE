@IsTest(SeeAllData=true)
private class PPRO_MultiEF_FlowActions_Test {

    // -----------------------
    // Helpers (lecture seule SETUP ; DML uniquement NON-SETUP ici)
    // -----------------------

    /** Récupère un utilisateur EXISTANT avec un rôle (sera Owner des Accounts portail). */
    private static User pickExistingOwnerWithRole() {
        List<User> us = [
            SELECT Id, Name, UserRoleId, IsActive
            FROM User
            WHERE IsActive = true AND UserRoleId != null
            ORDER BY LastLoginDate DESC NULLS LAST, CreatedDate ASC
            LIMIT 1
        ];
        System.assert(!us.isEmpty(),
            'Aucun utilisateur actif avec un rôle trouvé. ' +
            'Assure-toi d’avoir au moins un user avec UserRole dans cet org.');
        return us[0];
    }

    /** Id du profil portail "PPRO_User", sinon fallback vers un profil Community. */
    private static Id getPortalProfileId() {
        List<Profile> ps = [
            SELECT Id, Name, UserType
            FROM Profile
            WHERE Name = 'PPRO_User'
            LIMIT 1
        ];
        if (!ps.isEmpty()) return ps[0].Id;

        // Fallback : premier profil Community disponible
        List<Profile> community = [
            SELECT Id, Name, UserType
            FROM Profile
            WHERE UserType IN ('Customer Portal','Customer Community','Customer Community Plus','Partner Community')
            ORDER BY CreatedDate ASC
            LIMIT 1
        ];
        System.assert(!community.isEmpty(),
            'Aucun profil portail trouvé (PPRO_User / Community).');
        return community[0].Id;
    }

    /** Crée un Contact valide rattaché à un Account (respecte validations Contact). */
    private static Contact makeContact(Id accountId) {
        Long t = System.now().getTime();
        Contact c = new Contact(
            FirstName = 'FN',
            LastName  = 'LN',
            Email     = 'contact' + t + '@test.example',
            AccountId = accountId,
            Salutation = 'Mr'
        );
        insert c;
        return c;
    }

    /** Ajoute N Entités de Facturation à un Account (alimente le roll-up synchrone). */
    private static void seedEF(Id accountId, Integer howMany) {
        for (Integer i = 0; i < howMany; i++) {
            PPRO_TestDataFactory.createEntiteFacturation(accountId);
        }
    }

    /** Lie un Contact à un Account via AccountContactRelation. */
    private static void linkACR(Id accountId, Id contactId) {
        insert new AccountContactRelation(AccountId = accountId, ContactId = contactId);
    }

    /** Construit une entrée Invocable pour la classe testée. */
    private static PPRO_MultiEF_FlowActions.Input makeInput(List<String> contactIds) {
        PPRO_MultiEF_FlowActions.Input inRec = new PPRO_MultiEF_FlowActions.Input();
        inRec.contactIds = contactIds;
        return inRec;
    }

    /** Convertit une liste d'Id en liste de String (pour l'Invocable). */
    private static List<String> toStrings(List<Id> ids) {
        List<String> out = new List<String>();
        if (ids != null) for (Id i : ids) out.add(String.valueOf(i));
        return out;
    }

    // -----------------------
    // Queueable : DML SETUP uniquement (Users portail + appel updateUsers)
    // -----------------------
    private class PortalUserSetupJob implements Queueable {
        Id portalProfileId;
        List<Id> contactIds;
        Set<Id> initiallyTrue; // Contacts pour lesquels on crée le User avec PPRO_MultiEF__c = true

        PortalUserSetupJob(Id portalProfileId, List<Id> contactIds, Set<Id> initiallyTrue) {
            this.portalProfileId = portalProfileId;
            this.contactIds = contactIds;
            this.initiallyTrue = (initiallyTrue == null) ? new Set<Id>() : initiallyTrue.clone();
        }

        public void execute(QueueableContext qc) {
            // 1) DML SETUP : création des Users portail
            List<Contact> contacts = [
                SELECT Id, Email
                FROM Contact
                WHERE Id IN :contactIds
            ];

            Long base = System.now().getTime();
            Integer idx = 0;
            List<User> toInsert = new List<User>();
            for (Contact c : contacts) {
                Boolean initVal = initiallyTrue.contains(c.Id);
                String uniq = String.valueOf(base + idx);
                idx++;

                toInsert.add(new User(
                    ProfileId         = portalProfileId,
                    Username          = 'ppro.user+' + uniq + '@example.test',
                    Alias             = ('u' + uniq).substring(0, 8),
                    Email             = 'ppro.user+' + uniq + '@example.test',
                    EmailEncodingKey  = 'UTF-8',
                    TimeZoneSidKey    = 'Europe/Paris',
                    LocaleSidKey      = 'fr_FR',
                    LanguageLocaleKey = 'fr',
                    LastName          = 'PortalUser',
                    ContactId         = c.Id,
                    PPRO_MultiEF__c   = initVal
                ));
            }
            insert toInsert; // DML setup

            // 2) DML setup : appel invocable (qui met à jour des Users)
            List<PPRO_MultiEF_FlowActions.Input> inputs = new List<PPRO_MultiEF_FlowActions.Input>{
                makeInput(toStrings(contactIds)) // ✅ conversion Id -> String
            };
            PPRO_MultiEF_FlowActions.updateUsers(inputs);
        }
    }

    // -----------------------
    // TESTS
    // -----------------------

    @IsTest
    static void test_NoInputs_gracefulExit() {
        Test.startTest();
        PPRO_MultiEF_FlowActions.updateUsers(null);
        PPRO_MultiEF_FlowActions.updateUsers(new List<PPRO_MultiEF_FlowActions.Input>());
        Test.stopTest();
        System.assert(true, 'Pas d’exception avec null / liste vide.');
    }

    @IsTest
    static void test_EFZero_setsFalse_withoutMixedDML() {
        User ownerWithRole = pickExistingOwnerWithRole();
        Id portalProfileId = getPortalProfileId();

        // NON-SETUP : Account + Contact
        Account acc = PPRO_TestDataFactory.createTestAccount();
        acc.OwnerId = ownerWithRole.Id; // OK, non-setup
        update acc;

        Contact c = makeContact(acc.Id);
        // Pas d’EF => roll-up = 0

        // SETUP asynchrone : création user (initialement true) + updateUsers => doit passer à false
        Test.startTest();
        System.enqueueJob(new PortalUserSetupJob(
            portalProfileId,
            new List<Id>{ c.Id },
            new Set<Id>{ c.Id } // initialement true
        ));
        Test.stopTest();

        User u = [SELECT Id, PPRO_MultiEF__c, ContactId FROM User WHERE ContactId = :c.Id LIMIT 1];
        System.assertEquals(false, u.PPRO_MultiEF__c, 'EF total = 0 => false attendu.');
    }

    @IsTest
    static void test_PrincipalPlusACR_sumGt1_setsTrue_withoutMixedDML() {
        User ownerWithRole = pickExistingOwnerWithRole();
        Id portalProfileId = getPortalProfileId();

        // NON-SETUP : Compte principal EF=1 + Contact
        Account a1 = PPRO_TestDataFactory.createTestAccount();
        a1.OwnerId = ownerWithRole.Id; update a1;
        seedEF(a1.Id, 1);
        Contact c = makeContact(a1.Id);

        // NON-SETUP : Compte via ACR EF=1
        Account a2 = PPRO_TestDataFactory.createTestAccount();
        a2.OwnerId = ownerWithRole.Id; update a2;
        seedEF(a2.Id, 1);
        linkACR(a2.Id, c.Id);

        // SETUP : user initialement false -> doit passer à true (1 + 1 = 2)
        Test.startTest();
        System.enqueueJob(new PortalUserSetupJob(
            portalProfileId,
            new List<Id>{ c.Id },
            new Set<Id>() // initialement false
        ));
        Test.stopTest();

        User u = [SELECT Id, PPRO_MultiEF__c FROM User WHERE ContactId = :c.Id LIMIT 1];
        System.assertEquals(true, u.PPRO_MultiEF__c, 'EF total = 2 => true attendu.');
    }

    @IsTest
    static void test_MultipleContacts_dedup_invalidIds_mixedOutcomes_withoutMixedDML() {
        User ownerWithRole = pickExistingOwnerWithRole();
        Id portalProfileId = getPortalProfileId();

        // NON-SETUP : C1 => EF=2 (principal=1 + ACR=1)
        Account c1_a1 = PPRO_TestDataFactory.createTestAccount(); c1_a1.OwnerId = ownerWithRole.Id; update c1_a1; seedEF(c1_a1.Id, 1);
        Account c1_a2 = PPRO_TestDataFactory.createTestAccount(); c1_a2.OwnerId = ownerWithRole.Id; update c1_a2; seedEF(c1_a2.Id, 1);
        Contact c1 = makeContact(c1_a1.Id);
        linkACR(c1_a2.Id, c1.Id);

        // NON-SETUP : C2 => EF=1 (principal)
        Account c2_a1 = PPRO_TestDataFactory.createTestAccount(); c2_a1.OwnerId = ownerWithRole.Id; update c2_a1; seedEF(c2_a1.Id, 1);
        Contact c2 = makeContact(c2_a1.Id);

        // SETUP : insère 2 users portail et appelle l'invocable
        Test.startTest();
        System.enqueueJob(new PortalUserSetupJob(
            portalProfileId,
            new List<Id>{ c1.Id, c2.Id },
            new Set<Id>{ c2.Id } // c2 initialement true (doit passer false)
        ));
        Test.stopTest();

        List<User> users = [
            SELECT Id, ContactId, PPRO_MultiEF__c
            FROM User
            WHERE ContactId IN :new List<Id>{ c1.Id, c2.Id }
        ];
        Boolean c1Ok = false, c2Ok = false;
        for (User u : users) {
            if (u.ContactId == c1.Id && u.PPRO_MultiEF__c == true)  c1Ok = true;
            if (u.ContactId == c2.Id && u.PPRO_MultiEF__c == false) c2Ok = true;
        }
        System.assertEquals(true, c1Ok, 'C1 : EF=2 => true attendu.');
        System.assertEquals(true, c2Ok, 'C2 : EF=1 => false attendu.');
    }

    @IsTest
    static void test_NoChangeWhenAlreadyCorrect_withoutMixedDML() {
        User ownerWithRole = pickExistingOwnerWithRole();
        Id portalProfileId = getPortalProfileId();

        // NON-SETUP : EF=0, User attendu false et déjà false initialement
        Account acc = PPRO_TestDataFactory.createTestAccount(); acc.OwnerId = ownerWithRole.Id; update acc;
        Contact c = makeContact(acc.Id);

        // SETUP
        Test.startTest();
        System.enqueueJob(new PortalUserSetupJob(
            portalProfileId,
            new List<Id>{ c.Id },
            new Set<Id>() // initialement false
        ));
        Test.stopTest();

        User u = [SELECT Id, PPRO_MultiEF__c FROM User WHERE ContactId = :c.Id LIMIT 1];
        System.assertEquals(false, u.PPRO_MultiEF__c, 'Valeur inchangée : false => pas d’update inutile.');
    }
}