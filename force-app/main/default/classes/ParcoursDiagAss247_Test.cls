/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 10-29-2024
 * @last modified by  : David mignane DIOP 
 * Modifications Log
 * Ver   Date         Author                    Modification
 * 1.0   10-29-2024   david.diop.ext@suez.com   Initial Version
**/
@isTest
public with sharing class ParcoursDiagAss247_Test {
    @testSetup static void setup(){
        Account a = TestDataFactory.createAccount();
        insert a;
        
        Case c = TestDataFactory.createCase(a);
        c.Origin = 'Phone';
        c.TECH_SynchroStatus__c = 'A synchroniser';
        insert c;

    }
    @isTest static void diagAss247Set() {
        ParcoursDiagAss24_7.FlowVariables inputs  = new ParcoursDiagAss24_7.FlowVariables();
        inputs.isGet = False;
        inputs.InputEtape = 'RAP';
        inputs.statut = 'KO';
        inputs.parcours = 'DiagAss';
        inputs.Input_EF_Compte = TRUE;
        inputs.Input_IdSiteOdyConnu = TRUE;
        inputs.Input_EF_Id = '25346554';
        inputs.Input_EFODYActeur = '';
        inputs.Input_EFODYCompte = 'IND';
        inputs.Input_SiteName = 'fsfsdgsdgsg';
        inputs.InputDemande_Id = '98';
        inputs.Input_ODYSITEId_MajSite = 'test';
        inputs.output_IdCompteOdyWS007 = 'test';
        inputs.output_IdActeurOdyWS007 = 'test';
        inputs.output_IdRapOdyRAP = 'test';

        inputs.InputCodeHexavia_RAP = 'dff';
        inputs.InputCodeInseeVille_RAP = 'test';
        inputs.InputComplementNom_RAP = 'site';
        inputs.InputCodePostal_RAP = 'commentaire';
        inputs.InputComplementVille_RAP = '10';
        inputs.InputComplementVoie_RAP = '35';
        inputs.InputNomVille_RAP = '3245335334';
        inputs.InputNomVoie_RAP = '35';
        inputs.InputNumeroVoie_RAP = 324;

        inputs.InputCodeSysteme_WS004 = '235525255637';
        inputs.InputCommentaire_WS004 = 'EM';
        inputs.InputIdActeur_WS004 = 'IND';
        inputs.InputIdSite_WS004 ='CRM';
        inputs.InputMethodeContact_WS004 = 'IEM';
        inputs.InputNiveau1_WS004 = '98';
        inputs.InputNiveau2_WS004 = '35343';
        inputs.InputNiveau3_WS004 = '5436456463';
        inputs.InputOrigine_WS004 = '46456456765';
        inputs.InputUtilisateur_WS004 = '10';

        inputs.Input_cpltVoie_WS008 = '10';
        inputs.InputCodeHexavia_WS008 = 'type';
        inputs.InputCodeInsee_WS008 = 'type';
        inputs.InputCodePays_WS008 = 'type';
        inputs.InputCP_WS008 = 'type';
        inputs.InputCpltNom_WS008 = 'type';
        inputs.InputCpltVille_WS008 = 'type';
        inputs.InputId_WS008 = 'type';
        inputs.InputIdRap_WS008 = 'type';
        inputs.InputMajAdresse_WS008 = 'type';
        inputs.InputNom_WS008 = 'type';
        inputs.InputNomTitulaire1_WS008 = 'type';
        inputs.InputNumSeul_WS008 = 'type';
        inputs.InputOrigine_WS008 = 'source';
        inputs.InputPrenom_WS008 = 'source';
        inputs.InputStatutOccupant_WS008 = 'source';
        inputs.InputVille_WS008 = 'source';
        inputs.InputVoie_WS008 = '7657672376735';


        inputs.Input_CmpVille_WS007 = '7657672376735';
        inputs.InputApplicationSource_WS007 = '95000';
        inputs.InputCivilite_WS007 = 'CRM';
        inputs.InputClasseClient_WS007 = 'SIGNATURE';
        inputs.InputCmpNom_WS007 = 'IBANHUHUHKD';
        inputs.InputCmpVoie_WS007 = 'IBANHUHUHKD';
        inputs.InputCodeHexavia_WS007 = 'IBANHUHUHKD';
        inputs.InputCodeInsee_WS007 = 'd@g.com';
        inputs.InputCodeSysteme_WS007 = '12';
        inputs.InputCreationCompte_WS007 = 'PAYS';
        inputs.InputIdActeur_WS007 = 'rum12';
        inputs.InputIdRap_WS007 = 'telMob';
        inputs.InputIdSite_WS007 = 'titulaire';
        inputs.InputMail_WS007 = 'paiement';
        inputs.InputNom_WS007 = 'ville'; 
        inputs.inputNomVoie_WS007 = 'ville';
        inputs.inputNumVoie_WS007 = 'voie';
        inputs.InputOrigine_WS007 = 'voie';
        inputs.InputRUE_WS007 = 'voie';
        inputs.InputTelephoneFixe_WS007 = 'voie';
        inputs.InputTypeActeur_WS007 = 'voie';
        inputs.InputTypeSite_WS007 = 'voie';
        inputs.InputVille_WS007 = 'voie';
        inputs.IntputCP_WS007 = 'voie';
        
        List<ParcoursDiagAss24_7.FlowVariables> inputList = new List<ParcoursDiagAss24_7.FlowVariables>();
        inputList.add(inputs);
        ParcoursDiagAss24_7.ParcoursDiagAss24_7(inputList);
    }
}