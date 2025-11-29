/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 01-20-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
public class createDemandeDiagass {
    
    // @InvocableVariable
    // public Case Input_Demande ;
    
    @InvocableMethod()
    public static void getinputsValue (List<String> inputs){
        System.debug('inputsinputsinputsinputs'+inputs);
        
        callCreateDossierDiagassFlow(inputs);
    }
    
    @future  
    public static void callCreateDossierDiagassFlow(List<String> cases) {
        List<Case> demandes = [select id, 
                               Account.ODY_Acteur_ID__c, 
                               CommentaireInterne__c, 
                               Contact.Account.Id, Contact.Email, Contact.FirstName, Contact.Phone, Contact.LastName, 
                               Contact.Name, Contact.TelephoneEtranger__c, Contact.Salutation, 
                               CodeTypeInterventionG2__c, CreatedDate, 
                               DateDebutPeriodeTarifaire__c, DateActualisationTarifaire__c, Description, 
                               EntiteDeFacturationDemande__r.ODYActeurID__c, EntiteDeFacturationDemande__r.ODYCompteID__c, 
                               LibelleCertificat__c, LogementAlimenteEnEau__c, Nature__c, 
                               ODYActeurID__c, ODYCompteID__c, ODYDossierID__c, ODYSiteID__c, 
                               PrixHTCertificat__c, PrixTTCCertificat__c, Site__c, 
                               Site__r.AdresseComplement__c, Site__r.AdresseComplement2__c, Site__r.AdresseComplement3__c, Site__r.AdresseComplement4__c, 
                               Site__r.CodeAdresseRAP__c, Site__r.CodeInsee__c, Site__r.CodePostal__c, Site__r.EtageAppartement__c, Site__r.JardinPiscine__c, 
                               Site__r.MatriculeVoieHexavia__c, Site__r.Name, Site__r.NombrePiecesEau__c, Site__r.NomVoie__c, Site__r.NumVoie__c, 
                               Site__r.ODYSiteID__c, Site__r.Pays__c, Site__r.SurfaceLogement__c, Site__r.TypeSite__c, Site__r.Ville__c,
                               Soustype__c, ssType__c, Type, TypeDemandeur__c,
                               TypologieDemande__r.Type__c, TypologieDemande__r.SousType__c, TypologieDemande__r.SsType__c
                               FROM Case 
                               WHERE id in :cases];
        
        Map<String, Case> params = new Map<String, Case>();
        for(Case demande : demandes){
            params.put('Input_Demande', demande);
            System.debug('Params'+params);
            Flow.Interview.CUST_ALF020_Demande_SynchroEFSite demandeSynchro = new Flow.Interview.CUST_ALF020_Demande_SynchroEFSite(params);
            demandeSynchro.start();
        }
        
        // Obtain the results
        //   String returnValue = (String) demandeSynchro.getVariableValue('idRecord');
        //   System.debug('Flow returned ' + returnValue);
    } 
}