import { api, LightningElement } from 'lwc';
import LightningModal from 'lightning/modal';


export default class pproShowMessage extends  LightningModal {
    @api content;
    
    closeModal() {
        this.close('okay');
    }   
}