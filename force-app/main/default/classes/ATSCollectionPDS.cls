/**
 * @description       : 
 * @author            : David Mignane Diop
 * @group             : 
 * @last modified on  : 05-17-2023
 * @last modified by  : David Mignane Diop
**/
public with sharing class ATSCollectionPDS {
    @AuraEnabled    @InvocableVariable
    public  String typeAT ; 
    @AuraEnabled    @InvocableVariable
    public  String horodateCreationAT; 
    @AuraEnabled    @InvocableVariable
    public  String consigne; 
    @AuraEnabled    @InvocableVariable
    public  String horodateRDVfin; 
    @AuraEnabled    @InvocableVariable
    public  String ATrequalifiee; 
    @AuraEnabled    @InvocableVariable
    public  String horodateRealisation;
    @AuraEnabled    @InvocableVariable
    public  String horodateRDVdebut;
    @AuraEnabled    @InvocableVariable
    public  String urlG2;
    @AuraEnabled    @InvocableVariable
    public  String etatAT;
    @AuraEnabled    @InvocableVariable
    public  String typeAction;
    @AuraEnabled    @InvocableVariable
    public  String commentaire;
    @AuraEnabled    @InvocableVariable
    public  String idAT;
    @AuraEnabled    @InvocableVariable
    public  String urlAts;
    @AuraEnabled    @InvocableVariable
    public  String idPds;
    @AuraEnabled    @InvocableVariable
    public  Boolean atEncours ; 
    @AuraEnabled    @InvocableVariable
    public  Boolean rdvEnCours ;

    public ATSCollectionPDS(
        String typeAT,
        String horodateCreationAT,
        String consigne,
        String horodateRDVfin,
        String ATrequalifiee,
        String horodateRealisation,
        String horodateRDVdebut,
        String urlG2,
        String etatAT,
        String typeAction,
        String commentaire,
        String idAT,
        String urlAts,
        String idPds,
        Boolean atEncours,
        Boolean rdvEnCours

    ) {
        this.typeAT = typeAT ; 
        this.horodateCreationAT = horodateCreationAT ;
        this.consigne = consigne;
        this.horodateRDVfin = horodateRDVfin;
        this.ATrequalifiee = ATrequalifiee;
        this.horodateRealisation = horodateRealisation;
        this.horodateRDVdebut = horodateRDVdebut;
        this.urlG2 = urlG2;
        this.etatAT = etatAT;
        this.typeAction = typeAction;
        this.commentaire = commentaire;
        this.idAT = idAT;
        this.urlAts = urlAts;
        this.idPds = idPds;
        this.rdvEnCours = false;
        this.atEncours = false;

    }
    public ATSCollectionPDS(){}
}