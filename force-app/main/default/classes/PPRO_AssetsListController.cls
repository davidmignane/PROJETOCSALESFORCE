/**
 * @description       : 
 * @author            : Amal Jridi
 * @group             : 
 * @last modified on  : 09-26-2025
 * @last modified by  : Amal Jridi
**/
// ========================================================================================================
// * Organisation   :     Portail Pro
// * File Name      :     PPRO_AssetsListController.cls
// * Description    :     Requête pour LWC liste des sites
// * Source         :     appelé depuis LWC 
// * Date           :     24/09/2025
// * Test Class     :     PPRO_AssetsListControllerTest   
// * Author         :     Amal Jridi
// ========================================================================================================
public with sharing class PPRO_AssetsListController {



    @AuraEnabled(cacheable=true)
    public static Boolean isUserMultiEF() {
        User u = [SELECT PPRO_MultiEF__c FROM User WHERE Id = :UserInfo.getUserId()];
        return u.PPRO_MultiEF__c;
    }

    //Récupérer les comptes liés au user connecté via ACR
    public static Set<Id> getAccountsForUser() {
        User u = [SELECT ContactId FROM User WHERE Id = :UserInfo.getUserId()];
        if (u.ContactId == null) {
            return new Set<Id>();
        }

        List<AccountContactRelation> acrList = [
            SELECT AccountId FROM AccountContactRelation
            WHERE ContactId = :u.ContactId
        ];

        Set<Id> accountIds = new Set<Id>();
        for (AccountContactRelation acr : acrList) {
            accountIds.add(acr.AccountId);
        }
        return accountIds;
    }

    //Récupérer les assets liés à une liste de comptes
    public static List<Asset> getAssetsByAccounts(Set<Id> accountIds) {
       
      List<Asset> assetList = [SELECT Id, Name, AccountId, PPRO_ODY_Compte_Id__c,                   
            EntiteFacturation__c, EntiteFacturation__r.Name,
            Site__c, Site__r.Name,
            Matricule_compteur_actif__c, StatutService__c
            FROM Asset
            WHERE AccountId IN :accountIds
        ];
        system.debug('AJR getAssetsByAccounts'+ assetList);
      return assetList;
    }
    //Récupérer les données EF
    @AuraEnabled(cacheable=true)
    public static List<Asset> getEFDataForUser() {
        User u = [SELECT ContactId FROM User WHERE Id = :UserInfo.getUserId()];
        if (u.ContactId == null) {
            return new List<Asset>();
        }
        Set<Id> accountIds = getAccountsForUser();

        List<Account> accounts = [
            SELECT Id, NombreEntiteFacturation__c
            FROM Account
            WHERE Id IN :accountIds
        ];

        Integer totalEF = 0;
        for (Account acc : accounts) {
            totalEF += acc.NombreEntiteFacturation__c != null ? acc.NombreEntiteFacturation__c.intValue() : 0;
        }
        if (totalEF >= 1) {
            return getAssetsByAccounts(accountIds);
        } else {
            return new List<Asset>();
        }
    }

    //Mettre à jour le champ PPRO_MultiEF__c 
    @AuraEnabled
    public static void updateUserEFStatus() {
        User u = [SELECT Id, ContactId, PPRO_MultiEF__c FROM User WHERE Id = :UserInfo.getUserId()];
        if (u.ContactId == null) {
            return;
        }
        Set<Id> accountIds = getAccountsForUser();
        List<Account> accounts = [
            SELECT Id, NombreEntiteFacturation__c
            FROM Account
            WHERE Id IN :accountIds
        ];

        Integer totalEF = 0;
        for (Account acc : accounts) {
            totalEF += acc.NombreEntiteFacturation__c != null ? acc.NombreEntiteFacturation__c.intValue() : 0;
        }

        u.PPRO_MultiEF__c = (totalEF > 1);
        update u;
}
    @AuraEnabled(cacheable=true)
    public static Boolean hasCustomPermission() {
        return FeatureManagement.checkPermission('CP_PPRO_Configs');
    }
}