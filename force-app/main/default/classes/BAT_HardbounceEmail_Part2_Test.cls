/**
 * @description       : 
 * @author            : Imen JAOUADI
 * @group             : 
 * @last modified on  : 03-31-2025
 * @last modified by  : 
**/
@isTest
public class BAT_HardbounceEmail_Part2_Test {
    
    @isTest
    static void testBatchExecution() {
        Contact c = new Contact(LastName = 'Test Contact', Email = 'test@example.com');
        insert c;
        Account a = new Account(Name = 'Test Account', Email__c = 'test@account.com');
        insert a;
        EntiteFacturation__c ef = new EntiteFacturation__c(Name = 'Test EF', Mail__c = 'test@ef.com', CompteClient__c=a.Id);
        insert ef;

        String csv = 'Email;object_type;Id_ILLIADE;Id_Odyssee;Nom_Compte;Classe_Client_Compte;Adresse_Compte;Adresse_facturation_EF;SIRET_comptePM;Civilite_ComptePP;Nom_Prenom_Interlocuteur;EF_inscrit_a_l_agence_en_ligne\n';
        csv += c.Email + ';Interlocuteur;' + c.Id + ';;;;;;;\n';
        csv += a.Email__c + ';Compte;' + a.Id + ';;;;;;;\n';
        csv += ef.Mail__c + ';Entite Facturation;' + ef.Id + ';;;;;;;\n';
        Test.startTest();
        BAT_HardbounceEmail_Partie2 batch = new BAT_HardbounceEmail_Partie2(csv);
        Database.executeBatch(batch, 200);
        Test.stopTest();
    }
}