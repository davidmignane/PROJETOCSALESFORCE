import { LightningElement, api, track, wire } from 'lwc';
import backgroundImgHeader from '@salesforce/resourceUrl/PPRO_BackgroundHeaderFacturation';
import backgroundImgHeaderMobile from '@salesforce/resourceUrl/PPRO_BackgroundHeaderFactureMobile';

export default class pproCommunHeaderFacturationLWC extends LightningElement {
    @api showSiteName = false;
    backgroundStyle = `background-image: url(${backgroundImgHeader});
    background-size: cover;background-repeat: no-repeat;background-position: center; 
    height:170px;width:auto;`;  

    connectedCallback(){
        const screenWith = window.innerWidth;
            if (screenWith <= 768){
                this.backgroundStyle = `background-image: url(${backgroundImgHeaderMobile});background-size: cover;background-repeat: no-repeat;background-position: center;width:auto;`;
            }
        console.log('AJR dans lwc connectedcallback', this.showSiteName);
    }
}