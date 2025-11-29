/**
 * @description       :
 * @author            : david.diop.ext@suez.com
 * @group             :
 * @last modified on  : 04-03-2025
 * @last modified by  : David mignane DIOP
 **/
public with sharing class InvokeCallySuccessorSiretQ {
    public class Inputs {
        @InvocableVariable(required=true)
        public String q ;
        @InvocableVariable
        public String Token ;
        @InvocableVariable(required=true)
        public String ApiKey;
    }
    
    @InvocableMethod(Label='getSuccessorSiretByQ' Description='GET /Affichage du successeur de SIRET inactif')
    public static List<EtablissementSuccessionResult> getSuccessorSiretByQ(List<Inputs> Inputs) {
        //List<List<EtablissementSuccessionResult>> etablissementsSuccessionList= new List<List<EtablissementSuccessionResult>>();
        List<EtablissementSuccessionResult> etablissementsSuccession= new List<EtablissementSuccessionResult>();
        // 361320 : Récupération Insee Siren Host >
        SYNC_MDT001_ParametrageSynchro__mdt meta = [SELECT QualifiedApiName,Valeur__c FROM SYNC_MDT001_ParametrageSynchro__mdt where QualifiedApiName  = 'InseeSirenHost'];
        Http http = new Http();
        HttpRequest req2 = new HttpRequest();
        // 361320 : Variabilisation du Host >

        req2.setEndpoint(meta.Valeur__c+'siret/liensSuccession?q='+Inputs[0].q);
        // < 361320
        req2.setMethod('GET'); 
        req2.setHeader('X-INSEE-Api-Key-Integration', Inputs[0].ApiKey);
        //req2.setHeader('Authorization', 'Bearer '+Inputs[0].Token);
        system.debug('Token '+ Inputs[0].Token);
        HTTPResponse res2 = http.send(req2);
        System.debug(res2.getBody());
        Map<String, Object> result = (Map<String, Object>)JSON.deserializeUntyped(res2.getBody());
        Map<String, Object> resultMap = (Map<String, Object>) result ;
        Map<String, Object> resultheader= (Map<String, Object>) JSON.deserializeUntyped(''+Json.serialize(resultMap.get('header')));
        if(resultheader.get('statut') == 200){
            List<Object> ListliensSuccession= (List<Object>) JSON.deserializeUntyped(''+Json.serialize(resultMap.get('liensSuccession')));
            if(ListliensSuccession.size()>1){
                for(Object Etab:  ListliensSuccession){
                    Map<String, Object> JsonEtablissement= (Map<String, Object>) JSON.deserializeUntyped(''+Json.serialize(Etab));
                    if(String.valueOf(JsonEtablissement.get('siretEtablissementSuccesseur')).substring(0, 9) == String.valueOf(JsonEtablissement.get('siretEtablissementPredecesseur')).substring(0, 9)){
                        EtablissementSuccessionResult EtablissementR = new EtablissementSuccessionResult(); 
                        EtablissementR = iniEtablissement(JsonEtablissement);
                        EtablissementR.responseCode = ''+resultheader.get('statut');
                        etablissementsSuccession.add(EtablissementR);
                        break;
                    }
                }
            }else {
                for(Object Etab:  ListliensSuccession){
                    Map<String, Object> JsonEtablissement= (Map<String, Object>) JSON.deserializeUntyped(''+Json.serialize(Etab));
                    EtablissementSuccessionResult EtablissementR = new EtablissementSuccessionResult(); 
                    EtablissementR = iniEtablissement(JsonEtablissement);
                    EtablissementR.responseCode = ''+resultheader.get('statut');
                    etablissementsSuccession.add(EtablissementR);
                }
            }
        } else {
            EtablissementSuccessionResult EtablissementRes = new EtablissementSuccessionResult(); 
            EtablissementRes.messageRetour = ''+resultheader.get('message');
            EtablissementRes.responseCode = ''+resultheader.get('statut');
            etablissementsSuccession.add(EtablissementRes);
        }
        return etablissementsSuccession;
    }
    public static EtablissementSuccessionResult iniEtablissement(Map<String, Object> JsonEtablissement){
        EtablissementSuccessionResult EtablissementR = new EtablissementSuccessionResult(); 
            EtablissementR.siretEtablissementPredecesseur=''+JsonEtablissement.get('siretEtablissementPredecesseur');
            EtablissementR.siretEtablissementSuccesseur=''+JsonEtablissement.get('siretEtablissementSuccesseur');
            EtablissementR.transfertSiege =(Boolean)JsonEtablissement.get('transfertSiege');
            EtablissementR.continuiteEconomique=(Boolean)JsonEtablissement.get('continuiteEconomique');
            EtablissementR.dateLienSuccession= ''+JsonEtablissement.get('dateLienSuccession');
            EtablissementR.dateDernierTraitementLienSuccession=''+JsonEtablissement.get('dateDernierTraitementLienSuccession');
            return EtablissementR;
    }
    
}