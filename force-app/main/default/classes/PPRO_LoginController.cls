public class PPRO_LoginController {

    @AuraEnabled
    public static String authenticateUser(String username, String password, String startUrl) {
        System.debug('*** Début de authenticateUser');
        System.debug('*** Paramètres reçus : username=' + username + ', password=' + password + ', startUrl=' + startUrl);

        try {
            // Tente de se connecter avec les informations d'identification fournies
            PageReference pageRef = Site.login(username, password, startUrl);

            // Enregistre le résultat de l'opération de connexion
            System.debug('*** Résultat de Site.login() : ' + pageRef);
            
            // Retourne l'URL de la page si la connexion a réussi
            if (pageRef != null) {
                return pageRef.getUrl();
            } else {
                // Si le résultat est nul, lève une exception
                throw new AuraHandledException('Invalid username or password');
            }
        } catch (Exception e) {
            // Enregistre l'exception pour le débogage
            System.debug('*** Exception levée lors de l\'authentification : ' + e.getMessage());
            
            // Lève une exception gérée par Aura
            throw new AuraHandledException('Invalid username or password');
        }
    }

    @AuraEnabled
    public static Boolean forgotPassword(String username) {
        System.debug('*** Début de forgotPassword');
        System.debug('*** Paramètre reçu : username=' + username);

        try {
            // Tente d'envoyer un e-mail de réinitialisation de mot de passe
            Boolean result = Site.forgotPassword(username);
            
            // Enregistre le résultat de l'opération
            System.debug('*** Résultat de Site.forgotPassword() : ' + result);
            
            // Retourne le résultat
            return result;
        } catch (Exception e) {
            // Enregistre l'exception pour le débogage
            System.debug('*** Exception levée lors de la réinitialisation de mot de passe : ' + e.getMessage());
            
            // Lève une exception gérée par Aura
            throw new AuraHandledException('Invalid username or password');
        }
    }
}