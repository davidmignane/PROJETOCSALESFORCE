public with sharing class InterfaceEntityBatchWrapper {
    public class BatchInputParameters {
        public String entity;
        public List<SYNC_MDT001_ParametrageSynchro__mdt>  delaiRejeu;

        public BatchInputParameters(String entity, List<SYNC_MDT001_ParametrageSynchro__mdt> delai){
            this.delaiRejeu = delai;
            this.entity = entity;
        }

    }
}