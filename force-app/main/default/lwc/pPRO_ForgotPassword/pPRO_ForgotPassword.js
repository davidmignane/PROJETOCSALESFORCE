import { LightningElement, track } from 'lwc';
import forgotPassword from '@salesforce/apex/PPRO_LoginController.forgotPassword';
import BACKGROUND_IMAGE from '@salesforce/resourceUrl/PPRO_LoginPageBackground';

export default class pproLcpForgotPassword extends LightningElement {
    @track showSuccess = false;
    @track showError = false;
    @track successMessage = '';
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
                display: flex;
                justify-content: center;
                align-items: center;
            }
        `;
        document.head.appendChild(style);
    }

    handleReset(event) {
        event.preventDefault();

        const form = this.template.querySelector('form');
        const formData = new FormData(form);
        const username = formData.get('username');

        this.showSuccess = false;
        this.showError = false;
        this.successMessage = '';
        this.errorMessage = '';

        if (!username) {
            this.showError = true;
            this.errorMessage = 'Veuillez saisir votre nom d\'utilisateur.';
            return;
        }

        forgotPassword({ username: username })
            .then(result => {
                if (result) {
                    this.showSuccess = true;
                    this.successMessage = 'Si votre nom d\'utilisateur est valide, un e-mail de réinitialisation vous a été envoyé.';
                } else {
                    this.showError = true;
                    this.errorMessage = 'Une erreur est survenue. Veuillez vérifier votre nom d\'utilisateur et réessayer.';
                }
            })
            .catch(error => {
                this.showError = true;
                this.errorMessage = error.body.message || 'Impossible de réinitialiser le mot de passe pour le moment. Veuillez réessayer plus tard.';
                console.error('Erreur lors de la réinitialisation:', error);
            });
    }
}