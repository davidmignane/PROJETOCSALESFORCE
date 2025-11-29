/**
 * @description       : 
 * @author            : david.diop.ext@suez.com
 * @group             : 
 * @last modified on  : 04-03-2025
 * @last modified by  : siwar ben hamida
**/
@isTest
public with sharing class InvokeCallySuccessorSiretQTest {
    @isTest static void teststatusqSiretOK() {
        
        MockHttpCallout mock = new MockHttpCallout(200,'{"header": { "statut": 200,"message": "string", "total": 0, "debut": 0, "nombre": 0, "curseur": "string", "curseurSuivant": "string" },"liensSuccession": [{"siretEtablissementPredecesseur": "81365025600023","siretEtablissementSuccesseur": "81365025600031","dateLienSuccession": "2022-12-15","transfertSiege": false,"continuiteEconomique": false,"dateDernierTraitementLienSuccession": "2024-03-22T11:12:05.0003"} ]  }');
        System.Test.setMock(HttpCalloutMock.class, mock);
        string q='siretEtablissementPredecesseur:02407671300023';
        String ApiKey='6bce2281-c918-4306-8e22-81c9189306e1';
        InvokeCallySuccessorSiretQ.Inputs lnputInvok =new InvokeCallySuccessorSiretQ.Inputs();
        lnputInvok.q=q;
        lnputInvok.ApiKey=ApiKey;
        List<InvokeCallySuccessorSiretQ.Inputs> IPS= new list<InvokeCallySuccessorSiretQ.Inputs>();
        IPS.add(lnputInvok);
        List<EtablissementSuccessionResult> lsoflETS = InvokeCallySuccessorSiretQ.getSuccessorSiretByQ(IPS);
    }
    @isTest static void teststatusqSiretOK2() {
        
        MockHttpCallout mock = new MockHttpCallout(200,'{"header": { "statut": 200,"message": "string", "total": 0, "debut": 0, "nombre": 0, "curseur": "string", "curseurSuivant": "string" },"liensSuccession": [{"siretEtablissementPredecesseur": "81365025600023","siretEtablissementSuccesseur": "81365025600031","dateLienSuccession": "2022-12-15","transfertSiege": false,"continuiteEconomique": false,"dateDernierTraitementLienSuccession": "2024-03-22T11:12:05.0003"},{"siretEtablissementPredecesseur": "81365025600023","siretEtablissementSuccesseur": "80365025600031","dateLienSuccession": "2022-12-15","transfertSiege": false,"continuiteEconomique": false,"dateDernierTraitementLienSuccession": "2024-03-22T11:12:05.0003"} ]  }');
        System.Test.setMock(HttpCalloutMock.class, mock);
        string q='siretEtablissementPredecesseur:02407671300023';
        String ApiKey='6bce2281-c918-4306-8e22-81c9189306e1';
        InvokeCallySuccessorSiretQ.Inputs lnputInvok =new InvokeCallySuccessorSiretQ.Inputs();
        lnputInvok.q=q;
        lnputInvok.ApiKey=ApiKey;
        List<InvokeCallySuccessorSiretQ.Inputs> IPS= new list<InvokeCallySuccessorSiretQ.Inputs>();
        IPS.add(lnputInvok);
        List<EtablissementSuccessionResult> lsoflETS = InvokeCallySuccessorSiretQ.getSuccessorSiretByQ(IPS);
    }

    @isTest static void teststatusqSiretKo() {
        
        MockHttpCallout mock = new MockHttpCallout(200,'{"header": { "statut": 400,"message": "string", "total": 0, "debut": 0, "nombre": 0, "curseur": "string", "curseurSuivant": "string" },"liensSuccession": [{"siretEtablissementPredecesseur": "81365025600023","siretEtablissementSuccesseur": "81365025600031","dateLienSuccession": "2022-12-15","transfertSiege": false,"continuiteEconomique": false,"dateDernierTraitementLienSuccession": "2024-03-22T11:12:05.0003"} ]  }');
        System.Test.setMock(HttpCalloutMock.class, mock);
         string q='siretEtablissementPredecesseur:02407671302343';
        String ApiKey='6bce2281-c918-4306-8e22-81c9189306e1';
        InvokeCallySuccessorSiretQ.Inputs lnputInvok =new InvokeCallySuccessorSiretQ.Inputs();
        lnputInvok.q=q;
        lnputInvok.ApiKey=ApiKey;
        List<InvokeCallySuccessorSiretQ.Inputs> IPS= new list<InvokeCallySuccessorSiretQ.Inputs>();
        IPS.add(lnputInvok);
        List<EtablissementSuccessionResult> lsoflETS = InvokeCallySuccessorSiretQ.getSuccessorSiretByQ(IPS);
    }
}