/**
 * @description       :  ATSHandlerTest
 * @author            :  Amal Jridi
 * @last modified on  :  19/03/2025
 * @last modified by  :  Amal Jridi
 **/
@IsTest
public class ATSHandlerTest {
    
    @IsTest
    static void serializeApexTest() {
        
        List<Transcodification__c> transcoRecords = new List<Transcodification__c>{ 
            new Transcodification__c(Type__c = 'ConvertisseurEtatATLibelles', input1__c = 'C', output1__c = 'finalisé'),
            new Transcodification__c (Type__c = 'ConvertisseurEtatATLibelles', input1__c = 'P', output1__c = 'En attente')
 };
        insert transcoRecords;
        
        // Préparer les données de test
        List<ATSCollectionPDS> atList = new List<ATSCollectionPDS>();
        ATSCollectionPDS ATrecord =new ATSCollectionPDS();
        ATrecord.etatAT = 'P';
        ATrecord.horodateRDVdebut   = '03/10/2020 18:26:03';
        ATrecord.horodateCreationAT = '02/10/2020 18:26:03';
        atList.add(ATrecord);
        
        List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_ATS> ATSList = 
            new List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_ATS>();
        ATSHandler.fromFlow testInput = new ATSHandler.fromFlow();
        testInput.inputATList = atList;
        
        List<ATSHandler.fromFlow> ffList = new List<ATSHandler.fromFlow>{testInput};
        List<ATSHandler.backToFlow> result = ATSHandler.serializeApex(ffList);
        
        System.assertEquals(1, result.size());
        ATSHandler.backToFlow output = result[0];
        
        System.assertEquals(true, output.outputATSList[0].atEncours);
        System.assertEquals(1, output.nbATEnCours);
        System.assertEquals(false, output.outputATSList[0].rdvEnCours);
        System.assertEquals(0, output.nbRDVEnCours);
        
        // Vérifier la conversion de `etat ATS`
        System.assertEquals('En attente', output.outputATSList[0].etatAT);
    }    
}