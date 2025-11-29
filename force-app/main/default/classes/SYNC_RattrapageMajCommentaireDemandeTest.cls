/**
 * @description       : 
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public with sharing class SYNC_RattrapageMajCommentaireDemandeTest {
    
    @isTest 
    static void executeTest() {
        
        String cronExpression = '0 0 0 1 1 ? *'; 
        Test.startTest();
        system.schedule('test schedule', cronExpression, new SYNC_RattrapageMajCommentaireDemande());
        Test.stopTest();
    }
}