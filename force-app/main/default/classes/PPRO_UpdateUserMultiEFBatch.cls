/**
 * Batch Apex : met à jour User.PPRO_MultiEF__c en fonction du total
 * des NombreEntiteFacturation__c sur tous les comptes liés au Contact
 * (ACR + compte principal).
 *
 * Règle : PPRO_MultiEF__c = (totalEFsForContact > 1)
 */
public class PPRO_UpdateUserMultiEFBatch implements Database.Batchable<SObject> {

    // Optionnel : scope recommandé entre 100 et 500 selon vos volumes
    private Integer scopeSize;

    public PPRO_UpdateUserMultiEFBatch(Integer scopeSizeParam) {
        this.scopeSize = scopeSizeParam;
    }
    public PPRO_UpdateUserMultiEFBatch() {
        this(200);
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, ContactId, PPRO_MultiEF__c
            FROM User
            WHERE ContactId != NULL
            // AND IsActive = true
        ]);
    }

    public void execute(Database.BatchableContext bc, List<User> scope) {
        if (scope.isEmpty()) return;

        Set<Id> contactIds = new Set<Id>();
        for (User u : scope) {
            if (u.ContactId != null) {
                contactIds.add(u.ContactId);
            }
        }
        if (contactIds.isEmpty()) return;

        Map<Id, Set<Id>> contactIdToAccountIds = new Map<Id, Set<Id>>();
        for (Id cid : contactIds) {
            contactIdToAccountIds.put(cid, new Set<Id>());
        }

        for (AccountContactRelation acr : [
            SELECT ContactId, AccountId
            FROM AccountContactRelation
            WHERE ContactId IN :contactIds
        ]) {
            if (acr.ContactId != null && acr.AccountId != null && contactIdToAccountIds.containsKey(acr.ContactId)) {
                contactIdToAccountIds.get(acr.ContactId).add(acr.AccountId);
            }
        }

        for (Contact c : [
            SELECT Id, AccountId
            FROM Contact
            WHERE Id IN :contactIds
        ]) {
            if (c.AccountId != null && contactIdToAccountIds.containsKey(c.Id)) {
                contactIdToAccountIds.get(c.Id).add(c.AccountId);
            }
        }

        Set<Id> allAccountIds = new Set<Id>();
        for (Set<Id> accIds : contactIdToAccountIds.values()) {
            allAccountIds.addAll(accIds);
        }

        Map<Id, Decimal> accountIdToNombreEF = new Map<Id, Decimal>();
        if (!allAccountIds.isEmpty()) {
            for (Account a : [
                SELECT Id, NombreEntiteFacturation__c
                FROM Account
                WHERE Id IN :allAccountIds
            ]) {
                Decimal v = (a.NombreEntiteFacturation__c == null) ? 0 : a.NombreEntiteFacturation__c;
                accountIdToNombreEF.put(a.Id, v);
            }
        }

        Map<Id, Decimal> contactIdToTotalEF = new Map<Id, Decimal>();
        for (Id cid : contactIdToAccountIds.keySet()) {
            Decimal total = 0;
            for (Id accId : contactIdToAccountIds.get(cid)) {
                Decimal val = accountIdToNombreEF.get(accId);
                if (val != null) total += val;
            }
            contactIdToTotalEF.put(cid, total);
        }

        List<User> toUpdate = new List<User>();
        for (User u : scope) {
            Decimal total = contactIdToTotalEF.get(u.ContactId);
            Boolean newValue = (total != null && total > 1);
            if (u.PPRO_MultiEF__c != newValue) {
                toUpdate.add(new User(
                    Id = u.Id,
                    PPRO_MultiEF__c = newValue
                ));
            }
        }

        if (!toUpdate.isEmpty()) {
            update toUpdate;
        }
    }

    public void finish(Database.BatchableContext bc) {
        
    }
}