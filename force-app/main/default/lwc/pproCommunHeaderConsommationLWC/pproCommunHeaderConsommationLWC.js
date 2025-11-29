import { LightningElement, api, track, wire } from 'lwc';
import getSiteDetails from '@salesforce/apex/PPRO_HandleConsommation.getSiteDetails';
/*import getSSRelatedToAccount from '@salesforce/apex/PPRO_HandleConsommation.getSSRelatedToAccount';*/
import backgroundImgHeader from '@salesforce/resourceUrl/PPRO_BackgroundHeaderConsommation';
import backgroundImgHeaderMobile from '@salesforce/resourceUrl/PPRO_BackgroundHeaderConsommationMobile';
import SeparateurHeaderConsommation from '@salesforce/resourceUrl/PPRO_SeparateurHeaderConsommation';


import { CurrentPageReference } from 'lightning/navigation';
const columns = [
    { label: 'Référence contrat', fieldName: 'PPRO_ODY_Compte_Id__c' },
    { label: 'Entité', fieldName: 'PPRO_AccountName__c' },
    { label: 'Nom/Adresse du site ', fieldName: 'PPRO_SiteAddress__c' },
    { label: 'Statut', fieldName: 'StatutService__c' },
    {
        type: "button", label: 'Sélectionner', initialWidth: 100, typeAttributes: {
            label: 'Sélectionner',
            name: 'Sélectionner',
            title: 'Sélectionner',
            disabled: false,
            value: 'Sélectionner',
            iconPosition: 'right',
            iconName:'utility:forward',
            variant:'base'
        }
    }
];
export default class pproCommunHeaderConsommationLWC extends LightningElement {
    @api showSiteName = false;
    @api selectedSiteId;

    //david  
    @track data;
    columns = columns;
    @api PageName = 'Consommation';

    //fin david 
    backgroundStyle = `background-image: url(${backgroundImgHeader});
    background-size: cover;background-repeat: no-repeat;background-position: center; 
    height:170px;`;
    SeparateurHeaderConsommation = SeparateurHeaderConsommation;
    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.recordId = currentPageReference.attributes.recordId;
        }
        this.handleGetPds();
    }

    connectedCallback() {
        const screenWith = window.innerWidth;
        if (screenWith <= 768){
            this.backgroundStyle = `background-image: url(${backgroundImgHeaderMobile});background-size: cover;background-repeat: no-repeat;background-position: center;`;
        }
        this.handleGetPds();
        //this.handleGetSS();
    }

    handleGetPds() {
        getSiteDetails({
            pdsId: this.recordId
        })
            .then((result) => {
                if (result) {
                    try {
                        this.siteName = result;
                    } catch (err) {
                        console.log('AJR Erreur de récupération du nom du site :', err);
                    }
                } else {
                    console.log('AJR Réponse vide de Apex');
                }
            })
            .catch((error) => {
                console.log('AJR Erreur lors de l’appel Apex :', error);
            });
    }
   /* handleGetSS() {
        getSSRelatedToAccount()
            .then((result) => {
                 console.log('AJR Erreur de récupération du nom du site :', result);
                if (result) {
                    try {
                        this.data = result.map((row,index)=>({
                            ...row,
                            _rowClass: index % 2 === 0 ? 'row-even' : 'row-odd'
                        }));
                        console.log('AJR Erreur de récupération du nom du site this.data:', JSON.stringify(this.data));
                        //this.data = result;
                    } catch (err) {
                        console.log('AJR Erreur de récupération du nom du site :', err);
                    }
                } else {
                    console.log('AJR Réponse vide de Apex');
                }
            })
            .catch((error) => {
                console.log('AJR Erreur lors de l’appel Apex :', error);
            });
    }*/
}