/**
 * @description       : Desactivation des utilisateurs
 * @author            : Ariane TANGUY
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
public class BAT_DesactivationLicences implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{	
    
    public Integer nbrJoursUserInactif;
    public Boolean notificationOnly;
    
    public BAT_DesactivationLicences(Integer nb, Boolean n) {
        nbrJoursUserInactif = nb;
        notificationOnly = n;
    }
    
    public Database.querylocator start(Database.BatchableContext bc){
        
        // recuperation des demandes KO ou à envoyer vers odyssee
        String query = 'SELECT Id, email, Name, LastLoginDate ' +
            'FROM User ' +  
            'WHERE IsActive = TRUE ' +
            'AND Profile.Name != \'System Administrator\' ' + 
            'AND Profile.Name != \'AMOA\' ' + 
            'AND Profile.Name != \'Integration\' ' + 
            'AND Profile.Name != \'DataWizz\' ' + 
            'AND Profile.Name != \'Astro46\' ' + 
            'AND Profile.UserLicense.Name = \'Salesforce\'' + 
            'AND LastLoginDate < LAST_N_DAYS:' + (nbrJoursUserInactif - 1);
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<User> userList){
        
        if(notificationOnly){
            
            List<Messaging.SingleEmailMessage> emailList = new List<Messaging.SingleEmailMessage>();
            for(User u : userList){
                Date lastLoginDate = u.LastLoginDate.date();
                Integer nbJoursSansConnexion = lastLoginDate.daysBetween(system.today());
                if(nbJoursSansConnexion == nbrJoursUserInactif){
                    emailList.add(sendEmail(u));
                }
            }
            Messaging.sendEmail(emailList);
        } else {
            
            for(User u : userList){
                Date lastLoginDate = u.LastLoginDate.date();
                Integer nbJoursSansConnexion = lastLoginDate.daysBetween(system.today());
                if(nbJoursSansConnexion >= nbrJoursUserInactif){
                    u.isActive = false;
                }
            }
            database.update(userList, false);
        }
    }
    
    public void finish(Database.BatchableContext bc){
    }
    
    public static Messaging.SingleEmailMessage sendEmail(User u){
        
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        
        String[] toAddresses = new String[] {u.email};
        mail.setToAddresses(toAddresses);
        
        mail.setReplyTo('noreply@suez.com');
        mail.setSenderDisplayName('Equipe Support Suez');
        mail.setSubject('Notification avant désactivation');
        
        Integer nbJoursSansConnexion = u.LastLoginDate.day() - system.today().day();
        mail.setPlainTextBody('Bonjour ' + u.Name + ', \n\n' + 
                              'Vous ne vous êtes pas connecté(e) à l\'application ILIADE depuis ' + nbJoursSansConnexion + ' jours. \n' + 
                              'Sans connexion de votre part dans les 7 jours, votre compte sera désactivé. \n' + 
                              'Pour vous connecter : \n' + 
                              'https://iliade.my.salesforce.com/ \n\n' + 
                              'Bonne journée \n\n' + 
                              'Merci de ne pas répondre à ce mail');
        
        return mail;
    }
}