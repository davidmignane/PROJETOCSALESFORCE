import { api, LightningElement, wire } from 'lwc';
import getContent from '@salesforce/apex/PPRO_ManagedContentController.getContent';
import basePath from '@salesforce/community/basePath';
import SUEZ_RESSOURCES from '@salesforce/resourceUrl/PPRO_Suez_Assets';
import SUEZ_RESSOURCES_SWITCH from '@salesforce/resourceUrl/PPRO_Suez_Assets_switch';
//import SUEZ_RESSOURCES_SWITCH from '@salesforce/resourceUrl/PPRO_Suez_Assets_switch';


export default class pproBannierePage extends LightningElement {
       // SuezWaterHeader = `background-image: url(${SuezWaterHeader}); background-size: cover; background-repeat: no-repeat; background-position: center;`;
        iconTelechargement = SUEZ_RESSOURCES + "/icon-telechargement.png";
        iconFileTextdownload = SUEZ_RESSOURCES + "/icon-file-text-download.png";
        iconTest = SUEZ_RESSOURCES_SWITCH + "/icon-download.png";
        iconHeadPhone = SUEZ_RESSOURCES + "/icon-headphone-customer-support.png";
        iconEmail = SUEZ_RESSOURCES + "/icon-email.png";
         
        @api contentId;
        @api iconImage;
        @api btn1;
        @api titlepage;
        @api contenu1;
        @api contenu2;
        @api brochure;
        excerpt;
        title;
        url;
        body;
        _imageUrl;

        _iconImage;

     get backgroundImg(){
    if(this._imageUrl !== undefined){
        return `background-image: url(${this._imageUrl});
        background-size: cover;background-repeat: no-repeat;background-position: center; 
        width:100%;
        height:auto;`;
        
      }
    } 
    get iconBanniere(){
        if(this._iconImage !== undefined){
            return this._iconImage;
         }
    } 

    @wire(getContent, {
        contentId: '$contentId',
        page: 0,
        pageSize: 1,
        language: 'en-US',
        filterby: ''
    })
    handleBcp({ data, error }) {
        if (data) {
           // console.log('####### json.string 1 '+JSON.stringify(data));
            this.title = data.title.value;
            this.body = '';
            this.error = undefined;
            this._imageUrl =  basePath + '/sfsites/c' + data.source.unauthenticatedUrl;
               
           // console.log('####### json.string  '+data.body.value);
        }
        if (error) {
            // console.log('##### contentId '+this.contentId);
            console.log('Error: ' + JSON.stringify(error));
        }
    } 
 
    
  @wire(getContent, {
        contentId: '$iconImage',
        page: 1,
        pageSize: 1,
        language: 'en-US',
        filterby: ''
    })
    results({ data, error }) {
        if (data) {
            this.title = data.title.value;
            this.body = '';
            this.error = undefined;
            this._iconImage =  basePath + '/sfsites/c' + data.source.unauthenticatedUrl;
        }
        if (error) {
             console.log('##### contentId '+this.contentId);
            console.log('Error: ' + JSON.stringify(error));
        }
    } 
 
   handleTelechargerPDF(event){
      let cmp = this.template.querySelector('c-ppro-telecharger-pdf');
      //console.log('##### cmp '+cmp);
      if(cmp){
         console.log('##### cmp  2'+cmp);
         cmp.nomBrochure= this.brochure;
         cmp.downloadBrochure();
      }
   }


}