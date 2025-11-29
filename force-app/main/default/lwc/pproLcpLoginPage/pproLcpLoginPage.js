import { LightningElement, track } from 'lwc';
import authenticateUser from '@salesforce/apex/PPRO_LoginController.authenticateUser';
import BACKGROUND_IMAGE from '@salesforce/resourceUrl/PPRO_LoginPageBackground';
import SUEZ_RESSOURCES from '@salesforce/resourceUrl/PPRO_Suez_Assets';
import 	titleLoginPage from '@salesforce/label/c.PPRO_LoginTitle';
import 	errorLogin from '@salesforce/label/c.PPRO_login_page_error_login';
import 	pproAideLabel from '@salesforce/label/c.PPRO_login_page_label_aide';
import 	emailLabel from '@salesforce/label/c.PPRO_login_page_label_email';
import 	reste_connecteLabel from '@salesforce/label/c.PPRO_loping_page_reste_connecte';
import 	motdepassLabel from '@salesforce/label/c.PPRO_Login_page_lable_mdp';
import 	creerCompteLabel from '@salesforce/label/c.PPRO_login_page_label_creer_compte_btn';
import 	mdpoublieLabel from '@salesforce/label/c.PPRO_login_page_label_mdp_oublie';
import 	emailPlaceholder from '@salesforce/label/c.PPRO_Login_email_placeholder';
import 	mdpPlaceholder from '@salesforce/label/c.PPRO_Login_mdp_placeholder';
import 	btnPonnexion from '@salesforce/label/c.PPRO_login_connect_btn';
import { NavigationMixin } from 'lightning/navigation';
import { canShowExtraButtons } from 'c/pproUtility';


export default class LoginForm extends NavigationMixin(LightningElement) {
    @track showError = false;
    @track errorMessage = '';
    _backgroundImg =SUEZ_RESSOURCES+'/full-background-gradient-desktop.png';
    btntogglecss;
    label = {
        title: titleLoginPage,
        errorMessageValue: errorLogin,
        aideLabel: pproAideLabel,
        emailLoginLabel: emailLabel,
        loginStayConnectedLabel: reste_connecteLabel,
        loginPasswordLabel: motdepassLabel,
        mdpoublieLabel: mdpoublieLabel,
        btnCreerCompteLabel: creerCompteLabel,
        emailPlaceholder : emailPlaceholder,
        mdpPlaceholder : mdpPlaceholder,
        btnPonnexion : btnPonnexion
    }

    @track showExtraButtons = false;
    connectedCallback() {
        //forcer refresh de la page
     /*    window.addEventListener('popstate', (event) => {
        window.location.href = '/portailpro/login';
        });
 */
        canShowExtraButtons().then(result => {
        this.showExtraButtons = result;
        if(!this.showExtraButtons){
               const elem = this.template.querySelector(`[data-id="login-submit-bloc"]`);
               elem.classList.add('login-submit-bloc');
        }
    });
    
    }


    handleLogin(event) {
        event.preventDefault();
        const username = this.template.querySelector('input[name="username"]').value;
        const password = this.template.querySelector('input[name="password"]').value;
        const startUrl = '/espace-client'; // Changez cette URL selon vos besoins

        this.showError = false;
        this.errorMessage = '';

        if (!username || !password) {
            this.showError = true;
            this.errorMessage = 'Veuillez saisir votre nom d\'utilisateur et votre mot de passe.';
            return;
        }
        authenticateUser({ username, password, startUrl })
            .then(result => {
                if (result) {
                     window.location.href = result;
               
                } else {
                    this.showError = true;
                    this.errorMessage = 'Nom d\'utilisateur ou mot de passe incorrect.';
                }
            })
            .catch(error => {
                this.showError = true;
                this.errorMessage = 'Nom d\'utilisateur ou mot de passe incorrect.';
                //this.errorMessage = error.body.message || 'Impossible de se connecter pour le moment. Veuillez réessayer plus tard.';
                console.error('Erreur lors de la connexion:', error);
                this.handleError();
            });
    }

    togglePasswordVisibility() {
        const passwordInput = this.template.querySelector('input[name="password"]');
        if (passwordInput.type === 'password') {
            passwordInput.type = 'text';
        } else {
            passwordInput.type = 'password';
        }
    }
      get backgroundImg(){
        if(this._backgroundImg !== undefined){
            return `background-image: url(${this._backgroundImg});
            background-size: cover;background-repeat: no-repeat;background-position: center;`;
        }
       }
        handleError(){
            const elem = this.template.querySelector('.btn-showpassword');
            elem.classList.add('btn-showpassword_css');
            
            const inputGroup = this.template.querySelectorAll('.form-group');
            inputGroup.forEach(group => {
                const input = group.querySelector('input');
                input.style.border = '1px solid red';
            })
        }
      
    }