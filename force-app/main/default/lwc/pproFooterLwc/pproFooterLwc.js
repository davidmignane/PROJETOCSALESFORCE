import { LightningElement, api, wire } from 'lwc';
import SUEZ_RESSOURCES from '@salesforce/resourceUrl/PPRO_Suez_Assets';
import OdiveaLogo from '@salesforce/resourceUrl/odiveaLogo';
import OdiveaLogoLight from '@salesforce/resourceUrl/odiveaLogoLight';
import PPRO_Footer_Titre_Site from '@salesforce/label/c.PPRO_Footer_Titre_Site';


export default class PproFooterLwc extends LightningElement {
    @api footerMenuName;
    logoSuezFooter =  SUEZ_RESSOURCES + "/Logo-footer-suez-dsktop.png";
    titreSiteSuez=PPRO_Footer_Titre_Site;
    connectedCallback(){
          const currentUrl = window.location.href;
          if (currentUrl.toLowerCase().includes('odivea')) {
               this.logoSuezFooter =  OdiveaLogoLight;
            }
    }
}