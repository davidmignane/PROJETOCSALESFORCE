import { api, LightningElement } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import basePath from '@salesforce/community/basePath';
import backgroundImgHeader from '@salesforce/resourceUrl/PPRO_BackgroundHeaderHomePage';
import pictoFactureHome from '@salesforce/resourceUrl/PPRO_PictoFactureHome'; 
import pictoContratHome from '@salesforce/resourceUrl/PPRO_PictoContratHome'; 
import pictoConsoHome from '@salesforce/resourceUrl/PPRO_PictoConsoHome'; 

export default class PproLcpHomePage extends NavigationMixin (LightningElement) {
    @api backgroundStyle = `background-image: url(${backgroundImgHeader});background-size: cover;background-repeat: no-repeat;background-position: center;width:auto;`;
         pictoFactureHome = pictoFactureHome;
         pictoContratHome = pictoContratHome;
         pictoConsoHome = pictoConsoHome;

         handleClick(event){
            this.selectedButton = event.currentTarget.dataset.id;
            console.log('########## this.selectedButton '+this.selectedButton);
             this[NavigationMixin.Navigate]({
                type:'standard__webPage',
                attributes:{
                    url:basePath+'/'+this.selectedButton
                },
             });
         }
}