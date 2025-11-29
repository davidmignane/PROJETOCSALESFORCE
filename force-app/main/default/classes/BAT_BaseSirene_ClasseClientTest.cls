@isTest
public class BAT_BaseSirene_ClasseClientTest {
    private static final String USERNAME = 'suezrcdadminuser@suez.com.env';
    

    @TestSetup
    static void makeData(){
         User execUser = ILI_Cls001_Factoty_TST.createUser ('System Administrator', new Map<String, Object>{'userName'=>USERNAME});
      
        insert execUser;
        PermissionSet ps = new PermissionSet();
        String[] permissionBypass = new String[]{
            'PS_Demande_Bypass_VR','PS_EF_ByPass_VR','PS_Interlocuteur_Bypass_VR',
            'PS_Compte_Bypass_VR','PS_Flow_Compte','PS_Flow_Demande','PS_Global_FullAccess',
            'PS_Flow_EF','PS_Flow_Interlocuteur','PS_InterlocuteurPrincipal_ByPass_Flow'};
        PermissionSetAssignment[] permissionSets = ILI_Cls001_Factoty_TST.getPermissionSetAssignement(execUser.Id,permissionBypass);
        insert permissionSets;
        System.runAs(execUser){
            Account compte = TestDataFactory.getAccountEntrepriseCollective();
            compte.Statut_SIRET__c='Siretisé';
            compte.VerificationSiretisation__c='oui';
            compte.ClasseClient__c='PRO';
            compte.Copropriete__c=false;
            insert compte;
           

            SObject[ ] records = new SObject[]{};
            system.debug('###Opportunity_TRG_TST:testSetup::nb requetes soql executees: 2 ' + system.Limits.getQueries());
            Transcodification__c[] transco = new Transcodification__c[]{
            new Transcodification__c(input1__c='IND', output4__c='TRUE', Type__c='creationDossier'),
            new Transcodification__c(input1__c='PRE',input2__c='Assainissement',input3__c='Enquête conformité',output2__c='PRE ASS COL',output4__c='TRUE', Type__c='creationDossier'),
            new Transcodification__c(input1__c='7365',output4__c='TRUE',output1__c='Syndicat inter hospitalier',output2__c='Public - Collectivité', Type__c='CatJuridiquePublicPrive'),
            new Transcodification__c(input1__c='20250',input2__c='7365',output4__c='TRUE',output1__c='Syndicat inter hospitalier', Type__c='NafPmSegmentationGc'),
            new Transcodification__c(input1__c='20250',input2__c='7365',output4__c='TRUE',output1__c='Syndicat inter hospitalier', Type__c='ClasseClientNafCatJuridique'),
            new Transcodification__c(input1__c='Propriétaire',input2__c='7365',output4__c='TRUE',output1__c='Syndicat inter hospitalier', Type__c='StatutOccupantEF')};
      
            records.addAll(transco);
            insert records;
        }
    }

    @isTest
    static void testBatch() {
          User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];
         System.runAs(userTest){
            Test.startTest();
                String  dateDebut= Datetime.newInstance(2008, 12, 1).format('yyyy-MM-dd');
                String dateFin = Datetime.now().addYears(1).format('yyyy-MM-dd');
                String responseBody='{"header":{},"etablissements":[{"score":0,"siren":"string","nic":"string","siret":"string","statutDiffusionEtablissement":"string","dateCreationEtablissement":"2022-10-03",\n'+
                '"trancheEffectifsEtablissement":"string","anneeEffectifsEtablissement":"string","activitePrincipaleRegistreMetiersEtablissement":"string", "dateDernierTraitementEtablissement":"string", "etablissementSiege":true, "nombrePeriodesEtablissement":0,\n'+
                '"uniteLegale":{"statutDiffusionUniteLegale":"string","unitePurgeeUniteLegale":true,"dateCreationUniteLegale":"string","sigleUniteLegale":"string","sexeUniteLegale":"M","prenom1UniteLegale":"string", "prenom2UniteLegale":"string",\n'+
                '"prenom3UniteLegale":"string", "prenom4UniteLegale":"string","prenomUsuelUniteLegale":"string","pseudonymeUniteLegale":"string","identifiantAssociationUniteLegale":"string", "trancheEffectifsUniteLegale":"string","anneeEffectifsUniteLegale":"string",\n'+
                '"dateDernierTraitementUniteLegale":"string", "nombrePeriodesUniteLegale":0, "categorieEntreprise":"PME", "anneeCategorieEntreprise":"string", "etatAdministratifUniteLegale":"A", "nomUniteLegale":"string","denominationUniteLegale":"string",\n'+
                '"denominationUsuelle1UniteLegale":"string","denominationUsuelle2UniteLegale":"string","denominationUsuelle3UniteLegale":"string","activitePrincipaleUniteLegale":"string","categorieJuridiqueUniteLegale":"7365","nicSiegeUniteLegale":"string",  "nomenclatureActivitePrincipaleUniteLegale":"NAP",\n'+
                '"nomUsageUniteLegale":"string","economieSocialeSolidaireUniteLegale":"string","caractereEmployeurUniteLegale":"O"}, "adresseEtablissement":{"complementAdresseEtablissement":"string","numeroVoieEtablissement":"string", "indiceRepetitionEtablissement":"string","typeVoieEtablissement":"string","libelleVoieEtablissement":"string",\n'+
                ' "codePostalEtablissement":"string", "libelleCommuneEtablissement":"string", "libelleCommuneEtrangerEtablissement":"string","distributionSpecialeEtablissement":"string","codeCommuneEtablissement":"string","codeCedexEtablissement":"string",\n'+
                '"libelleCedexEtablissement":"string","codePaysEtrangerEtablissement":"string","libellePaysEtrangerEtablissement":"string"},"periodesEtablissement":[{"dateFin":"'+dateFin+'","dateDebut":"'+dateDebut+'","etatAdministratifEtablissement":"string","changementEtatAdministratifEtablissement":true,"enseigne1Etablissement":"string",\n'+
                '"enseigne2Etablissement":"string","enseigne3Etablissement":"string","changementEnseigneEtablissement":true,"denominationUsuelleEtablissement":"string","changementDenominationUsuelleEtablissement":true,"activitePrincipaleEtablissement":"202.50","nomenclatureActivitePrincipaleEtablissement":"NAP","changementActivitePrincipaleEtablissement":true,\n'+
                '"caractereEmployeurEtablissement":"string","changementCaractereEmployeurEtablissement":true }]}],"facettes":[]}';
                SendAckMock mck = new SendAckMock(200, '0K', responseBody);
                Test.setMock(HttpCalloutMock.class, mck);
                BAT_BaseSirene_ClasseClient batch = new BAT_BaseSirene_ClasseClient();
                Database.executeBatch(batch, 1);
            Test.stopTest();
            Account compte =[SELECT Categorie_juridique__c FROM Account  WHERE Name='MAC, BOUFFE'];
            System.Assert.areEqual('Syndicat inter hospitalier', compte.Categorie_juridique__c);
         }
       
    }

     @isTest
    static void testBatchKO() {
          User userTest = [SELECT LastName,FirstName FROM User WHERE UserName=:USERNAME][0];
         System.runAs(userTest){
            Test.startTest();
                String  dateDebut= Datetime.newInstance(2008, 12, 1).format('yyyy-MM-dd');
                String dateFin = Datetime.now().addYears(1).format('yyyy-MM-dd');
                String responseBody='{"header":{},"etablissements":[{"score":0,"siren":"string","nic":"string","siret":"string","statutDiffusionEtablissement":"string","dateCreationEtablissement":"2022-10-03",\n'+
                '"trancheEffectifsEtablissement":"string","anneeEffectifsEtablissement":"string","activitePrincipaleRegistreMetiersEtablissement":"string", "dateDernierTraitementEtablissement":"string", "etablissementSiege":true, "nombrePeriodesEtablissement":0,\n'+
                '"uniteLegale":{"statutDiffusionUniteLegale":"string","unitePurgeeUniteLegale":true,"dateCreationUniteLegale":"string","sigleUniteLegale":"string","sexeUniteLegale":"M","prenom1UniteLegale":"string", "prenom2UniteLegale":"string",\n'+
                '"prenom3UniteLegale":"string", "prenom4UniteLegale":"string","prenomUsuelUniteLegale":"string","pseudonymeUniteLegale":"string","identifiantAssociationUniteLegale":"string", "trancheEffectifsUniteLegale":"string","anneeEffectifsUniteLegale":"string",\n'+
                '"dateDernierTraitementUniteLegale":"string", "nombrePeriodesUniteLegale":0, "categorieEntreprise":"PME", "anneeCategorieEntreprise":"string", "etatAdministratifUniteLegale":"A", "nomUniteLegale":"string","denominationUniteLegale":"string",\n'+
                '"denominationUsuelle1UniteLegale":"string","denominationUsuelle2UniteLegale":"string","denominationUsuelle3UniteLegale":"string","activitePrincipaleUniteLegale":"string","categorieJuridiqueUniteLegale":"7365","nicSiegeUniteLegale":"string",  "nomenclatureActivitePrincipaleUniteLegale":"NAP",\n'+
                '"nomUsageUniteLegale":"string","economieSocialeSolidaireUniteLegale":"string","caractereEmployeurUniteLegale":"O"}, "adresseEtablissement":{"complementAdresseEtablissement":"string","numeroVoieEtablissement":"string", "indiceRepetitionEtablissement":"string","typeVoieEtablissement":"string","libelleVoieEtablissement":"string",\n'+
                ' "codePostalEtablissement":"string", "libelleCommuneEtablissement":"string", "libelleCommuneEtrangerEtablissement":"string","distributionSpecialeEtablissement":"string","codeCommuneEtablissement":"string","codeCedexEtablissement":"string",\n'+
                '"libelleCedexEtablissement":"string","codePaysEtrangerEtablissement":"string","libellePaysEtrangerEtablissement":"string"},"periodesEtablissement":[{"dateFin":"'+dateFin+'","dateDebut":"'+dateDebut+'","etatAdministratifEtablissement":"string","changementEtatAdministratifEtablissement":true,"enseigne1Etablissement":"string",\n'+
                '"enseigne2Etablissement":"string","enseigne3Etablissement":"string","changementEnseigneEtablissement":true,"denominationUsuelleEtablissement":"string","changementDenominationUsuelleEtablissement":true,"activitePrincipaleEtablissement":"202.50","nomenclatureActivitePrincipaleEtablissement":"NAP","changementActivitePrincipaleEtablissement":true,\n'+
                '"caractereEmployeurEtablissement":"string","changementCaractereEmployeurEtablissement":true }]}],"facettes":[]}';
                SendAckMock mck = new SendAckMock(429, '0K', responseBody);
                Test.setMock(HttpCalloutMock.class, mck);
                BAT_BaseSirene_ClasseClient batch = new BAT_BaseSirene_ClasseClient();
                Database.executeBatch(batch, 1);
            Test.stopTest();
            Account compte =[SELECT Categorie_juridique__c FROM Account  WHERE Name='MAC, BOUFFE'];
         }
       
    }
}