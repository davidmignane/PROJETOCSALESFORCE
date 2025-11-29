/**
* @description       : 
* @author            : David Mignane Diop
* @group             : 
* @last modified on  : 12-12-2024
* @last modified by  : siwar ben hamida
**/
// ========================================================================================================
// * Organisation  :  Suez_RCD
// * File Name    :  Invoke_Get_EF_By_Id_Acteur.apxc
// * Description  :  
// * Source    :  
// * Date      :   07/09/2022
// * Author    :  Inetum
// * MODIFICATION(S) 
// * Date - Author - #Ticket - Description
// ........................................................................................................
// * 07/09/2022 - KAMELBACCAR - Build - Création de la méthode invocable qui permet de faire l'apple à l'api siret. 
// * 12/09/2022 - Bejaoui Salsabil - Mise a jour de la méthode invocable : modification de la liste des champs P
// * 28/11/2022 - KAMELBACCAR - Build - Modification de la méthode invocable qui permet de faire l'apple à l'api siret. 
// * 08/12/2022 - DAVID DIOP - Build - Modification de la méthode invocable qui permet de faire l'apple à l'api siret. 
// * 25/04/2024 - DIABATE AMARA - BUILD - gestion de la valeur nulle renvoyé par l'api dans le champs denominationUnitelegale
// * 06/05/2024 - TSJ - 361320 - modification et variabilisation de l'host de l'API
// * 28/05/2024 - ADIA - 361034 - renseigner la denomination pour les entreprises individuelles
// * 02/09/2024 - ADIA - 365778 - ajout categorieJuridiqueUniteLegale
// * 26/09/2024 - ATA - 366700 : modification des paramètres d'entrée
// * 12/12/2024 - SBH -374639 - Migrer l&apos;appel à la base SIRENE vers le nouveau portail
// ======================================================================================================== 

public class InvokeCallySiretQ {
    
    public class Inputs {
        @InvocableVariable(required=true)
        public String nombre ;
        @InvocableVariable(required=true)
        public String q ;
        @InvocableVariable()
        public String Token ;
        @InvocableVariable(required=true)
        public String ApiKey;
        
    } 

    public class Outputs {
        @InvocableVariable(required=true)
        public List<EtablissementResult> etablissementsReturned ;
        @InvocableVariable(required=true)
        public Integer responseCode ;
    } 
    
    @InvocableMethod(Label='CallSiretByQ' Description='GET /siret Recherche multicritère détablissements')
    public static List<Outputs> CallSiretByQ(List<Inputs> Inputs) {
        
        // 361320 : Récupération Insee Siren Host >
        SYNC_MDT001_ParametrageSynchro__mdt meta = [SELECT QualifiedApiName,Valeur__c 
                                                    FROM SYNC_MDT001_ParametrageSynchro__mdt 
                                                    WHERE QualifiedApiName = 'InseeSirenHost'];
        
        Http http = new Http();
        HttpRequest req2 = new HttpRequest();
        // 361320 : Variabilisation du Host >
        //req2.setEndpoint('https://api.insee.fr/entreprises/sirene/V3/siret?q='+Inputs[0].q);
        req2.setEndpoint(meta.Valeur__c + 'siret?nombre=' + +Inputs[0].nombre + '&q='+Inputs[0].q);
        // < 361320
        req2.setMethod('GET'); 
        req2.setHeader('X-INSEE-Api-Key-Integration', Inputs[0].ApiKey);
        req2.setHeader('Authorization', 'Bearer ' + Inputs[0].Token);
        system.debug('Token '+ Inputs[0].Token);
        HTTPResponse res2 = http.send(req2);
        
        // Map<String, Object> resultheader= (Map<String, Object>) JSON.deserializeUntyped(''+Json.serialize(resultMap.get('header')));
        
        List<Outputs> outputs = new List<Outputs>(); 
        Outputs output = new Outputs(); 
        List<EtablissementResult> LSR = new List<EtablissementResult>(); 
        Integer resCode =res2.getStatusCode();
        output.responseCode= resCode;
        
        if(resCode == 200){
            Map<String, Object> result = (Map<String, Object>)JSON.deserializeUntyped(res2.getBody());
            Map<String, Object> resultMap = (Map<String, Object>)result ;
            List<Object> Listetablissements = (List<Object>)JSON.deserializeUntyped('' + Json.serialize(resultMap.get('etablissements')));

            
            for(Object Etab : Listetablissements){
                
                Map<String, Object> JsonEtablissement= (Map<String, Object>)JSON.deserializeUntyped('' + Json.serialize(Etab));
              
                EtablissementResult EtablissementR = new EtablissementResult(); 
                EtablissementR.activitePrincipaleRegistreMetiers_c = ''+JsonEtablissement.get('activitePrincipaleRegistreMetiersEtablissement');
                EtablissementR.anneeEffectifs_c = '' + JsonEtablissement.get('anneeEffectifsEtablissement');
                EtablissementR.dateCreation_c = '' + JsonEtablissement.get('dateCreationEtablissement');
                EtablissementR.IsSiege_c = (Boolean)JsonEtablissement.get('etablissementSiege');
                EtablissementR.statutDiffusion_c = ' '+ JsonEtablissement.get('statutDiffusionEtablissement');
                EtablissementR.nic_c = '' + JsonEtablissement.get('nic');
                EtablissementR.nombrePeriodes_c = '' + JsonEtablissement.get('nombrePeriodesEtablissement');
                EtablissementR.siren_c = ' '+ JsonEtablissement.get('siren');
                EtablissementR.siret_c = '' + JsonEtablissement.get('siret');
                EtablissementR.trancheEffectifs_c = '' + JsonEtablissement.get('trancheEffectifsEtablissement');
                EtablissementR.dateDernierTraitement_c = '' + JsonEtablissement.get('dateDernierTraitementEtablissement');
                
                List<Object> Listetablissementsperiode = (List<Object>)JSON.deserializeUntyped('' + Json.serialize(JsonEtablissement.get('periodesEtablissement')));
                Map<String, Object> JsonperiodeRecord = (Map<String, Object>) JSON.deserializeUntyped(''+Json.serialize(Listetablissementsperiode[0])); 
                String denominationUsuelleEtablissement = JsonperiodeRecord.get('denominationUsuelleEtablissement') != null ? 
                    String.valueOf(JsonperiodeRecord.get('denominationUsuelleEtablissement')) : ' ';
                
                Map<String, Object> JsonFirstperiode = (Map<String, Object>) JSON.deserializeUntyped('' + Json.serialize(Listetablissementsperiode[0]));
                EtablissementR.etatAdministratifEtablissement = '' + JsonFirstperiode.get('etatAdministratifEtablissement');
                
                for(Object PeriodeEtab : Listetablissementsperiode) {
                    
                    Map<String, Object> Jsonperiode= (Map<String, Object>) JSON.deserializeUntyped(''+Json.serialize(PeriodeEtab));
                    Date myDate1;
                    Date myDate2;
                    if(Jsonperiode.get('dateDebut') == null){
                        myDate1=system.today();
                    }
                    else {
                        String  ExtractedDate1 = Jsonperiode.get('dateDebut')+'';
                        list<String>  lstSplitDate1 = ExtractedDate1.split('-');
                        myDate1 = date.newinstance(Integer.valueOf(lstSplitDate1[0]), Integer.valueOf(lstSplitDate1[1]), Integer.valueOf(lstSplitDate1[2]));
                    }
                    
                    if(Jsonperiode.get('dateFin') == null){
                        myDate2 =system.today();
                    } else {
                        String ExtractedDate2 = Jsonperiode.get('dateFin') + '';
                        list<String> lstSplitDate2 = ExtractedDate2.split('-');
                        myDate2 = date.newinstance(Integer.valueOf(lstSplitDate2[0]), Integer.valueOf(lstSplitDate2[1]), Integer.valueOf(lstSplitDate2[2]));
                    }
                    Date f = system.today();
                    if ((f > myDate1 ) && (f <= myDate2)) {
                        EtablissementR.activitePrincipale_c = ''+ Jsonperiode.get('activitePrincipaleEtablissement');
                        EtablissementR.etatAdministratif_c=''+Jsonperiode.get('etatAdministratifEtablissement');
                        EtablissementR.denominationUsuelle_c=''+Jsonperiode.get('denominationUsuelleEtablissement');
                        EtablissementR.caractereEmployeur_c=''+Jsonperiode.get('caractereEmployeurEtablissement');
                        EtablissementR.nomenclatureActivitePrincipale_c=''+Jsonperiode.get('nomenclatureActivitePrincipaleEtablissement');
                        EtablissementR.enseigne1Etablissement=Jsonperiode.get('enseigne1Etablissement') != null ? String.valueOf(Jsonperiode.get('enseigne1Etablissement')):'';
                    }
                }  
                
                Map<String, Object> JsonAdresseEtablissement= (Map<String, Object>) JSON.deserializeUntyped(''+Json.serialize(JsonEtablissement.get('adresseEtablissement')));
                EtablissementR.codeCedex_c= JsonAdresseEtablissement.get('codeCedexEtablissement') != null ? String.valueOf(JsonAdresseEtablissement.get('codeCedexEtablissement')):' ';
                EtablissementR.codeCommune_c = JsonAdresseEtablissement.get('codeCommuneEtablissement') != null ? String.valueOf(JsonAdresseEtablissement.get('codeCommuneEtablissement')):' ';
                EtablissementR.codePaysEtranger_c = JsonAdresseEtablissement.get('codePaysEtrangerEtablissement') != null ? String.valueOf(JsonAdresseEtablissement.get('codePaysEtrangerEtablissement')):' ';
                EtablissementR.codePostal_c = JsonAdresseEtablissement.get('codePostalEtablissement') != null ? String.valueOf(JsonAdresseEtablissement.get('codePostalEtablissement')):' ' ;
                EtablissementR.complementAdresse_c = JsonAdresseEtablissement.get('complementAdresseEtablissement') != null ? String.valueOf(JsonAdresseEtablissement.get('complementAdresseEtablissement')):' ';
                EtablissementR.indiceRepetition_c = JsonAdresseEtablissement.get('indiceRepetitionEtablissement') != null ? String.valueOf(JsonAdresseEtablissement.get('indiceRepetitionEtablissement')):' ';
                EtablissementR.complementAdresse_c = JsonAdresseEtablissement.get('complementAdresseEtablissement') != null ? String.valueOf(JsonAdresseEtablissement.get('complementAdresseEtablissement')):' ';
                EtablissementR.libelleCedex_c = JsonAdresseEtablissement.get('libelleCedexEtablissement') != null ? String.valueOf(JsonAdresseEtablissement.get('libelleCedexEtablissement')):' ';
                EtablissementR.libelleCommune_c = JsonAdresseEtablissement.get('libelleCommuneEtablissement') != null ? String.valueOf(JsonAdresseEtablissement.get('libelleCommuneEtablissement')):' ';
                EtablissementR.libelleCommuneEtranger_c = JsonAdresseEtablissement.get('libelleCommuneEtrangerEtablissement') != null ? String.valueOf(JsonAdresseEtablissement.get('libelleCommuneEtrangerEtablissement')):' ';
                EtablissementR.libellePaysEtranger_c = JsonAdresseEtablissement.get('libellePaysEtrangerEtablissement') != null ? String.valueOf(JsonAdresseEtablissement.get('libellePaysEtrangerEtablissement')):' ';
                EtablissementR.typeVoie_c = JsonAdresseEtablissement.get('typeVoieEtablissement') != null ? String.valueOf(JsonAdresseEtablissement.get('typeVoieEtablissement')):' ';
                EtablissementR.numeroVoieEtablissement = JsonAdresseEtablissement.get('numeroVoieEtablissement') != null ? String.valueOf(JsonAdresseEtablissement.get('numeroVoieEtablissement')):' ';
                EtablissementR.libelleVoieEtablissement=JsonAdresseEtablissement.get('libelleVoieEtablissement') != null ? String.valueOf(JsonAdresseEtablissement.get('libelleVoieEtablissement')):' ';
                // rajouter   numeroVoieEtablissement+ indiceRepetitionEtablissement +typeVoieEtablissement+libelleVoieEtablissement //ShippingStreet
                
                Map<String, Object> uniteLegale = (Map<String, Object>) JSON.deserializeUntyped('' + Json.serialize(JsonEtablissement.get('uniteLegale')));
                EtablissementR.categorieJuridiqueUniteLegale=  '' +uniteLegale.get('categorieJuridiqueUniteLegale'); 
                if(uniteLegale.get('denominationUniteLegale') != null ) {
                    EtablissementR.denominationUniteLegale=  '' +uniteLegale.get('denominationUniteLegale');
                }else {
                    EtablissementR.denominationUniteLegale=  '' +uniteLegale.get('nomUniteLegale')+' '+uniteLegale.get('prenomUsuelUniteLegale');
                }
                
                String uniteLegaleValue;
                String dateCreation1 = String.valueOf(JsonEtablissement.get('dateCreationEtablissement'));
                if(dateCreation1 != null){
                    Date dateCreation = Date.valueOf(dateCreation1);
                    if(dateCreation.year() < 2008){
                        String denominationUsuelle1UniteLegale =  uniteLegale.get('denominationUsuelle1UniteLegale') != null ?  String.valueOf(uniteLegale.get('denominationUsuelle1UniteLegale')):' ';
                        String denominationUsuelle2UniteLegale =  uniteLegale.get('denominationUsuelle2UniteLegale') != null ?  String.valueOf(uniteLegale.get('denominationUsuelle2UniteLegale')):' ';
                        String denominationUsuelle3UniteLegale =  uniteLegale.get('denominationUsuelle3UniteLegale') != null ?  String.valueOf(uniteLegale.get('denominationUsuelle3UniteLegale')):' ';
                        uniteLegaleValue = denominationUsuelle1UniteLegale + denominationUsuelle2UniteLegale + denominationUsuelle3UniteLegale;
                    } else {
                        uniteLegaleValue = denominationUsuelleEtablissement;
                    }
                }
                EtablissementR.uniteLegale_c = uniteLegaleValue;
                LSR.add(EtablissementR) ; 
            }
        } 

        // Ret_Result.add(LSR);
        output.etablissementsReturned=LSR;
        outputs.add(output);

        return outputs;
    }
}