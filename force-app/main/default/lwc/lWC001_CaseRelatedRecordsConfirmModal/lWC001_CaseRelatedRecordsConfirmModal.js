import { LightningElement,api } from 'lwc';
import LightningModal from 'lightning/modal';
export default class LWC001_CaseRelatedRecordsConfirmModal extends LightningModal {

    handleClose() {
        this.close('close');
    }
    handleConfirm() {
        this.close('confirm');
    }
}