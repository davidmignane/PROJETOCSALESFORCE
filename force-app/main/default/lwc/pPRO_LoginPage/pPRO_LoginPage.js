import { LightningElement, track } from 'lwc';
import authenticateUser from '@salesforce/apex/PPRO_LoginController.authenticateUser';
import BACKGROUND_IMAGE from '@salesforce/resourceUrl/PPRO_LoginPageBackground';

export default class LoginForm extends LightningElement {
    @track showError = false;
    @track errorMessage = '';

    connectedCallback() {
        this.applyBackgroundImage();
    }

    applyBackgroundImage() {
        const style = document.createElement('style');
        style.innerHTML = `
            body {
                background-image: url(${BACKGROUND_IMAGE});
                background-size: cover;
                background-position: center;
                height: 100vh;
                margin: 0;
            }
        `;
        document.head.appendChild(style);
    }

    handleLogin(event) {
        event.preventDefault();
        const username = this.template.querySelector('input[name="username"]').value;
        const password = this.template.querySelector('input[name="password"]').value;
        const startUrl = '/portailpro/en-US/'; // Changez cette URL selon vos besoins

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
                this.errorMessage = error.body.message || 'Impossible de se connecter pour le moment. Veuillez réessayer plus tard.';
                console.error('Erreur lors de la connexion:', error);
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
}