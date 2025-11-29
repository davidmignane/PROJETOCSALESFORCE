/**
 * @author Madicke BALDE
 * @description classe pour la création de user de test
 */
@isTest
public with sharing class ILI_Cls001_Factoty_TST {
    
    public static User createUser (String profileName, Map<String, Object> defaultFields) {
        Set<String> setProfileName = new Set<String>();
        if(profileName == 'System Administrator' || profileName == 'Administrateur système') {
            setProfileName.addAll(new set<String>{'System Administrator','Administrateur système'});
        } else{
            setProfileName.add(profileName);
        }
        
        return createUser(setProfileName, defaultFields);
    }
    
    /*
     * @description : prendre en compte la langue de l'user
     */
    public static User createUser (Set<String> profileNames, Map<String, Object> defaultFields) {
        User u = new User(
            alias = 'ILIADU',
            CommunityNickName = 'IliadeUserTest',
            email='iliade.user.test@suez.com',
            lastname='IliadeUser',
            languagelocalekey='fr',
            localesidkey='fr_FR',
            username='iliade.user@suez.com',
            emailencodingkey='UTF-8',
            timezonesidkey='Europe/Paris'

        );
        
        u.profileId = [SELECT Id FROM Profile WHERE Name in :profileNames LIMIT 1][0].Id;
        fillObjectWithDefaultFields(u, defaultFields);
        return u;
    }

    
    /*AJR PORTAIL PRO*/
    public static User createUser2 (String profileName, Map<String, Object> defaultFields) {
        Set<String> setProfileName = new Set<String>();
        if(profileName == 'System Administrator' || profileName == 'Administrateur système') {
            setProfileName.addAll(new set<String>{'System Administrator','Administrateur système'});
        } else{
            setProfileName.add(profileName);
        }
        
        return createUser2(setProfileName, defaultFields);
    }
    
    /*
     * @description : prendre en compte la langue de l'user
     */
    public static User createUser2 (Set<String> profileNames, Map<String, Object> defaultFields) {
        
         Account a = TestDataFactory.createAccount();
            insert a;
            Contact c = new Contact(FirstName='JOHN', LastName='DOE', Email='john.doe@test.com',Salutation= 'Mr.', AccountId=a.Id);
            insert c;
            
        
        User u = new User(
            alias = 'ILIADU',
            CommunityNickName = 'IliadeUserTest',
            email='iliade.user.test@suez.com',
            lastname='IliadeUser',
            languagelocalekey='fr',
            localesidkey='fr_FR',
            username='iliade.user@suez.com',
            emailencodingkey='UTF-8',
            timezonesidkey='Europe/Paris',
            ContactId = c.Id
        );
        
        u.profileId = [SELECT Id FROM Profile WHERE Name in :profileNames LIMIT 1][0].Id;
        fillObjectWithDefaultFields(u, defaultFields);
        return u;
    }

       /*------------------------------------------------------------
    Author: Madicke BALDE
    Description: Function to fill an object to create with a list default values
    Inputs: obj: Object API Name 
            Map<String, Object>: key = field api name and value = value of the field
    Returns: void
    ------------------------------------------------------------*/
    private static void fillObjectWithDefaultFields(Sobject obj, Map<String, Object> valueFields){
        if (valueFields != null && obj != null){
            for (String key : valueFields.keyset()){
                obj.put(key, valueFields.get(key));
            }
        }
    }
     
    /**
    @author Madicke BALDE
    @date 23/08/2019
    @description méthode de test d'assignation de permSet type sales/Gestion commerciale
    */
    public static PermissionSetAssignment[] getPermissionSetAssignement (Id userId, String[] psetNameList){
        System.debug('###### id '+userId);

        PermissionSet[] listpermSet = [SELECT Id FROM PermissionSet WHERE Name IN :psetNameList];

        // force calculation of the PSG if it is not already Updated
        for(PermissionSetGroup psg : [SELECT Status FROM PermissionSetGroup WHERE DeveloperName in :psetNameList]) {
            if(psg.Status != 'Updated') {
            Test.calculatePermissionSetGroup(psg.Id);
            }
        } 
        
        PermissionSetAssignment[] listPermissionSetAssignment = new PermissionSetAssignment[]{};
        for (PermissionSet permSet :listpermSet ){
                listPermissionSetAssignment.add(new PermissionSetAssignment(AssigneeId = userId, PermissionSetId = permSet.Id ));
        }
        return listPermissionSetAssignment;
   }

    /**
     * @description Attribution d'un groupe de Custom Permission à un utilisateur
     * @return void
     */
    public static void addCustomPermToUser(Id userId, Set<String> cpNames) {
        /** Correction sur nommage de la PSET - Avant, pb si appel successif dans la même seconde pour des users différents */
        String psetName = 'A'+ userId + Datetime.now().format('yyyyMMddhhmmss');
        
        // Requête ou Insertion d'une pset pour contenir les custom permissions
        PermissionSet[] psetACPTU = [SELECT Id FROM PermissionSet WHERE Name = :psetName];
        PermissionSet pset = null;
        if (psetACPTU != null && psetACPTU.size() > 0) {
            pset = psetACPTU[0];
        } else {
            pset = new PermissionSet(Label = psetName, Name = psetName);
            insert pset;
        }

        // Liaison entre la PSET et l'utilisateur si non existante
        PermissionSetAssignment[] psa = [SELECT Id FROM PermissionSetAssignment WHERE AssigneeId = :userId AND PermissionSetId = :pset.Id];
        if (psa == null || psa.size() == 0) {
            insert new PermissionSetAssignment(AssigneeId = userId, PermissionSetId = pset.Id);
        }

        // Requête des Custom Permissions
        CustomPermission[] customPermissions = [SELECT Id FROM CustomPermission WHERE DeveloperName IN :cpNames];

        // Création du lien entre la PSET créée et les CP requêtées
        SetupEntityAccess[] setupEntityAccesses = new SetupEntityAccess[]{};
        for (CustomPermission cp : customPermissions) {
            setupEntityAccesses.add(new SetupEntityAccess(ParentId = pset.Id, SetupEntityId = cp.Id));
        }
        insert setupEntityAccesses;
    }
    
}