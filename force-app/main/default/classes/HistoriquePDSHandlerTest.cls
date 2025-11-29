/**
 * @description       :  HistoriquePDSHandlerTest
 * @author            :  siwar ben hamida
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
 **/
@IsTest
public class HistoriquePDSHandlerTest {

    @IsTest
    static void testSerializeApex() {
        
        
        List<Transcodification__c> transcoRecords = new List<Transcodification__c>{
            new Transcodification__c(Type__c = 'ConvertisseurCodeOdyTypeAT', input1__c = 'typeAT1', output1__c = 'typeAT1_test'),
            new Transcodification__c(Type__c = 'ConvertisseurEtatATLibelles', input1__c = 'etatAT1', output1__c = 'etatAT1_test'),
            new Transcodification__c(Type__c = 'CovertisseurEtatCompteurCode', input1__c = 'etatCompteur1', output1__c = 'etatCompteur1_test'),
            new Transcodification__c(Type__c = 'ConvertisseurSourceReleveLibele', input1__c = 'sourceReleve1', output1__c = 'sourceReleve1_test'),
            new Transcodification__c(Type__c = 'ConvertisseurTypeReleveLibele', input1__c = 'typeReleve1', output1__c = 'typeReleve1_test')
        };
        
        insert transcoRecords;

        // Préparer les données de test
        List<ATSCollectionPDS> atList = new List<ATSCollectionPDS>();
        ATSCollectionPDS ATrecord =new ATSCollectionPDS();
        ATrecord.typeAT = 'typeAT1';
        ATrecord.etatAT = 'etatAT1';
        
        atList.add(ATrecord);
        
        List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_compteurs> compteurList = 
            new List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_compteurs>();
        
        ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_compteurs CompteurRecord = new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_compteurs();
        CompteurRecord.etatCompteur = 'etatCompteur1';
        compteurList.add(CompteurRecord);
        
        
        
        
        List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves> releveList = 
            new List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves>();
        
        ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves ReleveRecord = new ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves();
        ReleveRecord.sourceReleve = 'sourceReleve1';
        ReleveRecord.typeReleve = 'typeReleve1';
        
        
        releveList.add(ReleveRecord);
       
        HistoriquePDSHandler.fromFlow testInput = new HistoriquePDSHandler.fromFlow();
        testInput.inputATList = atList;
        testInput.ListCompteur = compteurList;
        testInput.ListReleve = releveList;

        List<HistoriquePDSHandler.fromFlow> ffList = new List<HistoriquePDSHandler.fromFlow>{testInput};

        
        List<HistoriquePDSHandler.backToFlow> result = HistoriquePDSHandler.serializeApex(ffList);

        
        System.assertEquals(1, result.size());
        
        HistoriquePDSHandler.backToFlow output = result[0];

      
        System.assertEquals('typeAT1_test', output.outputATList[0].typeAT);
        System.assertEquals('etatAT1_test', output.outputATList[0].etatAT);

        // Vérifier la conversion de `etatCompteur`
        System.assertEquals('etatCompteur1_test', output.outputCompteurCollection[0].etatCompteur);

        // Vérifier la conversion de `sourceReleve` et `typeReleve`
        System.assertEquals('sourceReleve1_test', output.outputReleveCollection[0].sourceReleve);
        System.assertEquals('typeReleve1_test', output.outputReleveCollection[0].typeReleve);
    }

}