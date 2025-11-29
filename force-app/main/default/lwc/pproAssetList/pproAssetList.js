import { LightningElement, wire, track, api } from 'lwc';
import getAccountsForUser from '@salesforce/apex/PPRO_AssetListController.getAccountsForUser';
import { NavigationMixin } from 'lightning/navigation';

export default class PproAssetList extends NavigationMixin(LightningElement) {
    @track accounts = [];
    @track account;
    @track assets = [];
    @track filteredAssets = [];

    @track jsonTracker = '';

    @wire(getAccountsForUser)
    wiredAssets({ error, data }) {
        if (data) {
            this.accounts = data;
            console.log('AMT liste des comptes concernés', data);
            this.accounts = [...data];
            this.jsonTracker = JSON.stringify(this.accounts);
            console.log('AMT jsonTracker', this.jsonTracker);
        }
    }

}