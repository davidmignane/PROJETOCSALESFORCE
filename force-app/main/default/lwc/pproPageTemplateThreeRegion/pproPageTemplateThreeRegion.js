import { LightningElement } from 'lwc';
import SUEZ_RESSOURCES from '@salesforce/resourceUrl/PPRO_Suez_Assets';


/**
 * @slot header This is the header slot
 * @slot footer This is the footer slot
 * @slot principal This is the default slot
 */
export default class pproPageTemplateThreeRegion extends LightningElement {
    _backgroundImg =SUEZ_RESSOURCES+'/full-background-gradient-desktop.png';

    connectedCallback() {
        this.applyBackgroundImage();
    }

    applyBackgroundImage() {
        this.template.host.style.backgroundImage = `url(${this._backgroundImg})`;
        this.template.host.style.backgroundSize = 'cover';
        this.template.host.style.backgroundPosition = 'center';
        this.template.host.style.backgroundRepeat = 'no-repeat';
    }
}