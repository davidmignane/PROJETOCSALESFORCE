/**
 * @description       : 
 * @author            : David DIOP
 * @group             : 
 * @last modified on  : 10-06-2025
 * @last modified by  : David DIOP
 * 07/06/2024 - ATA - ActeurInterface
 * 10/06/2024 - DD - 362020 - Vérification codePays transco 
 * 11/06/2024 - DD - 362698 - Ajout controle sur nom et prenom selon de type d'EFs
 * 01/07/2024 - ATA - 363808- Arrêt du batch en cours si le précédent n'est pas terminé
 * 02/07/2024 - DD - 363808 - champ descrNec obligatoire si NonEligibité 
 * 05/07/2024 - ATA - 363945 - Ajout de la firstSyncDate si 1ere synchro KO
 * 08/07/2024 - ADI - 361403 - Synchronisation Iliade <> Odyssée: flag Entreprise Nationale
 * 18/07/2024 - DD - 364494 -  caractère "null" + espace manquant regroupant n° et nom de voie
 * 24/09/2024 - ATA - 366117 - Arrêt du batch si un autre tourne
 * 31/10/2024 - DD - 367677 - Retravailler le flow de synchro EF Ajout message synchro
 * 31/01/2025 - DD - Mutualiser  BAT_PropagationEF et MajClientModPerson
 * 18/02/2025 - ATA - 367679 : Harmonisation des WSL
 * DD -  03/10/2025 - 383490 - Eviter la perte de classe de recouvrement lors des modifications ILIADE vers Odyssée
**/
public with sharing class BAT_PropagationEF implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    
    public static final String DATEFORMAT = 'yyyy-MM-dd\'T\'HH:mm:ss.SSS\'Z\'';
    
    public BAT_PropagationEF() {
    }
    
    public Database.querylocator start(Database.BatchableContext bc){
        
        System.debug('##### START #####');
        
        // Check whether there's already a similar batch running 
        List<AsyncApexJob> processingJobList = [SELECT Id
                                                FROM AsyncApexJob 
                                                WHERE Status = 'Processing' 
                                                AND ApexClass.Name = 'BAT_PropagationEF' 
                                                AND JobType = 'BatchApex'];
        if(processingJobList.size() > 0){
            return Database.getQueryLocator('SELECT id FROM EntiteFacturation__c LIMIT 0');
        }
        
        List<SYNC_MDT001_ParametrageSynchro__mdt> metas = [SELECT QualifiedApiName,Valeur__c 
                                                           FROM SYNC_MDT001_ParametrageSynchro__mdt 
                                                           WHERE QualifiedApiName  = 'maxdelaiMajClient'];
        Integer maxdelaiMajClient = 3;
        for (SYNC_MDT001_ParametrageSynchro__mdt meta : metas) {
            maxdelaiMajClient = Integer.valueOf(meta.Valeur__c);
        }
        
        String query = 'SELECT ClasseClient__c, TECH_SynchroStatus__c,TECH_SynchroErreur__c,Titulaire1Nom__c,Titulaire2Nom__c,' + 
            'Titulaire3Nom__c,Titulaire4Nom__c,TypePortail__c,Ville__c,AdresseEmailFactureOriginalePDF__c,TECH_SynchroTelBureau__c,' + 
            'TECH_SynchroTelFixe__c,TECH_SynchroTelPortable__c,Civilite__c,ClientGrandCompte__c,LastModifiedDate,ActeurEntreprise__c,' + 
            'AdresseComplement__c,AdresseComplement2__c,AdresseComplement3__c,AdresseComplement4__c,AdresseMailCommunicationFacture__c, TECH_TelBureau__c,TECH_TelFixe__c,' + 
            'TECH_TelPortable__c,TelBureau__c,TelFixe__c,TelPortable__c,ODYCompteID__c,Pays__c,Pointbalance__c,' + 
            'SIRET__c,NomVoie__c,NonEligibleALaCoupure__c,NumeroVoie__c,ODYActeurID__c,ODYCodemessage__c,InscritWeb__c,INSEE__c,Mail__c,' + 
            'MatriculeVoieHexavia__c,ModeContactPriviligie__c,Name,Emailduplicata1PDF__c,Emailduplicata2PDF__c,EmailPJPDF__c,' + 
            'EntrepriseNationale__c,CodeAdresseRAP__c,CodeNAF__c,CodePostal__c,CompteClient__c,CritereEnvoiCompteClient__c,ILI_TECH_IsChangedClasseClient__c,' + 
            'AdresseEntiteFacturation__c,Statut_de_l_occupant__c,NumeroEngagement__c,NomService__c,CodeService__c,SiretPaiementCPP__c,CodeInterne1__c,CodeInterne2__c,'+ 
            'ReferenceAcheteur__c,ReferenceProjet__c,ReferenceContrat__c,TypeContrat__c,ReferenceBonCommande__c,NumeroOrdreVente__c,ReferenceAppelOffre__c,'+
            'IdentifiantObjetFacture__c,ReferenceComptable__c,Pays_de_l_acteur__c,CodeRoutagDeAcheteur__c,IdentifiantAdressage__c,TypeEnvoiDFF__c,PresenceDansAnnuairePPF__c,'+
            'MailingEinvoicing__c,IdFiscal__c,SegmentClient__c,EnCoursImmatriculation__c,CompteAdresseA__r.ODY_Acteur_ID__c,ComptePayeur__r.ODY_Acteur_ID__c,EntrepriseSansSIRET__c,TVAIntracommunautaire__c,ODYActeurAdresseAID__c,ODYActeurPayeurID__c '+
            ' FROM EntiteFacturation__c ';
        query += Test.isRunningTest() ? 
            '' : ' WHERE TECH_SynchroStatus__c =\'A synchroniser\' OR (TECH_SynchroStatus__c = \'KO\' AND FirstSyncDate__c = LAST_N_DAYS:' +
                maxdelaiMajClient +') ORDER BY TECH_SynchroStatus__c';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<EntiteFacturation__c> entities){
        
        System.debug('entities'+entities);
        System.debug('##### EXECUTE #####');
        Map<String, String>  tvaList = new Map<String, String>();
        Map<String, Map<String, Object>> mapMapMap = MajClientModPerson.propagationEF(entities,tvaList,true);
        Map<String, Map<String, String>> inputMap = (Map<String, Map<String, String>>)mapMapMap.get('input');
        Map<String, String> errorMap = (Map<String, String>)mapMapMap.get('error');
        
        if(!Test.isRunningTest()){
            BAT_MajModPerso2.createProspectCallout(inputMap, errorMap);
        }
    }

    public void finish(Database.BatchableContext bc){
        System.debug('##### BATCH DONE EXECUTING #####');
    }
}