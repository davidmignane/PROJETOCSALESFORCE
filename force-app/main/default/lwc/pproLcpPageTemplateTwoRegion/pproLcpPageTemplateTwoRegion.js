import { LightningElement } from 'lwc';
import SUEZ_RESSOURCES from '@salesforce/resourceUrl/PPRO_Suez_Assets';

/**
 * @slot header This is the header slot
 * @slot default This is the default slot
 * @slot footer This is the footer slot
 */

export default class pproLcpPageTemplateTwoRegion extends LightningElement {
   _backgroundImg =SUEZ_RESSOURCES+'/full-background-gradient-desktop.png';

    connectedCallback() {
        this.applyBackgroundImage();
    }

    applyBackgroundImage() {
        const style = document.createElement('style');
        style.innerHTML = `
            body {
                background-image: url(${this._backgroundImg});
                background-size: cover;
                background-position: center;
                height: 100%;
                margin: 0;
            }
        `;
        document.head.appendChild(style);

    }

    /*    get backgroundImg(){
        if(this._backgroundImg !== undefined){
            return `background-image: url(${this._backgroundImg});
            background-size: cover;background-repeat: no-repeat;background-position: center;`;
        }
    } */
}