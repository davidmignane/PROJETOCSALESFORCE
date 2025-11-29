/**
 * @description       : 
 * @author            : Aymen MTIR
 * @group             : 
 * @last modified on  : 09-30-2025
 * @last modified by  : Aymen MTIR
**/
// ========================================================================================================
// * Organisation   :     Portail Pro
// * File Name      :     PPRO_AssetListController.cls
// * Description    :     Controller
// * Source         :     appelé depuis LWC 
// * Date           :     30/09/2025
// * Test Class     :     PPRO_AssetListControllerTest   
// * Author         :     Aymen MTIR
// ========================================================================================================
public with sharing class PPRO_AssetListController {
    @AuraEnabled(cacheable=true)
    public static List<Account> getAccountsForUser() {
        User u = [SELECT ContactId FROM User WHERE Id = :UserInfo.getUserId()];
        if (u.ContactId == null) {
            return new List<Account>();
        }

        List<AccountContactRelation> acrList = [
            SELECT AccountId FROM AccountContactRelation
            WHERE ContactId = :u.ContactId
        ];

        Set<Id> accountIds = new Set<Id>();
        
        for (AccountContactRelation acr : acrList) {
            accountIds.add(acr.AccountId);
        }

        List<Account> accounts = [SELECT Id, Name, EF_RefClient__c, SIRET__c, Statut_SIRET__c FROM Account WHERE Id IN :accountIds];
        return accounts;
    }

}