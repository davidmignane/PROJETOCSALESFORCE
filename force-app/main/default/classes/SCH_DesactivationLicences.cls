/**
 * @description       : Desactivation quotidienne des utilisateurs
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
 **/
/*
 * To launch the schedulable : 
 * system.schedule('Désactivation des licences', '0 1 2 * * ? *', new SCH_DesactivationLicences());
*/
public class SCH_DesactivationLicences implements Schedulable {
    
    public void execute(SchedulableContext sc){
        
        Integer nbrJoursUserInactif = 50;
        List<SYNC_MDT001_ParametrageSynchro__mdt> metas = [SELECT Valeur__c 
                                                           FROM SYNC_MDT001_ParametrageSynchro__mdt 
                                                           WHERE QualifiedApiName = 'nbrJoursUserInactif'];
        for (SYNC_MDT001_ParametrageSynchro__mdt meta : metas) {
            if (metas.size() > 0) {
                nbrJoursUserInactif = Integer.valueOf(meta.Valeur__c);
            }
        }
        
        Database.executeBatch(new BAT_DesactivationLicences(nbrJoursUserInactif - 7, true));
        Database.executeBatch(new BAT_DesactivationLicences(nbrJoursUserInactif, false));
    }
}