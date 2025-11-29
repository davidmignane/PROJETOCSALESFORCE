/**
 * @description       : 
 * @author            : Aymen MTIR
 * @group             : 
 * @last modified on  : 10-13-2025
 * @last modified by  : Aymen MTIR
**/
public with sharing class PPRO_MultiEF_FlowActions {

    
    @TestVisible
    static Map<Id, Integer> efTestOverride;

    // ---- INPUT attendu par le Flow : 1 variable "contactIds" (Text Collection) ----
    public class Input {
        @InvocableVariable(required=true)
        public List<String> contactIds; // Ta Text Collection du Flow, mappée telle quelle
    }

    // ---- UNE SEULE METHODE INVOCABLE ----
    @InvocableMethod
    public static void updateUsers(List<Input> inputs) {
        // 0) Sanity
        if (inputs == null || inputs.isEmpty()) return;

        // 1) Agréger et dédupliquer tous les ContactIds
        Set<Id> contactSet = new Set<Id>();
        for (Input inRec : inputs) {
            if (inRec == null || inRec.contactIds == null) continue;
            for (String s : inRec.contactIds) {
                if (String.isBlank(s)) continue;
                try { contactSet.add((Id)s.trim()); } catch (Exception e) { /* ignore invalid */ }
            }
        }
        if (contactSet.isEmpty()) return;

        // 2) Contact -> comptes via ACR (1 requête, pas en boucle)
        Map<Id, Set<Id>> cToAcc = new Map<Id, Set<Id>>();
        for (Id cid : contactSet) cToAcc.put(cid, new Set<Id>());

        for (AccountContactRelation acr : [
            SELECT ContactId, AccountId
            FROM AccountContactRelation
            WHERE ContactId IN :contactSet AND IsDeleted = false
        ]) {
            if (acr.ContactId != null && acr.AccountId != null) {
                cToAcc.get(acr.ContactId).add(acr.AccountId);
            }
        }

        // 3) + compte principal (1 requête)
        for (Contact c : [
            SELECT Id, AccountId
            FROM Contact
            WHERE Id IN :contactSet
        ]) {
            if (c.AccountId != null) cToAcc.get(c.Id).add(c.AccountId);
        }

        // 4) Tous les comptes uniques
        Set<Id> allAcc = new Set<Id>();
        for (Set<Id> s : cToAcc.values()) allAcc.addAll(s);

        // 5) EF par compte via Account.NombreEntiteFacturation__c (1 requête)
        Map<Id, Integer> efByAcc = new Map<Id, Integer>();
        if (!allAcc.isEmpty()) {
            for (Account a : [
                SELECT Id, NombreEntiteFacturation__c
                FROM Account
                WHERE Id IN :allAcc
            ]) {
                // efByAcc.put(
                //     a.Id,
                //     a.NombreEntiteFacturation__c == null ? 0 :
                //     Integer.valueOf(a.NombreEntiteFacturation__c)
                // );
                
            Integer raw = (a.NombreEntiteFacturation__c == null)
                ? 0
                : Integer.valueOf(a.NombreEntiteFacturation__c);

            // 🔒 En test uniquement, on accepte une valeur override si fournie
            Integer val = (Test.isRunningTest() && efTestOverride != null && efTestOverride.containsKey(a.Id))
                ? efTestOverride.get(a.Id)
                : raw;

            efByAcc.put(a.Id, val);

            }
        }

        // 6) Total EF par contact (en mémoire)
        Map<Id, Integer> totalByContact = new Map<Id, Integer>();
        for (Id cid : contactSet) {
            Integer total = 0;
            for (Id aid : cToAcc.get(cid)) {
                Integer n = efByAcc.get(aid);
                if (n != null) total += n;
            }
            totalByContact.put(cid, total);
        }

        // 7) Récupérer les Users concernés (1 requête)
        List<User> toUpdate = new List<User>();
        for (User u : [
            SELECT Id, ContactId, PPRO_MultiEF__c
            FROM User
            WHERE ContactId IN :contactSet
        ]) {
            Integer total = totalByContact.get(u.ContactId);
            Boolean newVal = (total != null && total > 1);
            if (u.PPRO_MultiEF__c != newVal) {
                toUpdate.add(new User(Id = u.Id, PPRO_MultiEF__c = newVal));
            }
        }

        // 8) DML unique
        if (!toUpdate.isEmpty()) update toUpdate;
    }
}