import {
    LightningElement,
    api,
    wire,
    track
} from 'lwc';
import {
    NavigationMixin
} from 'lightning/navigation';
import { CurrentPageReference } from 'lightning/navigation';

import getInit from '@salesforce/apex/PPRO_ContractManagementController.getInit';
import searchEF from '@salesforce/apex/PPRO_ContractManagementController.searchEF';
import detachOnEF from '@salesforce/apex/PPRO_ContractManagementController.detachOnEF';
import attachMonoOnEF from '@salesforce/apex/PPRO_ContractManagementController.attachMonoOnEF';
import requestAttachMulti from '@salesforce/apex/PPRO_ContractManagementController.requestAttachMulti';
import adminAction from '@salesforce/apex/PPRO_ContractManagementController.adminAction';

import ppro_CM_Card_Title from '@salesforce/label/c.ppro_CM_Card_Title';
import ppro_CM_Btn_ManageContracts from '@salesforce/label/c.ppro_CM_Btn_ManageContracts';
import ppro_CM_Modal_Title from '@salesforce/label/c.ppro_CM_Modal_Title';
import ppro_CM_Btn_Close from '@salesforce/label/c.ppro_CM_Btn_Close';
import ppro_CM_Tile_Add_Title from '@salesforce/label/c.ppro_CM_Tile_Add_Title';
import ppro_CM_Tile_Add_Desc from '@salesforce/label/c.ppro_CM_Tile_Add_Desc';
import ppro_CM_Tile_Detach_Title from '@salesforce/label/c.ppro_CM_Tile_Detach_Title';
import ppro_CM_Tile_Detach_Desc from '@salesforce/label/c.ppro_CM_Tile_Detach_Desc';
import ppro_CM_Btn_AddA1 from '@salesforce/label/c.ppro_CM_Btn_AddA1';
import ppro_CM_Btn_DetachD1 from '@salesforce/label/c.ppro_CM_Btn_DetachD1';
import ppro_CM_Label_ReferenceClient from '@salesforce/label/c.ppro_CM_Label_ReferenceClient';
import ppro_CM_Ref_Help from '@salesforce/label/c.ppro_CM_Ref_Help';
import ppro_CM_Ref_Format_Error from '@salesforce/label/c.ppro_CM_Ref_Format_Error';
import ppro_CM_Label_Identifiant from '@salesforce/label/c.ppro_CM_Label_Identifiant';
import ppro_CM_Label_CodePostal from '@salesforce/label/c.ppro_CM_Label_CodePostal';
import ppro_CM_Btn_Search from '@salesforce/label/c.ppro_CM_Btn_Search';
import ppro_CM_Btn_Back from '@salesforce/label/c.ppro_CM_Btn_Back';
import ppro_CM_Loading from '@salesforce/label/c.ppro_CM_Loading';
import ppro_CM_EFs_Title from '@salesforce/label/c.ppro_CM_EFs_Title';
import ppro_CM_Confirm_Detach_Title from '@salesforce/label/c.ppro_CM_Confirm_Detach_Title';
import ppro_CM_Confirm_Detach_Message from '@salesforce/label/c.ppro_CM_Confirm_Detach_Message';
import ppro_CM_Confirm_Attach_Title from '@salesforce/label/c.ppro_CM_Confirm_Attach_Title';
import ppro_CM_Confirm_Attach_Message from '@salesforce/label/c.ppro_CM_Confirm_Attach_Message';
import ppro_CM_Confirm_Request_Title from '@salesforce/label/c.ppro_CM_Confirm_Request_Title';
import ppro_CM_Confirm_Request_Message from '@salesforce/label/c.ppro_CM_Confirm_Request_Message';
import ppro_CM_Error_NoEF from '@salesforce/label/c.ppro_CM_Error_NoEF';
import ppro_CM_Error_Generic from '@salesforce/label/c.ppro_CM_Error_Generic';
import ppro_CM_Btn_Accept from '@salesforce/label/c.ppro_CM_Btn_Accept';
import ppro_CM_Btn_Refuse from '@salesforce/label/c.ppro_CM_Btn_Refuse';

export default class PproContractManagement extends NavigationMixin(LightningElement) {
    @api recordId;

  pageRef;
  params = {};

    label = {
        ppro_CM_Card_Title,
        ppro_CM_Btn_ManageContracts,
        ppro_CM_Modal_Title,
        ppro_CM_Btn_Close,
        ppro_CM_Tile_Add_Title,
        ppro_CM_Tile_Add_Desc,
        ppro_CM_Tile_Detach_Title,
        ppro_CM_Tile_Detach_Desc,
        ppro_CM_Btn_AddA1,
        ppro_CM_Btn_DetachD1,
        ppro_CM_Label_ReferenceClient,
        ppro_CM_Ref_Help,
        ppro_CM_Ref_Format_Error,
        ppro_CM_Label_Identifiant,
        ppro_CM_Label_CodePostal,
        ppro_CM_Btn_Search,
        ppro_CM_Btn_Back,
        ppro_CM_Loading,
        ppro_CM_EFs_Title,
        ppro_CM_Confirm_Detach_Title,
        ppro_CM_Confirm_Detach_Message,
        ppro_CM_Confirm_Attach_Title,
        ppro_CM_Confirm_Attach_Message,
        ppro_CM_Confirm_Request_Title,
        ppro_CM_Confirm_Request_Message,
        ppro_CM_Error_NoEF,
        ppro_CM_Error_Generic,
        ppro_CM_Btn_Accept,
        ppro_CM_Btn_Refuse,
    };

    MASK_PREFIX = '98-';
    MASK_DIGITS = 10;
    get refMaxLength() {
        return this.MASK_PREFIX.length + this.MASK_DIGITS;
    }

    @track modalOpen = false;
    @track mode = 'self';
    @track step = 'form';
    @track backofficeCaseNumber;
    @track backofficeCaseStatus;
    @track currentCaseId;
    @track actionType = 'A1';
    @track form = {
        referenceClient: '',
        identifiant: '',
        codePostal: ''
    };
    @track formError;
    @track isLoading = false;
    @track ef1 = null;
    @track efsList = [];
    @track confirmationTitle = '';
    @track confirmationMessage = '';
    @track isMulti = false;

    connectedCallback() {
        const url = new URL(window.location.href);
        //const caseId = url.searchParams.get('caseId') || url.searchParams.get('c__caseId');
        //c/ppro_FacturationPagethis.initialize(caseId);
    }

    // async initialize(caseId) {
    //     this.isLoading = true;
    //     try {
    //         const res = await getInit({
    //             caseId
    //         });
    //         if (res && res.backoffice) {
    //             this.currentCaseId = caseId;
    //             this.backofficeCaseNumber = res.backoffice.CaseNumber;
    //             this.backofficeCaseStatus = res.backoffice.Status;
    //             if (['Validée', 'Refusée'].includes(res.backoffice.Status)) {
    //                 this.mode = 'backoffice-status';
    //                 this.step = 'confirmation';
    //             } else {
    //                 this.mode = 'backoffice-actions';
    //                 this.step = 'choose';
    //             }
    //         } else {
    //             this.mode = 'self';
    //             this.step = 'choose';
    //         }
    //     } catch (e) {
    //         console.error('[INIT] ', e);
    //         this.formError = this.label.ppro_CM_Error_Generic.replace('{0}', 'INIT-001');
    //         this.mode = 'self';
    //         this.step = 'choose';
    //     } finally {
    //         this.isLoading = false;
    //     }
    // }

    // get isBackofficeStatus() {
    //     return this.mode === 'backoffice-status' && this.step === 'confirmation';
    // }
    // get isBackofficeActions() {
    //     return this.mode === 'backoffice-actions';
    // }
    // get isChooseAction() {
    //     return this.mode === 'self' && this.step === 'choose';
    // }
    get isForm() {
        return this.mode === 'self' && this.step === 'form';
    }
    get isConfirmation() {
        return this.mode === 'self' && this.step === 'confirmation';
    }

    openModal = () => {
        this.modalOpen = true;
    };
    closeModal = () => {
        this.modalOpen = false;
    };
    
    handleKeydown(event) {
        if (event.key === 'Escape') {
            event.preventDefault();
            this.closeModal();
        }
    }

    chooseA1 = () => {
        this.actionType = 'A1';
        this.step = 'form';
    };
    // chooseD1 = () => {
    //     this.actionType = 'D1';
    //     this.step = 'form';
    // };
    backToAction = () => {
        this.step = 'form';
        this.formError = null;
    };

    handleRefKeyDown = (event) => {
        const input = event.target;
        const caret = input.selectionStart;
        if ((event.key === 'Backspace' && caret <= this.MASK_PREFIX.length) || (event.key === 'Delete' && caret < this.MASK_PREFIX.length)) {
            event.preventDefault();
        }
    };
    handleRefInputChange = (event) => {
        let val = event.target.value || '';
        let digits = val.replace(/\D/g, '');
        digits = digits.replace(/^98/, '');
        digits = digits.slice(0, this.MASK_DIGITS);
        const masked = this.MASK_PREFIX + digits;
        event.target.value = masked;
        this.form = {
            ...this.form,
            referenceClient: masked
        };
        event.target.setCustomValidity('');
    };
    handleRefBlur = (event) => {
        const digitsAfter = (event.target.value || '').slice(this.MASK_PREFIX.length).replace(/\D/g, '');
        if (digitsAfter.length !== this.MASK_DIGITS) {
            event.target.setCustomValidity(this.label.ppro_CM_Ref_Format_Error);
            event.target.reportValidity();
        } else {
            event.target.setCustomValidity('');
        }
    };

    handleTextInputChange(event) {
        const {
            name,
            value
        } = event.target;
        this.form = {
            ...this.form,
            [name]: value ? value.trim() : ''
        };
        this.formError = null;
    }

    async handleSearch() {
        const refInput = this.template.querySelector('lightning-input[name="referenceClient"]');
        if (refInput) {
            this.handleRefBlur(refInput);
            if (!refInput.checkValidity()) {
                refInput.reportValidity();
                return;
            }
        }
        if (!this.form.identifiant || !this.form.codePostal) {
            this.formError = this.label.ppro_CM_Error_Generic.replace('{0}', 'FORM-001');
            return;
        }
        this.isLoading = true;
        this.formError = null;
        this.efsList = [];
        this.ef1 = null;
        try {
            const res = await searchEF({
                referenceClient: this.form.referenceClient,
                identifiant: this.form.identifiant,
                codePostal: this.form.codePostal
            });
            if (!res || !res.ef1) {
                this.formError = this.label.ppro_CM_Error_NoEF;
                return;
            }
            this.ef1 = res.ef1;
            this.efsList = res.efsList || [];
            if (this.actionType === 'D1') {
                await this.executeDetach();
            } else if (this.actionType === 'A1') {
                if ((this.efsList?.length || 0) > 1) {
                    this.isMulti = true;
                    await this.executeRequestMulti();
                } else {
                    this.isMulti = false;
                    await this.executeAttachMono();
                }
            }
        } catch (e) {
            console.error('[SEARCH] ', e);
            const msg = (e && e.body && e.body.message) ? e.body.message : this.label.ppro_CM_Error_Generic.replace('{0}', 'SRCH-500');
            this.formError = msg;
        } finally {
            this.isLoading = false;
        }
    }

    async executeDetach() {
        try {
            this.isLoading = true;
            const res = await detachOnEF({
                efId: this.ef1.Id
            });
            this.efsList = res?.efsList || this.efsList;
            this.confirmationTitle = this.label.ppro_CM_Confirm_Detach_Title;
            this.confirmationMessage = this.label.ppro_CM_Confirm_Detach_Message;
            this.step = 'confirmation';
        } catch (e) {
            console.error('[DETACH] ', e);
            this.formError = (e && e.body && e.body.message) ? e.body.message : this.label.ppro_CM_Error_Generic.replace('{0}', 'DET-500');
        } finally {
            this.isLoading = false;
        }
    }

    async executeAttachMono() {
        try {
            this.isLoading = true;
            const res = await attachMonoOnEF({
                efId: this.ef1.Id
            });
            this.efsList = res?.efsList || this.efsList;
            this.confirmationTitle = this.label.ppro_CM_Confirm_Attach_Title;
            this.confirmationMessage = this.label.ppro_CM_Confirm_Attach_Message;
            this.step = 'confirmation';
        } catch (e) {
            console.error('[ATTACH] ', e);
            this.formError = (e && e.body && e.body.message) ? e.body.message : this.label.ppro_CM_Error_Generic.replace('{0}', 'ATT-500');
        } finally {
            this.isLoading = false;
        }
    }

    async executeRequestMulti() {
        try {
            this.isLoading = true;
            await requestAttachMulti({
                efId: this.ef1.Id,
                identifiant: this.form.identifiant,
                referenceClient: this.form.referenceClient
            });
            this.confirmationTitle = this.label.ppro_CM_Confirm_Request_Title;
            this.confirmationMessage = this.label.ppro_CM_Confirm_Request_Message;
            this.step = 'confirmation';
        } catch (e) {
            console.error('[REQ-MULTI] ', e);
            this.formError = (e && e.body && e.body.message) ? e.body.message : this.label.ppro_CM_Error_Generic.replace('{0}', 'REQ-500');
        } finally {
            this.isLoading = false;
        }
    }

    async handleBackofficeAccept() {
        await this._runAdminAction('ACCEPTER');
    }
    async handleBackofficeRefuse() {
        await this._runAdminAction('REFUSER');
    }
    async _runAdminAction(action) {
        this.isLoading = true;
        try {
            const res = await adminAction({
                action,
                caseId: this.currentCaseId
            });
            this.backofficeCaseStatus = res?.caseStatus || this.backofficeCaseStatus;
            this.mode = 'backoffice-status';
            this.step = 'confirmation';
        } catch (e) {
            console.error('[ADMIN-ACTION] ', e);
            this.mode = 'backoffice-status';
            this.step = 'confirmation';
            this.backofficeCaseStatus = this.label.ppro_CM_Error_Generic.replace('{0}', (action === 'ACCEPTER' ? 'ADM-ACC-500' : 'ADM-REF-500'));
        } finally {
            this.isLoading = false;
        }
    }
}