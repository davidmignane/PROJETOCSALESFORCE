import LightningModal from 'lightning/modal';

export default class pproContractManagementModal extends LightningModal {
    // Define properties to manage steps and form data
    currentStep = 'choix';
    action = '';
    referenceClient = '';
    identifiant = '';
    codePostal = '';
    confirmationMessage = '';

    handleChoix(event) {
        this.action = event.detail.value;
        this.currentStep = 'formulaire';
    }

    handleInputChange(event) {
        const field = event.target.name;
        this[field] = event.target.value;
    }

    handleSubmitForm() {
        // Simulate validation and transition
        if (this.referenceClient && this.identifiant && this.codePostal) {
            this.confirmationMessage = this.action === 'ajouter' ?
                'VOTRE NOUVEAU CONTRAT A BIEN ÉTÉ AJOUTÉ' :
                'VOTRE OU VOS CONTRATS ONT BIEN ÉTÉ DÉTACHÉS';
            this.currentStep = 'confirmation';
        }
    }

    handleClose() {
        this.close('fermer');
    }

    get isStepChoix() {
        return this.currentStep === 'choix';
    }
    get isStepFormulaire() {
        return this.currentStep === 'formulaire';
    }
    get isStepConfirmation() {
        return this.currentStep === 'confirmation';
    }
    get isStepValidation() {
        return this.currentStep === 'validation';
    }

    get choixOptions() {
    return [
        { label: 'Ajouter un contrat', value: 'ajouter' },
        { label: 'Détacher un contrat', value: 'detacher' }
    ];
}
}