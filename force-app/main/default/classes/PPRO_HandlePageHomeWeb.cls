/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 09-18-2025
 * @last modified by  : David mignane DIOP 
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   09-18-2025   david.diop.ext@suez.com   Initial Version
**/
public with sharing class PPRO_HandlePageHomeWeb {
@AuraEnabled(cacheable=true)
    public static List<PPRO_MDT003_CompanyBrands__mdt> getBrandList() {
        return   [SELECT Id,PPRO_Brand__c,PPRO_UrlBrand__c,MasterLabel,DeveloperName from PPRO_MDT003_CompanyBrands__mdt LIMIT 200];
    }
}