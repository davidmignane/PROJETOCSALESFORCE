import { LightningElement, api, track, wire } from 'lwc';
import backgroundImgHeader from '@salesforce/resourceUrl/PPRO_BackgroundHeaderFacturation';
import backgroundImgHeaderMobile from '@salesforce/resourceUrl/PPRO_BackgroundHeaderFactureMobile';

export default class pproCommunHeaderByObject extends LightningElement {
    @api showSiteName = false;

    // AJR params from community
    @api backgroundImageUrl;        // Image desktop
    @api backgroundImageMobileUrl;  // Image mobile
    @api pageName;
    backgroundStyle;

/*
    backgroundStyle = `background-image: url(${backgroundImgHeader});
    background-size: cover;background-repeat: no-repeat;background-position: center; 
    height:170px;width:auto;`;  

    connectedCallback(){
        const screenWith = window.innerWidth;
            if (screenWith <= 768){
                this.backgroundStyle = `background-image: url(${backgroundImgHeaderMobile});background-size: cover;background-repeat: no-repeat;background-position: center;width:auto;`;
            }
    }*/

    //AJR         
    connectedCallback() {
        const screenWidth = window.innerWidth;
        const imageUrl = screenWidth <= 768 ? this.backgroundImageMobileUrl : this.backgroundImageUrl;

        this.backgroundStyle = `background-image: url(${imageUrl});
            background-size: cover;
            background-repeat: no-repeat;
            background-position: center;
            height: 170px;
            width: auto;`;
    }

}