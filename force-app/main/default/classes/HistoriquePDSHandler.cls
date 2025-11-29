/**
 * @description       :  HistoriquePDSHandler
 * @author            :  siwar ben hamida
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
 **/

public class HistoriquePDSHandler {
    
    // Attributes passed back to the Flow
    public class fromFlow {
        
        @InvocableVariable
        public List<ATSCollectionPDS> inputATList;
        
        @InvocableVariable
        public List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_compteurs> ListCompteur;
        
        @InvocableVariable(label='Collection Releves')
        public List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves> ListReleve;
    }
    
    // Attributes passed back to the Flow
    public class backToFlow {
        
        @InvocableVariable
        public List<ATSCollectionPDS> outputATList;
        
        @InvocableVariable
        public List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_compteurs> outputCompteurCollection;
        
        @InvocableVariable
        public List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves> outputReleveCollection;
        
    }
    
    @InvocableMethod()
    public static List<backToFlow> serializeApex (List<fromFlow> ffList){
        
        // Loop through the inputs
        List<String> allTypeList = new List<String>();
        List<String> allEtatList = new List<String>();
        List<String> alletatCompteurList = new List<String>();
        List<String> allsourceReleveList = new List<String>();
        List<String> alltypeReleveList = new List<String>();
        
        
        for(fromFlow f : ffList){
            if(f != NULL && f.inputATList != NULL){
                for(ATSCollectionPDS a : f.inputATList){
                    allTypeList.add(a.typeAT);
                    allEtatList.add(a.etatAT);
                }
            }
           if(f != NULL && f.ListCompteur != NULL){
                for(ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_compteurs a : f.ListCompteur){
                    alletatCompteurList.add(a.etatCompteur);
                }
            }
            if(f != NULL && f.ListReleve != NULL){
                for(ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves a : f.ListReleve){
                    allsourceReleveList.add(a.sourceReleve);
                    alltypeReleveList.add(a.typeReleve);
                }
            }
        }
        
        // Get the transco and map them
        List<Transcodification__c> transcoTypeAT = [SELECT id, input1__c, output1__c
                                                   FROM Transcodification__c 
                                                   WHERE input1__c IN: allTypeList 
                                                   AND Type__c = 'ConvertisseurCodeOdyTypeAT'];
        Map<String, String> typeMap = new Map<String, String>();
        for(Transcodification__c t : transcoTypeAT){
            typeMap.put(t.input1__c, t.output1__c);
        }
        
        List<Transcodification__c> transcoEtatAT = [SELECT id, input1__c, output1__c
                                                   FROM Transcodification__c 
                                                   WHERE input1__c IN: allEtatList 
                                                   AND Type__c = 'ConvertisseurEtatATLibelles'];
        Map<String, String> etatMap = new Map<String, String>();
        for(Transcodification__c t : transcoEtatAT){
            etatMap.put(t.input1__c, t.output1__c);
        }
        
        List<Transcodification__c> transcoEtatCompteur = [SELECT id, input1__c, output1__c
                                                   FROM Transcodification__c 
                                                   WHERE input1__c IN: alletatCompteurList
                                                   AND Type__c = 'CovertisseurEtatCompteurCode'];
        Map<String, String> etatCompteurMap = new Map<String, String>();
        for(Transcodification__c t : transcoEtatCompteur){
            etatCompteurMap.put(t.input1__c, t.output1__c);
        }
        
        List<Transcodification__c> transcoSourceReleve = [SELECT id, input1__c, output1__c
                                                   FROM Transcodification__c 
                                                   WHERE input1__c IN: allsourceReleveList
                                                   AND Type__c = 'ConvertisseurSourceReleveLibele'];
        
        Map<String, String> SourceReleveMap = new Map<String, String>();
        for(Transcodification__c t : transcoSourceReleve){
            SourceReleveMap.put(t.input1__c, t.output1__c);
        }
        
        
        
         List<Transcodification__c> transcoTypeReleve = [SELECT id, input1__c, output1__c
                                                   FROM Transcodification__c 
                                                   WHERE input1__c IN: alltypeReleveList
                                                   AND Type__c = 'ConvertisseurTypeReleveLibele'];
        
        Map<String, String> TypeReleveMap = new Map<String, String>();
        for(Transcodification__c t : transcoTypeReleve){
            TypeReleveMap.put(t.input1__c, t.output1__c);
        }
        
        List<backToFlow> bList = new List<backToFlow>();
        for(fromFlow f : ffList){
            
            List<ATSCollectionPDS> ATList = new List<ATSCollectionPDS>();
            if(f != NULL && f.inputATList != NULL){
                for(ATSCollectionPDS a : f.inputATList){
                    a.typeAT = typeMap.get(a.typeAT) != NULL ? typeMap.get(a.typeAT) : a.typeAT;
                    a.etatAT = etatMap.get(a.etatAT) != NULL ? etatMap.get(a.etatAT) : a.etatAT;
                    ATList.add(a);
                }
            }
            
            List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_compteurs> CompteurList = new List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_compteurs>();
            if(f != NULL && f.ListCompteur != NULL){
                for(ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_compteurs a : f.ListCompteur){
                    a.etatCompteur = etatCompteurMap.get(a.etatCompteur) != NULL ? etatCompteurMap.get(a.etatCompteur) : a.etatCompteur;
                    CompteurList.add(a);
                }
            }
            
            List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves> ReleveList = new List<ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves>();
            if(f != NULL && f.ListReleve != NULL){
                for(ExternalService.EXTSRV009SICPATRIMOINE_POSTx20HistoriquePDS_OUT_200_cmHistPDS_output_objets_releves a : f.ListReleve){
                    a.sourceReleve = SourceReleveMap.get(a.sourceReleve) != NULL ? SourceReleveMap.get(a.sourceReleve) : a.sourceReleve;
                    a.typeReleve = TypeReleveMap.get(a.typeReleve) != NULL ? TypeReleveMap.get(a.typeReleve) : a.typeReleve;
                    ReleveList.add(a);
                }
            }
            
            
            backToFlow b = new backToFlow();
            b.outputATList = ATList;
            b.outputCompteurCollection = CompteurList;
            b.outputReleveCollection = ReleveList;
            bList.add(b);
        }
        return bList;
    }
}