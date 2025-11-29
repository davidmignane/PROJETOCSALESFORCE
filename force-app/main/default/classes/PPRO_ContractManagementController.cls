/**
 * @description       : 
 * @author            : Aymen MTIR
 * @group             : 
 * @last modified on  : 10-13-2025
 * @last modified by  : Aymen MTIR
 **/
public without sharing class PPRO_ContractManagementController {
    public class InitResponse {
        @AuraEnabled public BackofficeInfo backoffice;
    }
    public class BackofficeInfo {
        @AuraEnabled public String CaseNumber;
        @AuraEnabled public String Status;
    }
    public class SearchResponse {
        @AuraEnabled public EntiteFacturation__c ef1;
        @AuraEnabled public List < EntiteFacturation__c > efsList;
    }
    public class EfListResponse {
        @AuraEnabled public List < EntiteFacturation__c > efsList;
    }
    public class AdminActionResponse {
        @AuraEnabled public String caseStatus;
    }

    private static User getCurrentUserWithContact() {
        return [SELECT Id, ContactId, Email, MobilePhone FROM User WHERE Id =: UserInfo.getUserId()];
    }

    @AuraEnabled(cacheable = true)
    public static InitResponse getInit(String caseId) {
        InitResponse resp = new InitResponse();
        if (String.isBlank(caseId)) return resp;
        try {
            Case c = [SELECT Id, CaseNumber, Status FROM Case WHERE Id =: caseId LIMIT 1];
            BackofficeInfo b = new BackofficeInfo();
            b.CaseNumber = c.CaseNumber;
            b.Status = c.Status;
            resp.backoffice = b;
            return resp;
        } catch (Exception ex) {
            System.debug(LoggingLevel.ERROR, 'INIT-001 ' + ex.getMessage());
            return new InitResponse();
        }
    }

    @AuraEnabled
    public static SearchResponse searchEF(String referenceClient, String identifiant, String codePostal) {
        try {
            if (String.isBlank(referenceClient) || String.isBlank(identifiant) || String.isBlank(codePostal)) {
                throw new AuraHandledException(System.Label.ppro_CM_Error_Generic.replace('{0}', 'SRCH-400'));
            }
            referenceClient = referenceClient.trim();
            referenceClient = referenceClient.substring(referenceClient.lastIndexOf('-') + 1);
            identifiant = identifiant.trim();
            codePostal = codePostal.trim();
            system.debug('SRCH-100 Recherche EF avec : |' + referenceClient + '|' + identifiant + '|' + codePostal);
            List < EntiteFacturation__c > efList = [
                SELECT Id, Name, ODYCompteID__c, ODYActeurID__c, CodePostal__c, CompteClient__c, AdresseEntiteFacturation__c
                FROM EntiteFacturation__c
                WHERE ODYActeurID__c =: identifiant AND CodePostal__c =: codePostal AND ODYCompteID__c =: referenceClient
                LIMIT 1
            ];
            System.debug('SRCH-200 EF trouvée : ' + (efList.isEmpty() ? 'Aucune' : efList[0].Name));
            SearchResponse res = new SearchResponse();
            if (efList.isEmpty()) return res;
            EntiteFacturation__c ef1 = efList[0];
            res.ef1 = ef1;
            if (ef1.CompteClient__c != null) {
                res.efsList = [
                    SELECT Id, Name, ODYCompteID__c, ODYActeurID__c, CodePostal__c, CompteClient__c
                    FROM EntiteFacturation__c WHERE CompteClient__c =: ef1.CompteClient__c ORDER BY Name
                ];
            } else {
                res.efsList = new List < EntiteFacturation__c > ();
            }
            return res;
        } catch (AuraHandledException ahe) {
            throw ahe;
        } catch (Exception ex) {
            System.debug(LoggingLevel.ERROR, 'SRCH-500 ' + ex.getMessage());
            throw new AuraHandledException(System.Label.ppro_CM_Error_Generic.replace('{0}', 'SRCH-500'));
        }
    }

    @AuraEnabled
    public static EfListResponse detachOnEF(Id efId) {
        try {
            if (efId == null) throw new AuraHandledException(System.Label.ppro_CM_Error_Generic.replace('{0}', 'DET-400'));
            User u = getCurrentUserWithContact();
            if (u.ContactId == null) throw new AuraHandledException(System.Label.ppro_CM_Error_NoContact);
            EntiteFacturation__c ef = [SELECT Id, CompteClient__c FROM EntiteFacturation__c WHERE Id =: efId LIMIT 1];
            if (ef.CompteClient__c == null) throw new AuraHandledException(System.Label.ppro_CM_Error_NoAccountEF);
            List < AccountContactRelation > rels = [SELECT Id FROM AccountContactRelation WHERE AccountId =: ef.CompteClient__c AND ContactId =: u.ContactId];
            if (!rels.isEmpty()) delete rels;
            return buildEfListResponse(ef.CompteClient__c);
        } catch (AuraHandledException ahe) {
            throw ahe;
        } catch (DmlException dml) {
            System.debug(LoggingLevel.ERROR, 'DET-501 ' + dml.getMessage());
            throw new AuraHandledException(System.Label.ppro_CM_Error_Generic.replace('{0}', 'DET-501'));
        } catch (Exception ex) {
            System.debug(LoggingLevel.ERROR, 'DET-500 ' + ex.getMessage());
            throw new AuraHandledException(System.Label.ppro_CM_Error_Generic.replace('{0}', 'DET-500'));
        }
    }

    @AuraEnabled
    public static EfListResponse attachMonoOnEF(Id efId) {
        try {
            if (efId == null) throw new AuraHandledException(System.Label.ppro_CM_Error_Generic.replace('{0}', 'ATT-400'));
            User u = getCurrentUserWithContact();
            if (u.ContactId == null) throw new AuraHandledException(System.Label.ppro_CM_Error_NoContact);
            EntiteFacturation__c ef = [SELECT Id, CompteClient__c FROM EntiteFacturation__c WHERE Id =: efId LIMIT 1];
            if (ef.CompteClient__c == null) throw new AuraHandledException(System.Label.ppro_CM_Error_NoAccountEF);
            List < AccountContactRelation > existing = [SELECT Id, IsActive FROM AccountContactRelation WHERE AccountId =: ef.CompteClient__c AND ContactId =: u.ContactId LIMIT 1];
            if (existing.isEmpty()) {
                insert new AccountContactRelation(AccountId = ef.CompteClient__c, ContactId = u.ContactId, IsActive = true);
            } else {
                AccountContactRelation acr = existing[0];
                if (!acr.IsActive) {
                    acr.IsActive = true;
                    update acr;
                }
            }
            return buildEfListResponse(ef.CompteClient__c);
        } catch (AuraHandledException ahe) {
            throw ahe;
        } catch (DmlException dml) {
            System.debug(LoggingLevel.ERROR, 'ATT-501 ' + dml.getMessage());
            throw new AuraHandledException(System.Label.ppro_CM_Error_Generic.replace('{0}', 'ATT-501'));
        } catch (Exception ex) {
            System.debug(LoggingLevel.ERROR, 'ATT-500 ' + ex.getMessage());
            throw new AuraHandledException(System.Label.ppro_CM_Error_Generic.replace('{0}', 'ATT-500'));
        }
    }

    @AuraEnabled
    public static void requestAttachMulti(Id efId, String identifiant, String referenceClient) {
        try {
            if (efId == null) throw new AuraHandledException(System.Label.ppro_CM_Error_Generic.replace('{0}', 'REQ-400'));
            User u = getCurrentUserWithContact();
            if (u.ContactId == null) throw new AuraHandledException(System.Label.ppro_CM_Error_NoContact);
            EntiteFacturation__c ef = [SELECT Id, CompteClient__c, AdresseEntiteFacturation__c FROM EntiteFacturation__c WHERE Id =: efId LIMIT 1];
            if (ef.CompteClient__c == null) throw new AuraHandledException(System.Label.ppro_CM_Error_NoAccountEF);
            List < AccountContactRelation > acrs = [SELECT Id, ContactId, AccountId, Contact.PPRO_Administrateur_portail__c FROM AccountContactRelation WHERE AccountId =: ef.CompteClient__c];
            Set < Id > adminContactIds = new Set < Id > ();
            for (AccountContactRelation a: acrs) {
                if (a.Contact != null && a.Contact.PPRO_Administrateur_portail__c == true) adminContactIds.add(a.ContactId);
            }
            Id ownerUserId;
            if (!adminContactIds.isEmpty()) {
                List < User > adminUsers = [SELECT Id, ContactId FROM User WHERE ContactId IN: adminContactIds LIMIT 1];
                if (!adminUsers.isEmpty()) ownerUserId = adminUsers[0].Id;
            }
            Id typeDemandeId = null;
            try {
                typeDemandeId = [SELECT Id FROM TypeDemande__c WHERE Name = 'PPRO - Rattachement de contrat'
                    LIMIT 1
                ].Id;
            } catch (Exception e) {
                System.debug(LoggingLevel.WARN, 'REQ-201 TypeDemande non trouvé');
            }
            Id caseRtId = null;
            try {
                caseRtId = [SELECT Id FROM RecordType WHERE SObjectType = 'Case'
                    AND DeveloperName = 'PPRO_Case'
                    LIMIT 1
                ].Id;
            } catch (Exception e) {
                System.debug(LoggingLevel.WARN, 'REQ-202 RT Case PPRO_Case non trouvé');
            }
            Case c = new Case();
            c.AccountId = ef.CompteClient__c;
            c.ContactId = u.ContactId;
            if (caseRtId != null) c.RecordTypeId = caseRtId;
            if (typeDemandeId != null) c.TypologieDemande__c = typeDemandeId;
            c.Status = 'Nouvelle';
            c.CommentaireInterne__c = 'Identifiant/ODY Acteur ID : ' + identifiant + ' | Référence client/ODY Compte ID : ' + referenceClient;
            c.PPRO_Adresse__c = ef.AdresseEntiteFacturation__c;
            c.Origin = '📟 TSME PRO';
            c.SuppliedEmail = getSafe(u.Email);
            c.SuppliedPhone = getSafe(u.MobilePhone);
            if (ownerUserId != null) c.OwnerId = ownerUserId;
            insert c;
        } catch (AuraHandledException ahe) {
            throw ahe;
        } catch (DmlException dml) {
            System.debug(LoggingLevel.ERROR, 'REQ-501 ' + dml.getMessage());
            throw new AuraHandledException(System.Label.ppro_CM_Error_Generic.replace('{0}', 'REQ-501'));
        } catch (Exception ex) {
            System.debug(LoggingLevel.ERROR, 'REQ-500 ' + ex.getMessage());
            throw new AuraHandledException(System.Label.ppro_CM_Error_Generic.replace('{0}', 'REQ-500'));
        }
    }

    @AuraEnabled
    public static AdminActionResponse adminAction(String action, Id caseId) {
        try {
            if (String.isBlank(action) || caseId == null) throw new AuraHandledException(System.Label.ppro_CM_Error_Generic.replace('{0}', 'ADM-400'));
            action = action.trim().toUpperCase();
            if (action != 'ACCEPTER' && action != 'REFUSER') throw new AuraHandledException(System.Label.ppro_CM_Error_Generic.replace('{0}', 'ADM-401'));
            Case c = [SELECT Id, AccountId, ContactId, Status FROM Case WHERE Id =: caseId LIMIT 1];
            if (action == 'ACCEPTER') {
                if (c.AccountId == null || c.ContactId == null) throw new AuraHandledException(System.Label.ppro_CM_Error_Generic.replace('{0}', 'ADM-402'));
                List < AccountContactRelation > existing = [SELECT Id FROM AccountContactRelation WHERE AccountId =: c.AccountId AND ContactId =: c.ContactId LIMIT 1];
                if (existing.isEmpty()) insert new AccountContactRelation(AccountId = c.AccountId, ContactId = c.ContactId, IsActive = true);
                c.Status = 'Validée';
                update c;
            } else {
                c.Status = 'Refusée';
                update c;
            }
            AdminActionResponse resp = new AdminActionResponse();
            resp.caseStatus = c.Status;
            return resp;
        } catch (AuraHandledException ahe) {
            throw ahe;
        } catch (DmlException dml) {
            System.debug(LoggingLevel.ERROR, 'ADM-501 ' + dml.getMessage());
            throw new AuraHandledException(System.Label.ppro_CM_Error_Generic.replace('{0}', 'ADM-501'));
        } catch (Exception ex) {
            System.debug(LoggingLevel.ERROR, 'ADM-500 ' + ex.getMessage());
            throw new AuraHandledException(System.Label.ppro_CM_Error_Generic.replace('{0}', 'ADM-500'));
        }
    }

    private static EfListResponse buildEfListResponse(Id accountId) {
        EfListResponse resp = new EfListResponse();
        if (accountId == null) {
            resp.efsList = new List < EntiteFacturation__c > ();
            return resp;
        }
        resp.efsList = [SELECT Id, Name, ODYCompteID__c, ODYActeurID__c, CodePostal__c, CompteClient__c FROM EntiteFacturation__c WHERE CompteClient__c =: accountId ORDER BY Name];
        return resp;
    }

    private static String getSafe(String s) {
        return (s == null) ? null : s.left(80);
    }
}