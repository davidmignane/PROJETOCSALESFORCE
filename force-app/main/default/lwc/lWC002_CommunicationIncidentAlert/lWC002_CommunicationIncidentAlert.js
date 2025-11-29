import { LightningElement, wire ,track } from 'lwc';
import getIncidents from '@salesforce/apex/CommunicationIncidentAlert_Controller.getCommunicationIncidents';


export default class LWC002_CommunicationIncidentAlert extends LightningElement {

    Message;
    @track showMessage=false;

    @wire(getIncidents)
    wiredMetadata({ error, data }) {
        if (data) {
            if(data.showAlert){
                this.Message=data.alert;
                this.showMessage=true;
            }else{
                this.showMessage=false;
            }
        } else if (error) {
            console.error('Error fetching custom metadata', error);
        }
    }
}