/**
 * @description       :
 * @author            : david.diop.ext@suez.com
 * @group             :
 * @last modified on  : 03-27-2025
 * @last modified by  : David mignane DIOP
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   09-24-2024   david.diop.ext@suez.com   Initial Version
 **/
global class SandboxPostRefreshController implements SandboxPostCopy {
    
    global void runApexClass(SandboxContext context) {
        String sandboxName = context.sandboxName();
        if(sandboxName.contains('dev') || sandboxName.contains('UAT') || sandboxName.contains('mep')){
            sandboxName = 'DEV';
        } else if (sandboxName.contains('form')){
            sandboxName = 'FORM';
        }else if(sandboxName.contains('preprod')){
            sandboxName = 'PREPROD';
        } else {
            sandboxName = 'DEV';
        }
        runPostRefreshAction(sandboxName);
        
    }
    public void runPostRefreshAction(String sandboxName) {
        
        // initialise named credential based DEV
        If(sandboxName == 'FORM' || sandboxName == 'PREPROD'){
            List<MetadataService.NamedCredential> namedCredDevList = updateNamedCredential('DEV');
            MetadataService.MetadataPort service1 = MetadataService.createService();
            if(!Test.isRunningTest() && !namedCredDevList.isEmpty()){
                service1.updateMetadata(namedCredDevList);
            }
        }
        List<MetadataService.NamedCredential> namedCredList = updateNamedCredential(sandboxName);
        MetadataService.MetadataPort service1 = MetadataService.createService();
        if(!Test.isRunningTest() && !namedCredList.isEmpty()){
            service1.updateMetadata(namedCredList);
        }
        
        List<MetadataService.CustomMetadata> customMetaList = updateCustomMetadata(sandboxName);
        MetadataService.MetadataPort service2 = MetadataService.createService();
        if(!Test.isRunningTest() && !customMetaList.isEmpty()){
            service2.updateMetadata(customMetaList);
        }
        
        List<MetadataService.RemoteSiteSetting> remoteSSList = updateRemoteSiteSetting(sandboxName);
        MetadataService.MetadataPort service3 = MetadataService.createService();
        if(!Test.isRunningTest() && !remoteSSList.isEmpty()){
            service3.updateMetadata(remoteSSList);
        }
        
        List<MetadataService.CustomField> customFieldList = updateCustomField(sandboxName);
        MetadataService.MetadataPort service5 = MetadataService.createService();
        if(!Test.isRunningTest() && !customFieldList.isEmpty()){
            System.debug('test'+customFieldList);
            service5.updateMetadata(customFieldList);
        }
        
        //Supprimer les identifiants Odigo_Login et Call Center
        if(!Test.isRunningTest()){
            deleteUserOdigoIdentifiant();
        }
        if(!Test.isRunningTest()){
            majOdigoConfiguration();
        }
        
        //Desactive users
        if(!Test.isRunningTest() && sandboxName == 'FORM'){
            desactiveUsers(sandboxName);
        }
    }
    
    public static List<MetadataService.NamedCredential> updateNamedCredential(String sandboxName){
        List<ParametragePostRefresh__mdt> namedCredList = [SELECT id, NC_Endpoint__c, NC_isActive__c,NC_Name__c, NC_principalType__c,NC_protocol__c
                                                           FROM ParametragePostRefresh__mdt
                                                           WHERE NC_isActive__c = TRUE
                                                           AND SandboxName__c =: sandboxName];
        
        List<MetadataService.NamedCredential> namedCredToUpdate = new List<MetadataService.NamedCredential>();
        if(namedCredList.size() > 0){
            for(ParametragePostRefresh__mdt nc : namedCredList){
                MetadataService.NamedCredential credential = new MetadataService.NamedCredential();
                credential.label = nc.NC_Name__c;
                credential.endpoint = nc.NC_Endpoint__c;
                credential.fullName = nc.NC_Name__c;
                credential.principalType = nc.NC_principalType__c;
                credential.protocol = nc.NC_protocol__c;
                namedCredToUpdate.add(credential);
            }
        }
        return namedCredToUpdate;
    }
    
    public static List<MetadataService.CustomMetadata> updateCustomMetadata(String sandboxName){
        
        List<MetadataService.CustomMetadata> customMetaToUpdate = new List<MetadataService.CustomMetadata>();
        List<ParametragePostRefresh__mdt> customMetaList = [SELECT id, SandboxName__c,MDT001_Label__c,MDT001_Name__c,MDT001_Value__c
                                                            FROM ParametragePostRefresh__mdt 
                                                            WHERE  MDT001_isActive__c = TRUE 
                                                            AND SandboxName__c =: sandboxName];
        
        if(customMetaList.size() > 0){
            
            for(ParametragePostRefresh__mdt mt : customMetaList){
                MetadataService.CustomMetadata mdt = new MetadataService.CustomMetadata();
                MetadataService.CustomMetadataValue  customFields1 = new MetadataService.CustomMetadataValue();
                List<MetadataService.CustomMetadataValue>  customFieldsList = new List<MetadataService.CustomMetadataValue>();
                
                String mdtFullName = 'SYNC_MDT001_ParametrageSynchro__mdt.'+ mt.MDT001_Name__c;
                mdt.label = mt.MDT001_Label__c;
                mdt.fullName = mdtFullName;
                mdt.protected_x = false;
                customFields1.field = 'Valeur__c';
                customFields1.value = mt.MDT001_Value__c;
                customFieldsList.add(customFields1);
                mdt.values = customFieldsList;
                customMetaToUpdate.add(mdt);
            }
        }
        return customMetaToUpdate;
    }
    
    public static List<MetadataService.RemoteSiteSetting> updateRemoteSiteSetting(String sandboxName){
        
        List<ParametragePostRefresh__mdt> RSSList = [SELECT id, RSS_FullName__c, RSS_Url__c, RSS_DisableProtocolSecurity__c, RSS_IsActiveField__c
                                                     FROM ParametragePostRefresh__mdt
                                                     WHERE RSS_isActive__c = TRUE
                                                     AND SandboxName__c =: sandboxName  ];
        
        List<MetadataService.RemoteSiteSetting> RSSToUpdate = new List<MetadataService.RemoteSiteSetting>();
        if(RSSList.size() > 0){
            for(ParametragePostRefresh__mdt rss : RSSList){
                MetadataService.RemoteSiteSetting c = new MetadataService.RemoteSiteSetting();
                c.fullName = rss.RSS_FullName__c;
                c.url = rss.RSS_Url__c;
                c.disableProtocolSecurity = rss.RSS_DisableProtocolSecurity__c;
                c.isActive = rss.RSS_IsActiveField__c;
                RSSToUpdate.add(c);
            }
        }
        return RSSToUpdate;
    }
    
    public static List<MetadataService.CustomField> updateCustomField(String sandboxName){
        List<ParametragePostRefresh__mdt> cfList = [SELECT id, CF_FullName__c, CF_formula__c, CF_customDataType__c, CF_label__c, CF_ObjectApiName__c
                                                    FROM ParametragePostRefresh__mdt
                                                    WHERE CF_isActive__c = TRUE
                                                    AND SandboxName__c =: sandboxName];
        
        List<MetadataService.CustomField> cfToUpdate = new List<MetadataService.CustomField>();
        if(cfList.size() > 0){
            for(ParametragePostRefresh__mdt c : cfList){
                MetadataService.CustomField cf = new MetadataService.CustomField();
                String caFullName = c.CF_ObjectApiName__c+'.'+ c.CF_FullName__c;
                cf.fullName = caFullName;
                cf.label = c.CF_label__c;
                cf.formula = c.CF_formula__c;
                cf.type_x = c.CF_customDataType__c;
                cfToUpdate.add(cf);
            }
        }
        return cfToUpdate;
    }
    
    @future
    public static void majOdigoConfiguration(){
        
        ParametragePostRefresh__mdt odigoRecord = [SELECT id, OdigoRecord__c,IsActive_OdigoRecord__c
                                                   FROM ParametragePostRefresh__mdt
                                                   WHERE IsActive_OdigoRecord__c = TRUE];
        
        OdigoCti__Conf__c odigoToUpdate = [SELECT Id, Name 
                                           FROM OdigoCti__Conf__c
                                           WHERE Name = 'Conf_Odigo' 
                                           LIMIT 1];
        
        if(odigoToUpdate != null){
            OdigoCti__Conf__c odigo = (OdigoCti__Conf__c) JSON.deserialize(odigoRecord.OdigoRecord__c, OdigoCti__Conf__c.class);
            odigo.Id = odigoToUpdate.Id;
            try {
                Update odigo;
            } catch (Exception e) {
                system.debug('error:'+e.getMessage());
            }
        }
    }
    
    public static void deleteUserOdigoIdentifiant(){
        
        List<User> odigoUserList = [SELECT Id, OdigoCti__Odigo_login__c, CallCenterId 
                                    FROM User 
                                    WHERE OdigoCti__Odigo_login__c <> null];
        
        if(odigoUserList.size()> 0){
            for(User u:odigoUserList){
                u.OdigoCti__Odigo_login__c = '';
                u.CallCenterId = null;
            }
            
            try {
                update odigoUserList;
            } catch (Exception e) {
                system.debug('error:'+e.getMessage());
            }
        }
    }
    
    public static void desactiveUsers(String sandboxName){
        
        List<ParametragePostRefresh__mdt> userProfileList = [SELECT id, User_profile__c
                                                             FROM ParametragePostRefresh__mdt
                                                             WHERE User_isActive__c = TRUE
                                                             AND SandboxName__c =: sandboxName];
        
        if(userProfileList.size() > 0){
            Map<String, String> userProfileMap = new Map<String, String>();
            for(ParametragePostRefresh__mdt pro : userProfileList){
                userProfileMap.put(pro.User_profile__c, pro.Id);
            }
            
            List<User> userList = new List<User>();
            if(!Test.isRunningTest()){
                BAT_DeactivateUsers bc =  new BAT_DeactivateUsers(200,userProfileMap);
                Database.executeBatch(bc, 20);
            } else {
                userList = [SELECT id, Name, Profile.Name, UserRole.Name, IsActive, Alias
                            FROM User 
                            WHERE Profile.Name IN: userProfileMap.keySet() 
                            LIMIT 1];
            }
        }
    }
}