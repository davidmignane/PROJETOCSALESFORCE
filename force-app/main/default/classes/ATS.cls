/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 02-07-2025
 * @last modified by  : David Mignane Diop
**/
public with sharing class ATS {
    @AuraEnabled    @InvocableVariable
    public  String idRap ; 
    @AuraEnabled    @InvocableVariable
    public  String idDossier ; 
    @AuraEnabled    @InvocableVariable
    public  String idPds; 
    @AuraEnabled    @InvocableVariable
    public  String typeAt; 
    @AuraEnabled    @InvocableVariable
    public  String codeHexavia; 
    @AuraEnabled    @InvocableVariable
    public  String dateHeurePrevisionnelleAt; 
    @AuraEnabled    @InvocableVariable
    public  String dateHeureFinRdzVs;
    @AuraEnabled    @InvocableVariable
    public  String dateHeureDebutRdzVs;
    @AuraEnabled    @InvocableVariable
    public  String codeInsee;
    @AuraEnabled    @InvocableVariable
    public  String idRdzVs;
    @AuraEnabled    @InvocableVariable
    public  String idAt;
    @AuraEnabled    @InvocableVariable
    public  String urlAts;

    public ATS(
        String idRap,
        String idPds,
        String typeAt,
        String codeHexavia,
        String dateHeurePrevisionnelleAt,
        String dateHeureFinRdzVs,
        String dateHeureDebutRdzVs,
        String codeInsee,
        String idRdzVs,
        String idAt,
        String urlAts,
        String idDossier
    ) {
        this.idRap = idRap ; 
        this.idPds = idPds ;
        this.typeAt = typeAt;
        this.codeHexavia = codeHexavia;
        this.dateHeurePrevisionnelleAt = dateHeurePrevisionnelleAt;
        this.dateHeureFinRdzVs = dateHeureFinRdzVs;
        this.dateHeureDebutRdzVs = dateHeureDebutRdzVs;
        this.codeInsee = codeInsee;
        this.idRdzVs = idRdzVs;
        this.idAt = idAt;
        this.urlAts = urlAts;
        this.idDossier = idDossier;
    }
    public ATS(){}
}