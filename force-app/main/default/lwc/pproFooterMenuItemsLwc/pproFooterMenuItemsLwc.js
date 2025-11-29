import { api, LightningElement } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import basePath from '@salesforce/community/basePath';

export default class pproFooterMenuItemsLwc extends NavigationMixin (LightningElement) {
     /**
     * The NavigationMenuItem from the Apex controller,
     * contains a label and a target.
     */
    @api item = {};

    href = '#';

    isNotGestionCookies=true;

    /**
     * The PageReference object used by lightning/navigation
     */
    pageReference;

    connectedCallback() {
        const { type, target, defaultListViewId } = this.item;
        /*  target fixé à 'https://www.cookiebot.com' pour la gestion des cookies */
         if(target ==='https://www.cookiebot.com'){
            this.href='javascript:Cookiebot.renew()';
            this.isNotGestionCookies=false;
         }
        else if (type === 'SalesforceObject') {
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
       
        evt.stopPropagation();
        evt.preventDefault();
        if (this.pageReference) {
            window.location.href = this.pageReference.attributes.url;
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
    }
}