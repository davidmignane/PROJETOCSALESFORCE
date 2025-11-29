import { LightningElement, api, track, wire } from 'lwc';

export default class pproLcpMsgErrorPDS extends LightningElement {
    @track pds;
    @api message = 'Aucune donnée disponible';
    //AJR gérer ls msg via custom labels 
}