import { LightningElement, api, wire } from 'lwc';
import PPRO_ImageFactures from "@salesforce/resourceUrl/PPRO_ImageFactures";
import PPRO_ImageConsommations from "@salesforce/resourceUrl/PPRO_ImageConsommations";
import PPRO_ImageContrat from "@salesforce/resourceUrl/PPRO_ImageContrat";
import SeparateurHeaderConsommation from '@salesforce/resourceUrl/PPRO_SeparateurHeaderConsommation';
import getContractInfos from '@salesforce/apex/PPRO_HandleContrats.getContractInfos';
/* import { CurrentPageReference } from 'lightning/navigation';
 */
export default class pproHeaderCmpByObject extends LightningElement {
    @api backgroundImageUrl;        // nom de la Static Resource desktop
    @api backgroundImageMobileUrl;  // nom de la Static Resource mobile
    @api headerTitle;
    @api pageName;
    @api staticRessourceName;
    @api showSiteName;
    @api siteName;
    @api recordId;
    baseimageUrl;
    backgroundStyle;
    SeparateurHeaderConsommation = SeparateurHeaderConsommation;

   /*  @wire(CurrentPageReference)
    setCurrentPageReference(currentPageReference) {
        if (this.showSiteName) {

            const urlParams = new URLSearchParams(window.location.search);
            this.siteName = urlParams.get('siteName');
            console.log('AJR afficher le nom:', this.siteName);

            if (currentPageReference) {
            this.siteName = currentPageReference.state?.recordName;
            console.log('AJR afficher le nom:', this.siteName);
            }
        }
    } */

    connectedCallback() {   
        const urlParams = new URLSearchParams(window.location.search);
        this.siteName = urlParams.get('siteName');
        console.log('AJR afficher le nom:', this.pageName);
        this.recordId = urlParams.get('recordId');

        // Affichage de l'image background
        const screenWidth = window.innerWidth;
        switch (this.pageName) {
            case 'Consommations':
                this.baseimageUrl = PPRO_ImageConsommations;
                console.log('AJR image consommation:', this.baseimageUrl);
                break;
            case 'Factures':
                this.baseimageUrl = PPRO_ImageFactures;
                console.log('AJR image factures:', this.baseimageUrl);
                break;
            case 'Contrat':
                this.handleContactDetails();
                this.baseimageUrl = PPRO_ImageContrat;
                console.log('AJR image contrat:', this.baseimageUrl);
                break;
            default:
                this.baseimageUrl = PPRO_ImageFactures;
                break;
        }
        // Construction de l'URL vers la Static Resource
        const imageUrl = this.baseimageUrl + "/PPRO_Images" + this.pageName + "/" + this.backgroundImageUrl + ".png";
        // Application du style
        this.backgroundStyle = `background-image: url(${imageUrl});
            background-size: cover;
            background-repeat: no-repeat;
            background-position: center;
            height: 170px;
            width: auto;`;
    }

    handleContactDetails() {
        getContractInfos({
            assetId: this.recordId
        })
        .then((result) => {
            if (result) {
                console.log('result', result);
                try {
                    this.siteName = '98-' + result.odyCompteId + ' - ' + this.siteName;
                } catch (err) {
                    console.error('GMA Erreur de parsing JSON :', err);
                }
            } else {
                console.error('GMA Réponse vide de Apex');
            }
        })
        .catch((error) => {
            console.error('GMA Erreur lors de l’appel Apex :', error);
        });
    }
}