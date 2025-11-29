/**
 * @description       : Reprise quotidienne du nombre d'interlocuteur sur le compte
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
 **/
/*
 * To launch the schedulable : 
 * system.schedule('Reprise du nombre d\'interlocuteur', '0 1 22 * * ? *', new SCH_MajNbInterlocuteur());
*/
public class SCH_MajNbInterlocuteur implements Schedulable {
    
    public void execute(SchedulableContext sc){
        
        Database.executeBatch(new BAT_MajNbInterlocuteur(false));
    }
}