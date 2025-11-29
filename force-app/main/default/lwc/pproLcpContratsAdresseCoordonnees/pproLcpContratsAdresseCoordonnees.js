import { LightningElement, track, api } from 'lwc';
import getContractInfos from '@salesforce/apex/PPRO_HandleContrats.getContractInfos';
import updateEFcoordonnees from '@salesforce/apex/PPRO_HandleContrats.updateEFcoordonnees';
import pencilIcon from '@salesforce/resourceUrl/PPRO_PencilIcon';
export default class pproLcpContratsAdresseCoordonnees extends LightningElement {
    @api recordId; 
    @track recordData = {};
    pencilIcon = pencilIcon;
    // ----- Adresse (read-only) -----
    @track numeroVoie ;
    @track nomVoie ;
    @track codePostal ;
    @track ville ;
    @track pays ;

    // ----- Coordonnées -----
    @track coordUpdateMode = false;

    @track mobile = '';
    @track otherPhone = '';
    @track landline = '';
    @track email = '';

    @track efId = '';
    @track addrComplement1 = '';
    @track addrComplement2 = '';
    @track addrComplement3 = '';
    @track addrComplement4 = '';
    @track insee = '';

    // placeholders (read-only state)
    get mobilePlaceholder() { return this.mobile || 'Renseignez un téléphone mobile'; }
    get otherPhonePlaceholder() { return this.otherPhone || 'Renseignez un téléphone'; }
    get landlinePlaceholder() { return this.landline || 'Renseignez un téléphone fixe'; }
    get emailPlaceholder() { return this.email || 'Renseignez une adresse e-mail'; }

    // field classes
    @track mobileFieldClass = 'input-edit-field';
    @track otherPhoneFieldClass = 'input-edit-field';
    @track landlineFieldClass = 'input-edit-field';
    @track emailFieldClass = 'input-edit-field';
    
    // validity getters (for error messages)
    get isMobileInvalid() { return this.mobileFieldClass === 'error-input'; }
    get isOtherPhoneInvalid() { return this.otherPhoneFieldClass === 'error-input'; }
    get isLandlineInvalid() { return this.landlineFieldClass === 'error-input'; }
    get isEmailInvalid() { return this.emailFieldClass === 'error-input'; }

    @track isLoading = false;
    isLoaded = false;


    connectedCallback() {
        // TODO: fetch real data
        console.log('AJR record id from lwc parent', this.recordId);
        // getAddressAndContacts({ recordId: this.recordId }).then(res => { ... });
        this.handleContactDetails();
        console.log('this.efId');
        console.log(this.efId);
    }
    handleContactDetails() {
            getContractInfos({
                assetId: this.recordId
            })
                .then((result) => {
                    if (result) {
                        console.log('result', result);
                        try {
                            this.numeroVoie =result.numeroVoie || '';;
                            this.nomVoie=result.nomVoie || '';;
                            this.codePostal=result.codePostal || '';;
                            this.ville= result.ville || '';;
                            this.pays=result.pays || '';;
                            this.mobile=result.mobile || '';;
                            this.otherPhone=result.otherPhone || '';;
                            this.landline=result.landline || '';;
                            this.email=result.email || '';;
                            this.efId = result.efId;
                            this.addrComplement1 = result.addrComplement1;
                            this.addrComplement2 = result.addrComplement2;
                            this.addrComplement3 = result.addrComplement3;
                            this.addrComplement4 = result.addrComplement4;
                            this.insee = result.insee;

                            this.recordData = {
                                numeroVoie: this.numeroVoie,
                                nomVoie: this.nomVoie,
                                codePostal: this.codePostal,
                                ville: this.ville,
                                pays: this.pays,
                                mobile: this.mobile,
                                otherPhone: this.otherPhone,
                                landline: this.landline,
                                email: this.email,
                                efId: this.efId,
                                addrComplement1: this.addrComplement1,
                                addrComplement2: this.addrComplement2,
                                addrComplement3: this.addrComplement3,
                                addrComplement4: this.addrComplement4,
                                insee: this.insee
                            };

                        } catch (err) {
                            console.log('AJR Erreur de parsing JSON :', err);
                        }
                    } else {
                        console.log('AJR Réponse vide de Apex');
                    }
                })
                .catch((error) => {
                    console.log('AJR Erreur lors de l’appel Apex :', error);
                });
      }
    // --- events
    activateCoordUpdate = () => { this.coordUpdateMode = true; }
    cancelCoordUpdate = () => {
        this.coordUpdateMode = false;
        // reset classes
        this.mobileFieldClass = this.otherPhoneFieldClass =
            this.landlineFieldClass = this.emailFieldClass = 'input-edit-field';
    }

    handleMobileChange = (e) => { this.mobile = e.target.value; this.validatePhone('mobile'); }
    handleOtherPhoneChange = (e) => { this.otherPhone = e.target.value; this.validatePhone('other'); }
    handleLandlineChange = (e) => { this.landline = e.target.value; this.validatePhone('landline'); }
    handleEmailChange = (e) => { this.email = e.target.value; this.validateEmail(); }

    // --- validators (simple)
    validatePhone(which) {
        const v = (which === 'mobile') ? this.mobile
            : (which === 'other') ? this.otherPhone
                : this.landline;

        const ok = !v || /^[\d\s+().-]{6,20}$/.test(v.trim()); // allow spaces, +, () etc.
        const cls = ok ? 'input-edit-field' : 'error-input';
        if (which === 'mobile') this.mobileFieldClass = cls;
        else if (which === 'other') this.otherPhoneFieldClass = cls;
        else this.landlineFieldClass = cls;

        return ok;
    }

    validateEmail() {
        const v = (this.email || '').trim();
        const ok = !v || /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(v);
        this.emailFieldClass = ok ? 'input-edit-field' : 'error-input';
        return ok;
    }

    async saveCoordonnees() {
        const ok =
            this.validatePhone('mobile') &
            this.validatePhone('other') &
            this.validatePhone('landline') &
            this.validateEmail();

        if (!ok) return;

        try {
            await updateEFcoordonnees({ assetId: this.recordId, mobile: this.mobile, otherPhone: this.otherPhone, landline: this.landline, email: this.email });
            console.error('Mise à jour des réussie !');
            this.coordUpdateMode = false;
        } catch (e) {
            console.error('Erreur lors de la mise à jour des coordonnées');
            console.error(e.getMessage());
            console.error(e);
        }
    }
    // AJR modifier adresse 
    @track isModalOpen = false;
    openModal() {
        console.log('AJR dans openModal adrese');
        this.isModalOpen = true;
    }


    renderedCallback() {
    const modal = this.template.querySelector('.slds-modal_medium');
    const backdrop = this.template.querySelector('.slds-backdrop');

    if (modal && !modal.classList.contains('moved')) {
        document.body.appendChild(modal);
        document.body.appendChild(backdrop);
        modal.classList.add('moved');
    }
}
    handleCloseModal (){
        console.log('retrieving contact details after update');
        this.handleContactDetails();
        this.isModalOpen = false;
    }
    closeModal() {
        this.isModalOpen = false;
    }
}