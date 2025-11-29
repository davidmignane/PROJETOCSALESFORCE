/**
 * @description       : 
 * @author            : David Mignane DIOP
 * @group             : 
 * @last modified on  : 03-14-2025
 * @last modified by  : David DIOP
 * @DD -362315- Date création EF à afficher dans le tableau de recherche des EF sur la demande
**/
// ========================================================================================================
// * Organisation  :  Iliade
// * File Name    :  AP13CaseLWCGetRecords.cls
// * Description  : Requête pour LWC LWC001_Case_RelatedObjetcs
// * Source    :     appelé depuis LWC LWC001_Case_RelatedObjetcs
// * Date      :  14/09/2023
// * Test Class :   XXXX
// * Author    :  Thierry LAM
// ========================================================================================================
public with sharing class AP13CaseLWCGetRecords {

    @AuraEnabled(cacheable = true)
    public static List<EntiteFacturation__c> getEFList(string AccountId, String EFId){
        
        List<EntiteFacturation__c> EFList = new List<EntiteFacturation__c>();
        //ORDER BY Name
        EFList =  [
            SELECT Id, Name, ODYCompteID__c,ODYActeurID__c,AdresseEntiteFacturation__c,Client_Prospect__c,CreatedDate
            FROM EntiteFacturation__c
            WHERE CompteClient__c =: AccountId ORDER BY Name
        ];
        return EFList;
    }

    @AuraEnabled(cacheable=true)
    public static map <string,object> getSiteList(string EFIdsList, string AccountId) {
        
        if(String.isNotBlank(EFIdsList) && String.isNotEmpty(EFIdsList)){
            
            map<string,Object> response = new map <string,object>();
            System.debug('EFIdsList'+EFIdsList);
            List<string> IdSiteLst = New List<string>();
            
            for(Asset CurAsset : [SELECT Id, EntiteFacturation__c, Site__c 
                                  FROM Asset 
                                  WHERE EntiteFacturation__c =: EFIdsList]){
                if(CurAsset.Site__c!=null ) {
                    IdSiteLst.add(CurAsset.Site__c);
                }
            }
            System.debug('IdSiteLst'+IdSiteLst);
            
            if(IdSiteLst != null){
                
                List<string> siteIdByAsset = getAssetList(EFIdsList);
                response.put('siteIdByAsset',siteIdByAsset);
                
                List<site__c> siteList = [
                    SELECT Id, Name, TypeSite__c,CompteClient__c,ODYSiteID__c,MatriculeCompteurActif__c,TypePDS__c
                    FROM Site__c
                    WHERE Id IN: IdSiteLst OR CompteClient__c =:AccountId
                    ORDER BY Name 
                ];
                
                response.put('siteList',siteList);
                return response;
                //OR CompteClient__c =:AccountId
            } else 
                return null;
        } else 
            return null;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<string> getAssetList(string EFIdsList) {
        
        List<string> IdSiteLst = New List<string>();
        for(Asset CurAsset : [SELECT Id, EntiteFacturation__c, Site__c,StatutDuServiceSouscrit__c 
                              FROM Asset 
                              WHERE EntiteFacturation__c =: EFIdsList]){
                                  
            if(CurAsset.Site__c!=null && CurAsset.StatutDuServiceSouscrit__c == 'Actif') {
                
                IdSiteLst.add(CurAsset.Site__c);
            }
        }
        System.debug('IdSiteLstdddd'+IdSiteLst);
        return IdSiteLst;
    }

    @AuraEnabled(cacheable = true)
    public static List<PDS__c> getPDSList(string SiteId){
        
        return [
            SELECT Id, Name, EmplacementCompteur__c, ODYPDSID__c, MatriculeCompteurActif__c, EtatSourcePDS__c, EtatPDS__c
            FROM PDS__c
            WHERE Site__c =: SiteId
            ORDER BY Name 
        ];    
    }
    
    @AuraEnabled(cacheable = true)
    public static List<Asset> getServiceSouscrit( string EFId, string SiteId){
        
        List<Asset>  assList =  [
            SELECT Id, Name, Marque__c, Region__c, Site_web__c, EntiteFacturation__c, Site__c , PointBalance__c, CodeBancoPrioritaire__c
            FROM Asset 
            WHERE EntiteFacturation__c =:EFId AND Site__c =:SiteId
            ORDER BY Name 
        ];    
        System.debug(assList);
        return assList;
    }
}