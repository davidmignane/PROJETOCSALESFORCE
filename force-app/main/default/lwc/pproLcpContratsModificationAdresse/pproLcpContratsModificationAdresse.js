import { api, LightningElement, track, wire } from 'lwc';
import SUEZ_RESSOURCES from '@salesforce/resourceUrl/PPRO_Suez_Assets';
import getCities from '@salesforce/apex/RapController.getCities';
import getStreets from '@salesforce/apex/RapController.getStreets';
import addVerifyAddress from '@salesforce/apex/RapController.addVerifyAddress';
import getCountryList from '@salesforce/apex/RapController.getCountryList';

export default class PproLcpContratsModificationAdresse extends LightningElement {
    
    DEFAULTCOUNTRY = 'France';
    DEFAULTINPUTCOUNTRY = 'France';
    get paysPlaceholder() { return this.recordData.pays || 'Renseignez un téléphone mobile'; }


    _recordData = {};
    @api
    get recordData() { return this._recordData; }
    set recordData(value) { this._recordData = value || {}; }

    @track recordToUpdate = {};
    @track countryList = []

    iconInformation = SUEZ_RESSOURCES + "/icon-information.png";
    editbtn = SUEZ_RESSOURCES + "/edit-btn.png";
    @track coordUpdateMode =false;


    async connectedCallback() {
        console.log('recordData in address modification', this.recordData);
        this.recordToUpdate = {...this.recordData};
        const response = await getCountryList();
        console.log('country list', response);
        const countries = JSON.parse(response);
        console.log('countries', countries);
        this.countryList = Object.keys(countries)?.map((key) => {
        const str= normalizeString(countries[key] );
        const strInputPays = normalizeString(this.inPays);
            if(str === strInputPays){ 
                this.DEFAULTINPUTCOUNTRY = countries[key];
            }
            return { label:countries[key], value:countries[key]};
        });
        console.log('country list for combobox', this.countryList);

        

    }


}