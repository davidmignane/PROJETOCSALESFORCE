import { LightningElement, wire, track, api } from 'lwc';
import getEFStatusForUser from '@salesforce/apex/PPRO_DataTableController.getEFStatusForUser';
import getAssetsByAccounts from '@salesforce/apex/PPRO_DataTableController.getAssetsByAccounts';
export default class ppro_DataTable extends LightningElement {

    typeEF;
    totalEF;
    accounts = [];
    assets = [];
    error;
    @api recordId = 'a05AU00000MRWMYYA5';// AJR juste pour tester  EF id

    @api showCommunFacturationHeader;
    @api showFactureDetails ;
    @api showAssetList ;
    // Appel initial pour récupérer les infos EF
    @wire(getEFStatusForUser)
    wiredEFStatus({ error, data }) {
        if (data) {
            this.typeEF = data.typeEF;
            this.totalEF = data.totalEF;
            this.accounts = data.accounts;

            // Extraire les Ids des comptes pour récupérer les assets
            const accountIds = this.accounts.map(acc => acc.Id);
            this.fetchAssets(accountIds);
        } else if (error) {
            this.error = error;
            console.log('Erreur EFStatus:', error);
        }
    }

    // Appel Apex pour récupérer les assets liés aux comptes
    fetchAssets(accountIds) {
        getAssetsByAccounts({ accountIds })
            .then(result => {
                this.assets = result;
                console.log('AJR test assets', this.assets);
            })
            .catch(error => {
                this.error = error;
                console.log('Erreur Assets:', error);
            });
    }
    connectedCallback(){
        this.showCommunFacturationHeader = true;
        console.log('AJR showFactureDetails', this.showFactureDetails);
    }
    
    handleSelection(event) {
            this.selectedAssetId = event.detail.assetId;
            console.log('AJR handleSelection', this.selectedAssetId);

            this.showFactureDetails = true;
            this.showAssetList = false;
            this.showCommunFacturationHeader = false;
        }

        

    handleStatusChange(event) {
        const status = event.detail.status;
        if (status === 'FINISHED' || status === 'ERROR') {
            const outputVariables = event.detail.outputVariables;
            console.log('AJR variables from flow');
           /* outputVariables.forEach(variable => {
                if (variable.name === 'diametre') {
                    this.diametre = variable.value;
                } if (variable.name === 'jsonPds') {
                    this.jsonPds = variable.value;
                   
                }
            });*/
        }
    }

}