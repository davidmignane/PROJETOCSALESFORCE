@istest
public with sharing class InterfaceEntityBatchWrapper_Test {
    @IsTest
    static void wrapperInstanceTest(){

        List<String> metadataTypesName = new List<String>{'DelaiRejeuAttente','DelaiRejeuErreur','DelaiResolutionMaxAttente','DelaiResolutionMaxErreur'};
        List<SYNC_MDT001_ParametrageSynchro__mdt> mdt = [SELECT QualifiedApiName,Valeur__c 
                                                        FROM SYNC_MDT001_ParametrageSynchro__mdt 
                                                        WHERE QualifiedApiName 
                                                        IN :metadataTypesName ];
        Test.startTest();
            InterfaceEntityBatchWrapper.BatchInputParameters params = new InterfaceEntityBatchWrapper.BatchInputParameters('ActeurInterface__c',mdt);
            System.assertNotEquals(null, params.entity,'');
        
        Test.stopTest();
        
    }
}