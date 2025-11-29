import { LightningElement, track, api } from 'lwc';
import updateBankAccount from '@salesforce/apex/PPRO_InfoBancaireController.updateBankAccount';
 import getBankInfo from '@salesforce/apex/PPRO_InfoBancaireController.getBankInfo';
import SUEZ_RESSOURCES from '@salesforce/resourceUrl/PPRO_Suez_Assets';
import {getMarqueConfig} from  'c/pproUtility';

export default class pproLcpInfosBancaires extends LightningElement {
    editbtn = SUEZ_RESSOURCES + "/edit-btn.svg";
    @track oldTitulaire = '';
    @track oldIban = '';
    placeTitulaire = 'Renseignez un nom et prénom';
    placeholderIban ='Renseignez le numéro de compte bancaire';
    @api recordId;
    @track updateMode = false;
    @track isIbanValid = null;
    @track isTitulaireValid = null;

    @track titulaireFieldClass = "input-edit-field"
    @track ibanFieldClass = "input-edit-field"
    @track ibanErrorMessage = "IBAN invalide";
    @track titulaireErrorMessage = "Titulaire invalide (lettres uniquement, min 2 caractères)";
     iban = '';
     titulaire = '';
    
    @track isLoading = false;
    @track erreurTechnique =false;
    errorMessage="Information non disponible";
   
    connectedCallback() {
        this.handleConfigData();
        this.getBankInfoBancaire();
    }

    handleTitulaireChange(event) {
        console.log('Titulaire changed to ' + event.target.value);
        this.titulaire = event.target.value;
        this.isTitulaireValid = this.validateTitulaire();
    }

    handleIbanChange(event) {
        this.iban = event.target.value;
        this.isIbanValid = this.validateIban(this.iban);
    }

    validateIban(inputIban) {
        this.ibanFieldClass = 'input-edit-field';

        if (!inputIban) {
            this.ibanFieldClass = 'error-input';
            return false;
        }

        let raw = inputIban.replace(/\s+/g, '').toUpperCase();

        if (!/^[A-Z]{2}\d{2}[A-Z0-9]{10,30}$/.test(raw)) {
            this.ibanFieldClass = 'error-input';
            return false;
        }

        const rearranged = raw.slice(4) + raw.slice(0, 4);
        let numeric = '';
        for (const ch of rearranged) {
            if (ch >= 'A' && ch <= 'Z') numeric += (ch.charCodeAt(0) - 55).toString();
            else numeric += ch; 
        }

        let remainder = 0;
        for (let i = 0; i < numeric.length; i += 7) {
            const part = remainder.toString() + numeric.slice(i, i + 7);
            remainder = parseInt(part, 10) % 97;
        }

        if (remainder === 1) {
            this.ibanFieldClass = 'input-edit-field';
            return true;
        } else {
            this.ibanFieldClass = 'error-input';
            return false; 
        }
    }


    validateTitulaire() {
        this.titulaireFieldClass = "input-edit-field";
        const regex = /^[A-Za-zÀ-ÖØ-öø-ÿ\s'-]{2,}$/;

        if (!this.titulaire.trim()) {
            this.titulaireFieldClass = 'error-input';
            return false;
        } else if (!regex.test(this.titulaire.trim())) {
            this.titulaireFieldClass = 'error-input';
            return false;
        }

        this.titulaireFieldClass = "input-edit-field";
        return true;
    }

    get isIbanInvalid() {
        return this.isIbanValid === false;
    }
    get isTitulaireInvalid() {
        return this.isTitulaireValid === false;
    }

    async handleValidation() {

        this.isIbanValid = this.validateIban(this.iban);
        this.isTitulaireValid = this.validateTitulaire();

        if (!this.isIbanValid || !this.isTitulaireValid) {
            return;
        }


        this.isLoading = true; // Show spinner

        try {
            // Call the Apex method with the input values
            const result = await updateBankAccount({ iban: this.iban, titulaire: this.titulaire, recordId: this.recordId });
            this.successMessage = 'Mise à jour du compte bancaire réussie ! Réponse: ' + result;
           
           
            let test = JSON.parse(result);
            //console.error('Mise à jour du compte bancaire réussie ! Réponse test: ' + result.output.codeRetour);
            if(test.cmRcliModBanc.output.codeRetour=== "0"){
                this.ibanErrorMessage="Vérifiez que l’IBAN est correctement saisi et qu’il fait partie de la zone SEPA";
                this.oldIban = this.iban;
                this.oldTitulaire = this.titulaire;
            }
            else {
                 this.iban= this.masquerIBAN (this.iban);
                 this.oldIban = this.masquerIBAN (this.iban);
                 this.oldTitulaire = this.titulaire;
                //this.titulaire= (result.output.iban)?result.output.identite:'';
            }


        } catch (error) {
            console.error('Erreur lors de la mise à jour du compte bancaire:', JSON.stringify(error));
            this.errorMessage = 'Erreur lors de la mise à jour du compte bancaire: ' + this.getErrorMessage(error);

        } finally {
            this.isLoading = false; // Hide spinner
            this.updateMode = false;
        }
    }

    // Helper to extract error message from the Apex exception
    getErrorMessage(error) {
        if (error && error.body && error.body.message) {
            return error.body.message;
        } else if (typeof error === 'string') {
            return error;
        }
        return 'Une erreur inconnue est survenue.';
    }


    activateUpdate(event) {
        this.updateMode = true;
        this.titulaire = '';
        this.iban = '';
        this.titulaire = '';
        this.iban = '';
    }

    cancelUpdate(event) {
        this.updateMode = false;
        this.titulaire = this.oldTitulaire;
        this.iban = this.oldIban;
        this.titulaire = this.oldTitulaire;
        this.iban = this.oldIban;
        this.isIbanValid = null;
        this.isTitulaireValid = null;
        this.ibanFieldClass = 'input-edit-field';
        this.titulaireFieldClass = 'input-edit-field';
    }
    async  getBankInfoBancaire() {
        try {
                
                const result =  await getBankInfo({ idContrat: this.recordId });
                console.log('######## json  result '+JSON.stringify(result));
                if(result !== undefined && result !== null){
                        if(result.codeRetour === '00' && result.msgRetour === 'OK'){
                                const contratPro =  result.contratPro[0];
                                this.iban= this.masquerIBAN (contratPro.iban);
                                this.titulaire= (contratPro.iban)?contratPro.identite:'';
                                this.oldTitulaire =(contratPro.iban)?contratPro.identite:'';
                                this.oldIban =this.masquerIBAN (contratPro.iban);
    

                        }
                        else {
                            console.log('### else ');
                          this.erreurTechnique =true;
                        }
                }
        } catch (error) {
            //console.log('####### result '+JSON.stringify(result));
            console.log('####### error 1'+JSON.stringify(error)); 
            this.erreurTechnique =true;
        }
    }

    masquerIBAN(iban){
        if(!iban || typeof iban !== 'string' || iban.trim() === '' ){
             return '';
        }
        const prefix = iban.slice(0, 4);  
        const suffix = iban.slice(-2);    
        const middle = '*'.repeat(iban.length - 6);
        return prefix + middle + suffix;
    }

    handleConfigData(){
        getMarqueConfig()
        .then(result => {
            this.brandData = result;
            console.log('####### handleConfigData '+JSON.stringify(this.brandData));
        })
        .catch(error => {})
    }
    


   
}