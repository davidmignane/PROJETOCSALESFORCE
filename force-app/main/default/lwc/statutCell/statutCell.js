import { LightningElement, api } from 'lwc';

export default class StatutCell extends LightningElement {
    @api statut;
    @api iconName;
    @api iconClass;
    
    connectedCallback(){
        console.log('AJR dans StatutCell');
    }
}