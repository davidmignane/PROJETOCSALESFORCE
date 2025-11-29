/**
* @description       :
* @author            : Siwar ben hamida
* @group             :
* @last modified on  : 07-08-2024
* @last modified by  : Siwar ben hamida
**/
@isTest
public class ApexAction_AffichageDossierTST {
        @isTest
    public static void formatDossierTest() {
        ATS [] atsList = new ATS[]{};
        ATS ats = new ATS();
        ats.idDossier = '1458535042';
        atsList.add(ats);
        List<Dossier> inputList = new List<Dossier>();
        Dossier input = new Dossier('13444444','1237575','1236464','123434','','','','','','','test','test');
        input.idDossier ='1458535042';
        input.dateHeureCreationDossier='2024-08-08T16:38:49.118+02:00';
        input.descrCodeStatutDossier='Qualification du Dossier RDR';
        input.typeDeDossier='RDR';
        input.libelleSousFamille='siwar';
        input.dateHeureMajDossier='2024-08-08T16:38:49.118+02:00';
        input.natureDossier='RECLAMATION';
        input.commentaire='TEST SIWAR';        
        inputList.add(input);
        
         Dossier input2 = new Dossier();
        input2.idDossier = null;
        input2.dateHeureCreationDossier='2024-08-08T16:38:49.118+02:00';
        input2.descrCodeStatutDossier='Qualification du Dossier RDR';
        input2.typeDeDossier='RDR';
        input2.libelleSousFamille='siwar';
        input2.dateHeureMajDossier='2024-08-08T16:38:49.118+02:00';
        input2.natureDossier='RECLAMATION';
        input2.commentaire='TEST SIWAR';        
        inputList.add(input2);
        
        system.debug('RESPONSE1 - '+inputList);
        ApexAction_AffichageDossier.Requests inputRequest = new ApexAction_AffichageDossier.Requests();
       
        
        inputRequest.ListDossiers = inputList;
        inputRequest.ListATS = atsList;
        system.debug('RESPONSE2 - '+inputRequest);
       List<ApexAction_AffichageDossier.Requests> testRequestList = new List<ApexAction_AffichageDossier.Requests>();
       testRequestList.add(inputRequest);
         
       List<ApexAction_AffichageDossier.Results> testResponseList = ApexAction_AffichageDossier.formatDossier(testRequestList);
       system.debug('RESPONSE - '+testResponseList);
        
        system.assertEquals(testResponseList.size(), 1);        
    
           
}
}