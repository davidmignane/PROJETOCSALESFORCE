/**
 * @description       : 
 * @author            : Amal Jridi
 * @group             : 
 * @last modified on  : 10-16-2025
 * @last modified by  : Aymen MTIR
 * @AJR -362315- Portail
 **/
// ========================================================================================================
// * Organisation   :     Portail Pro
// * File Name      :     PPRO_HandleContrats.cls
// * Description    :     Requête pour LWC contract
// * Source         :     appelé depuis LWC 
// * Date           :     11/08/2025
// * Test Class     :     PPRO_HandleContratsTest   
// * Author         :     Amal Jridi
// ========================================================================================================
public with sharing class PPRO_HandleContrats {

    @AuraEnabled(cacheable = false)
    public static Map < String, String > getContractInfos(String assetId) {
        Map < String, String > response = new Map < String, String > ();
        String EFId = null;
        try {
            if (assetId != null) {
                Asset currAsset = [SELECT Id, Name, EntiteFacturation__c, AccountId
                    FROM Asset
                    WHERE Id =: assetId
                    LIMIT 1
                ];

                EFId = currAsset.EntiteFacturation__c;
                system.debug('AYM test EFId' + EFId);

                if (EFId != null) {
                    EntiteFacturation__c currEF = [
                        SELECT Id, Name, SIRET__c, ODYCompteID__c, CompteClient__c,SiretPaiementCPP__c,
                        CodeNAF__c, AdresseComplement__c,AdresseComplement3__c,AdresseComplement2__c,
                        AdresseComplement4__c,INSEE__c , Pays__c, CodePostal__c, NomVoie__c, NumeroVoie__c, Ville__c,
                        TelPortable__c, TelFixe__c, Mail__c, TelBureau__c,TVAIntracommunautaire__c,toLabel(Pays_de_l_acteur__c)
                        FROM EntiteFacturation__c
                        WHERE Id =: EFId
                        LIMIT 1
                    ];
                    response.put('efId', currEF.Id);
                    response.put('EFName', currEF.Name);
                    response.put('odyCompteId', currEF.ODYCompteID__c);
                    response.put('pays', currEF.Pays__c);
                    response.put('codePostal', currEF.CodePostal__c);
                    response.put('nomVoie', currEF.NomVoie__c);
                    response.put('numeroVoie', currEF.NumeroVoie__c);
                    response.put('ville', currEF.Ville__c);
                    response.put('mobile', currEF.TelPortable__c);
                    response.put('otherPhone', currEF.TelBureau__c);
                    response.put('landline', currEF.TelFixe__c);
                    response.put('email', currEF.Mail__c);
                    response.put('addrComplement1', currEF.AdresseComplement__c);
                    response.put('addrComplement2', currEF.AdresseComplement2__c);
                    response.put('addrComplement3', currEF.AdresseComplement3__c);
                    response.put('addrComplement4', currEF.AdresseComplement4__c);
                    response.put('insee', currEF.INSEE__c);
                    response.put('paysActeur', currEF.Pays_de_l_acteur__c);
                    

                    if (currEF.CompteClient__c != null) {
                        Account acc = [SELECT id, SIRET__c, Name, CodeNAF__c,
                            ShippingCountry, TVAIntracommunautaire__c
                            from account
                            WHERE Id =: currEF.CompteClient__c LIMIT 1
                        ];
                        response.put('raisonSociale', acc.Name);
                    }else{
                        response.put('raisonSociale', currEF.Raison_sociale__c);
                    }
                        response.put('siretAccount', currEF.SIRET__c);
                        response.put('siretPaiement', currEF.SiretPaiementCPP__c);
                        response.put('naf', currEF.CodeNAF__c);
                        response.put('pays', currEF.Pays__c);
                        response.put('tva', currEF.TVAIntracommunautaire__c);
                    // }
                }
            }
        } catch (Exception e) {
            response.put('error', e.getMessage());
        }
        system.debug('AJR response:' + response);
        return response;
    }


    @AuraEnabled(cacheable = true)
    public static Map < String, String > getFacturationDetails(String assetId) {
        Map < String, String > response = new Map < String, String > ();
        String EFId = null;
        try {
            system.debug('AJR assetId:' + assetId);
            if (assetId != null) {
                Asset currAsset = [SELECT Id, Name, EntiteFacturation__c, AccountId
                    FROM Asset
                    WHERE Id =: assetId
                    LIMIT 1
                ];

                EFId = currAsset.EntiteFacturation__c;
                system.debug('AYM test EFId' + EFId);

                if (EFId != null) {
                    EntiteFacturation__c currEF = [
                        SELECT Id,
                        CodeRoutagDeAcheteur__c,
                        IdentifiantAdressage__c,
                        CompteAdresseA__c,
                        ComptePayeur__c,
                        SIRET__c,
                        Raison_sociale__c,
                        CompteClient__c,
                        ReferenceBonCommande__c,
                        ReferenceAcheteur__c,
                        ReferenceProjet__c,
                        ReferenceContrat__c,
                        ReferenceComptable__c,
                        Enseigne_Commerciale__c,
                        IdentifiantObjetFacture__c,
                        ReferenceAppelOffre__c,
                        NumeroOrdreVente__c,
                        TypeContrat__c
                        FROM EntiteFacturation__c
                        WHERE Id =: EFId
                        LIMIT 1
                    ];
                    //Acheteur
                    // response.put('assetId', assetId);
                    response.put('efId', currEF.Id);
                    response.put('compteAdresseA', currEF.CompteAdresseA__c);
                    // response.put('CompteClient__c', currEF.CompteClient__c);
                    // response.put('ComptePayeur__c', currEF.ComptePayeur__c);
                    response.put('codeRoutage', currEF.CodeRoutagDeAcheteur__c);
                    response.put('identifiantAdressage', currEF.IdentifiantAdressage__c);
                    response.put('referenceBonCommande', currEF.ReferenceBonCommande__c);
                    response.put('referenceAcheteur', currEF.ReferenceAcheteur__c); 
                    response.put('referenceProjet', currEF.ReferenceProjet__c); 
                    response.put('referenceContrat', currEF.ReferenceContrat__c);   
                    response.put('referenceComptable', currEF.ReferenceComptable__c);   
                    response.put('enseigneCommerciale', currEF.Enseigne_Commerciale__c);    
                    response.put('identifiantObjetFacture', currEF.IdentifiantObjetFacture__c); 
                    response.put('referenceAppelOffre', currEF.ReferenceAppelOffre__c); 
                    response.put('numeroOrdreVente', currEF.NumeroOrdreVente__c);   
                    response.put('typeContrat', currEF.TypeContrat__c);
                    system.debug(currEF);
                    system.debug('AJR test sirectAcheter' + currEF.CompteClient__c);

                    if (currEF.CompteClient__c != null) {
                        try{
                        Account accAcheteur = [SELECT id,
                            SIRET__c,
                            Raison_sociale__c
                            from account
                            WHERE Id =: currEF.CompteClient__c LIMIT 1
                        ];
                        //Agent acheteur 
                        response.put('raisonSocialeAchteur', accAcheteur.Raison_sociale__c);
                        response.put('siretAchteur', accAcheteur.SIRET__c);
                        }catch(Exception e){
                            response.put('error on account acheteur (compteclient__c)', e.getMessage()); 
                        }
                    }

                    if (currEF.CompteAdresseA__c != null) {
                        try{
                        Account acc = [SELECT id,
                            SIRET__c,
                            Raison_sociale__c,
                            Name
                            from account
                            WHERE Id =: currEF.CompteAdresseA__c LIMIT 1
                        ];
                        //Adressé à 
                        response.put('raisonSocialeAdresseA', String.isBlank(acc.Raison_sociale__c) ? acc.Name : acc.Raison_sociale__c);
                        response.put('siretAdresseA', acc.SIRET__c);

                        }catch(Exception e){
                            response.put('error on account adresse a (CompteAdresseA__c)', e.getMessage()); 
                        }

                    }
                    if (currEF.ComptePayeur__c != null) {
                        try{
                        Account accPayeur = [SELECT id,
                            SIRET__c,
                            Raison_sociale__c,
                            Name
                            from account
                            WHERE Id =: currEF.ComptePayeur__c LIMIT 1
                        ];
                        // Payeur 
                        // system.debug('AYM test siretPayeur ' + accPayeur.SIRET__c);
                        // system.debug('AYM test raisonSocialeaccPayeur ' + accPayeur.Raison_sociale__c);
                        // system.debug('AYM test name ' + accPayeur.Name);

                        response.put('raisonSocialePayeur', String.isBlank(accPayeur.Raison_sociale__c) ? accPayeur.Name : accPayeur.Raison_sociale__c);
                        response.put('siretPayeur', accPayeur.SIRET__c);
                        }catch(Exception e){
                            response.put('error on account payeur (ComptePayeur__c)', e.getMessage()); 
                        }
                    }
                }
            }
        } catch (Exception e) {
            response.put('error', e.getMessage());
            response.put('error2', e.getLineNumber() + ' - ' + e.getStackTraceString());
        }
        system.debug('AJR response:' + response);
        return response;
    }


@AuraEnabled
public static void updateEFcoordonnees(
    String assetId,
    String mobile,
    String otherPhone,
    String landline,
    String email
) {
    try {
        if (assetId == null) {
            throw new AuraHandledException('Asset Id is required.');
        }

        Asset assetRecord;
        try {
            assetRecord = [
                SELECT Id, EntiteFacturation__c
                FROM Asset
                WHERE Id = :assetId
                LIMIT 1
            ];
        } catch (QueryException qe) {
            throw new AuraHandledException('Asset not found.');
        }

        if (assetRecord.EntiteFacturation__c == null) {
            throw new AuraHandledException('This Asset has no related Entité de facturation.');
        }

        EntiteFacturation__c ef;
        try {
            ef = [
                SELECT Id, TelPortable__c, TelBureau__c, TelFixe__c, Mail__c
                FROM EntiteFacturation__c
                WHERE Id = :assetRecord.EntiteFacturation__c
                LIMIT 1
            ];
        } catch (QueryException qe) {
            throw new AuraHandledException('Related Entité de facturation not found.');
        }

        // Assign values (use as-is; blanks will overwrite, nulls will clear)
        ef.TelPortable__c = mobile;
        ef.TelBureau__c   = otherPhone;
        ef.TelFixe__c     = landline;
        ef.Mail__c        = email;

        // Update with DML error handling
        try {
            update ef;
        } catch (DmlException de) {
            // Surface a concise, user-friendly message; include the first DML error for context
            throw new AuraHandledException('Unable to update contact details: ' + de.getDmlMessage(0));
        }

    } catch (AuraHandledException ahe) {
        // Re-throw handled business errors to Lightning
        throw ahe;
    } catch (Exception e) {
        // Log and return a generic message for unexpected issues
        System.debug(LoggingLevel.ERROR, 'updateEFcoordonnees unexpected error: ' + e.getMessage());
        throw new AuraHandledException('An unexpected error occurred. Please try again later.');
    }
}

}