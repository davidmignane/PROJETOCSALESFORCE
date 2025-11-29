import { api, LightningElement, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import basePath from '@salesforce/community/basePath';
import SUEZ_RESSOURCES from '@salesforce/resourceUrl/PPRO_Suez_Assets';
import { publish, MessageContext } from 'lightning/messageService';
import PPRO_BURGER_MENU_Channel from "@salesforce/messageChannel/PPRO_HangleSubHeaderToggleMessageChannel__c";

export default class pproSubHeaderItems extends NavigationMixin (LightningElement) {
    //static renderMode = "light"; // default is 'shadow'
       /**
         * The NavigationMenuItem from the Apex controller,
         * contains a label and a target.
         */
        @api item = {};
        @api isSelected = false;
    
        href = '#';

        showpicto = true;

        icon_house = SUEZ_RESSOURCES + '/house-icon.png';
        test=0;
        @track selectedId = null;
        @track selectedItem;

        @wire(MessageContext)
        messageContext;

        listElements =[];
    
        /**
         * The PageReference object used by lightning/navigation
         */
        pageReference;
    
        connectedCallback() {
            const { type, target, label, id, defaultListViewId } = this.item;
             this.showpicto = this.item.label.toLowerCase() ==='acceuil' || this.item.label.toLowerCase() === 'home' || this.item.target ==='/' ;
            if (type === 'SalesforceObject') {
                this.pageReference = {
                    type: 'standard__objectPage',
                    attributes: {
                        objectApiName: target
                    },
                    state: {
                        filterName: defaultListViewId
                    }
                };
            } else if (type === 'InternalLink') {
                this.pageReference = {
                    type: 'standard__webPage',
                    attributes: {
                        url: basePath + target
                    }
                };
            } else if (type === 'ExternalLink') {
                this.pageReference = {
                    type: 'standard__webPage',
                    attributes: {
                        url: target
                    }
                };
            }
            if (this.pageReference) {
                this[NavigationMixin.GenerateUrl](this.pageReference).then(
                    (url) => {
                        this.href = url;
                    }
                );
            }
        }
    
        handleClick(evt) {
            const selectedId = evt.currentTarget.dataset.id;
                    this.dispatchEvent(new CustomEvent('itemselected', {
                        detail: { id: selectedId },
                        bubbles: true,
                        composed: true
            }));
          const currentPath = window.location.pathname.replace(basePath, '');
            evt.stopPropagation();
            evt.preventDefault();
            if (this.pageReference) {
                this[NavigationMixin.Navigate](this.pageReference);
            } else {
                let message = `Navigation menu type "${
                    this.item.type
                }" not implemented for item ${JSON.stringify(this.item)}`;
                let note = new ShowToastEvent({
                    title: 'Error',
                    message: message,
                    variant: 'error'
                });
                this.dispatchEvent(note);
            }
            const payload = {};
            publish(this.messageContext, PPRO_BURGER_MENU_Channel, payload);

        }
        get ishomePage(){
            this.showpicto = this.item.label.toLowerCase() ==='accueil' || this.item.label.toLowerCase() === 'home' || this.item.target ==='/' ;
            return (this.showpicto) ?'showImg':'hideImg';
        }
        
       get computedClass() {
            return this.isSelected ? 'profile-item profil' : 'profile-item';
      }
}