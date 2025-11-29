/**
 * @description       : 
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
/*
 * To launch the schedulable : 
 * system.schedule('Creation quotidienne EWS', '0 1 2 * * ? *', new SCH_CreationEtatWebService());
*/
public class SCH_CreationEtatWebService implements Schedulable {
    
    public void execute(SchedulableContext sc){
        
        // Get the EWS record from the previous day 
        List<EtatWebService__c> ewsList = [SELECT id, CoherenceIndex__c, ConsultationDemande__c, Consultation_Mandat__c,
                                           CreationDossier__c, Creation_Mandat__c, CreationProspect__c, Creation_Releve__c, 
                                           HistoriqueDossier__c, HistoriqueFacture__c, HistoriquePDS__c, 
                                           MajClientModPerso2__c, Parcours_Depart__c, SoldeFacture__c
                                           FROM EtatWebService__c 
                                           ORDER BY CreatedDate DESC
                                           LIMIT 1];
        EtatWebService__c oldE = new EtatWebService__c();
        if(ewsList.size() > 0){
            oldE = ewsList[0];
        }
        
        String day = system.today().day() < 10 ? '0' + String.valueOf(system.today().day()) : String.valueOf(system.today().day());
        String month = system.today().month() < 10 ? '0' + String.valueOf(system.today().month()) : String.valueOf(system.today().month());
        String result = day + '/' + month + '/' + system.today().year();
        
        EtatWebService__c e = new EtatWebService__c(Name = 'ESW ' + result);
        
        SObjectType ewsGD = Schema.getGlobalDescribe().get('EtatWebService__c');
        Map<String, Schema.SObjectField> ewsFieldMap = ewsGD.getDescribe().fields.getMap();
        for(String f : ewsFieldMap.keySet()){
            if(ewsFieldMap.get(f).getDescribe().getType() == DisplayType.BOOLEAN &&
               f.contains('__c')){
                   try{
                       e.put(f, oldE.get(f));
                   } catch(Exception ex){
                   }
               }
        }
        insert e;
    }
}