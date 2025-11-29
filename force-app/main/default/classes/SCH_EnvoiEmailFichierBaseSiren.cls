/**
 * @description       : 
 * @author            : siwar ben hamida
 * @group             : 
 * @last modified on  : 12-27-2024
 * @last modified by  : siwar ben hamida
**/
/*
 * To launch the schedulable : 
 * system.schedule('', new SCH_EnvoiEmailFichierBaseSiren());
*/

public class SCH_EnvoiEmailFichierBaseSiren implements Schedulable {
    @TestVisible
    private static Id IdraportMock;
    public void execute(SchedulableContext sc) {
        
        // Étape 1 : Récupérer l'ID du rapport
        String reportId;
        try {
            reportId =(IdraportMock == null)? [SELECT Id FROM Report WHERE DeveloperName = 'Rapport_hebdomadaire_Siret' LIMIT 1].Id: IdraportMock;
            System.debug('ID du rapport trouvé : ' + reportId);
        } catch (Exception e) {
            System.debug('Erreur lors de la récupération du rapport : ' + e.getMessage());
            return;
        }
        
        // Générer le lien du rapport
        String baseUrl = System.Url.getOrgDomainUrl().toExternalForm();
        String reportLink = baseUrl + '/' + reportId;
        
        // Envoyer l'email avec le lien du rapport
        sendEmailWithReportLink(reportLink);
    }
    
    private void sendEmailWithReportLink(String reportLink) {
        try {
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setReplyTo('noreply_iliade@suez.com');
            email.setSenderDisplayName('No Reply ILIADE');
            
            // Récupération des destinataires depuis un Label personnalisé
            String recipientEmail = Label.Recipient_Email_Address;
            List<String> emailAddresses = recipientEmail.split(',');
            for (Integer i = 0; i < emailAddresses.size(); i++) {
                emailAddresses[i] = emailAddresses[i].trim();
            }
            email.setToAddresses(emailAddresses);
            
            email.setSubject('ILIADE - Rapport hebdomadaire d\'enrichissement des SIRET');
            email.setHtmlBody('Bonjour,<br/><br/>Veuillez consulter le rapport de la semaine dernière en cliquant sur le lien ci-dessous :<br/><br/>'
                              + '<a href="' + reportLink + '">Accéder au rapport</a><br/><br/>Cordialement.');
            
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
            System.debug('Email envoyé avec succès.');
        } catch (Exception e) {
            System.debug('Erreur lors de l\'envoi de l\'email : ' + e.getMessage());
        }
    }
}