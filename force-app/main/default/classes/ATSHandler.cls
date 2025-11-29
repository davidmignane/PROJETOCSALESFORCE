/**
 * @description       :  ATSHandler
 * @author            :  Amal Jridi
 * @group             : 
 * @last modified on  :  19/03/2025
 * @last modified by  :  Amal Jridi
 **/
public class ATSHandler{
    
    // Attributes passed back to the Flow
    public class fromFlow {
        
        @InvocableVariable
        public List<ATSCollectionPDS> inputATList;
    }
    
    // Attributes passed back to the Flow
    public class backToFlow {
        
        @InvocableVariable
        public List<ATSCollectionPDS> outputATSList ;
        
        @InvocableVariable
        public decimal nbATEnCours;
        
        @InvocableVariable
        public decimal nbRDVEnCours;
    }
    
    @InvocableMethod()
    public static List<backToFlow> serializeApex (List<fromFlow> ffList){
        // Loop through the inputs
        List<String> allEtatList = new List<String>();
        
        for(fromFlow f : ffList){
            if(f != NULL && f.inputATList != NULL){
                for(ATSCollectionPDS a : f.inputATList){
                    allEtatList.add(a.etatAT);
                }
            }
        }
        List<Transcodification__c> transcoEtatAT = [SELECT id, input1__c, output1__c
                                                    FROM Transcodification__c 
                                                    WHERE input1__c IN: allEtatList 
                                                    AND Type__c = 'ConvertisseurEtatATLibelles'];
       
        Map<String, String> etatMap = new Map<String, String>();
        for(Transcodification__c t : transcoEtatAT){
            etatMap.put(t.input1__c, t.output1__c);
        }
        
        List<backToFlow> bList = new List<backToFlow>();
        for(fromFlow f : ffList){
            List<ATSCollectionPDS> ATSList = new List<ATSCollectionPDS>();
            List<ATSCollectionPDS> allRDVEncoursList = new List<ATSCollectionPDS>();
            List<ATSCollectionPDS> allATSEncoursList = new List<ATSCollectionPDS>();
            
            if(f != null && f.inputATList != null){
                for(ATSCollectionPDS a : f.inputATList){
                    if(a != null ){
                        if (!(String.isBlank(String.valueOf(a.horodateCreationAT)))) {
                            Long daysBetweenATS = countDaysSince(a.horodateCreationAT);
                            if((a.etatAT <> 'C') && (a.etatAT <> 'X')  && (a.etatAT <> 'Annulé')&& (a.etatAT <> 'Finalisé') && daysBetweenATS > 0){
                                a.atEncours = true;
                                allATSEncoursList.add(a);
                            }else  { a.atEncours = false;}
                        }  
                        if (!(String.isBlank(String.valueOf(a.horodateRDVdebut)))) {
                            Long daysBetweenRDV = countDaysSince(a.horodateRDVdebut);
                            if((a.etatAT <> 'C') && (a.etatAT <> 'X')  && (a.etatAT <> 'Annulé')&& (a.etatAT <> 'Finalisé') && daysBetweenRDV <= 15 &&  daysBetweenRDV >= -30  ){
                                a.rdvEnCours = true;
                                allRDVEncoursList.add(a);
                            }else {
                                 a.rdvEnCours = false;
                            }    
                        }  
                        a.etatAT = etatMap.get(a.etatAT) != NULL ? etatMap.get(a.etatAT) : a.etatAT;
                    
                    }
                    if(a.atEncours == true ){
                        ATSList.add(a);
                    }
                }
            }

            backToFlow b = new backToFlow();
            b.outputATSList =   ATSList;
            b.nbATEnCours   =   allATSEncoursList.size();
            b.nbRDVEnCours  =   allRDVEncoursList.size();
            bList.add(b);
        }
        return bList;
    }
    
    public static Long countDaysSince(String dateString) {
       // Reformater la chaîne de la forme 'dd/MM/yyyy HH:mm:ss' en 'yyyy-MM-dd HH:mm:ss'
        DateTime dateReference = formatDateTime(dateString);
        // Date et heure actuelle
            DateTime dateActuelle = DateTime.now();
            // Calcul de la différence entre les deux dates
            Long differenceMilliseconds =  dateActuelle.getTime()- dateReference.getTime();
            // Conversion de la différence en jours, heures, minutes, secondes
            Long differenceDays = differenceMilliseconds / (1000 * 60 * 60 * 24);
        return  differenceDays; 
    }
    
     public static DateTime formatDateTime(String dateString) {
        try {
            // Séparer la date et l'heure
            String[] dateParts = dateString.split(' ');
            String[] dateElements = dateParts[0].split('/');
            String formattedDate = dateElements[2] + '-' + dateElements[1] + '-' + dateElements[0] + ' ' + dateParts[1];

            // Convertir en DateTime
            return DateTime.valueOf(formattedDate);
        } catch (Exception e) {
            System.debug('Erreur lors de la conversion de la date : ' + e.getMessage());
            return null;
        }
    }
}