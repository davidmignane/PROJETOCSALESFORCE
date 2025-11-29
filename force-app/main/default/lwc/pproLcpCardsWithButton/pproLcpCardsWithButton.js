import { api, LightningElement, wire, track } from 'lwc';
import { getContent } from 'experience/cmsDeliveryApi';
import siteId from '@salesforce/site/Id';
import basePath from '@salesforce/community/basePath';
import SUEZ_RESSOURCES from '@salesforce/resourceUrl/PPRO_Suez_Assets';
import SUEZ_RESSOURCES_SWITCH from '@salesforce/resourceUrl/PPRO_Suez_Assets_switch';
import { canShowExtraButtons } from 'c/pproUtility';


export default class pproLcpCardsWithButton extends LightningElement {
    @api bloc1;
    @api blocTexte2;
    @api btn1;
    @api btn2;
    @api couleurButton;
    @api couleurBloc;
    @api couleurTextbtn;
    @api couleurFondbtn;
    @api couleurTexte;
    @api iconBouton;
    @api brochureKeyId;
    @api iconBoutonContacterNous;
    brochure = { url: '', name: '' };
    @track showExtraButtons = false;

    iconTelechargement = SUEZ_RESSOURCES + "/icon-telechargement.png";
    iconTelechargementWhite = SUEZ_RESSOURCES + "/icon-download-white.png";
    iconTelechargementBlack = SUEZ_RESSOURCES_SWITCH + "/icon-download-black.png";
    IconTelechargementBro = SUEZ_RESSOURCES + "/icon-file-text-download.png";
    iconTest = SUEZ_RESSOURCES_SWITCH + "/icon-dowload.png"; 
    
    connectedCallback(){
        canShowExtraButtons().then(result => {
        this.showExtraButtons = result;
      });
      const elem = this.template.querySelector(`[data-id="bloc"]`)
      console.log('#### connected callaback '+elem);
      
    }
    renderedCallback(){
          const elem = this.template.querySelector(`[data-id="bloc"]`);
          elem.style.backgroundColor = this.couleurBloc;
          const btn2 = this.template.querySelector(`[data-id="bnt-style2"]`);
          btn2.style.color = this.couleurTextbtn;
          btn2.style.backgroundColor = this.couleurFondbtn;
          let boutonContacterNous = this.template.querySelector(`[data-id="bnt-style1"]`);
          if(boutonContacterNous){
              boutonContacterNous.style.backgroundColor = this.couleurFondbtn;
              boutonContacterNous.style.color = this.couleurTextbtn;
          }
        
          const titre_1 = this.template.querySelector(`[data-id="titreId-1"]`);
          titre_1.style.color = this.couleurFondbtn;
          const titre_2 = this.template.querySelector(`[data-id="titreId-2"]`);
          titre_2.style.color = this.couleurFondbtn;
    }
  
   get  iconBtn(){
        if(this.iconBouton){
          return SUEZ_RESSOURCES_SWITCH +"/"+ this.iconBouton+'.png';
        } 
    }
    get iconContacterNous(){
       if (this.iconBoutonContacterNous){
          return SUEZ_RESSOURCES +"/"+ this.iconBoutonContacterNous+'.png';
       }
    }
    @wire (getContent, { channelOrSiteId: siteId, contentKeyOrId: '$brochureKeyId' })
    wireGetBrochure({ data, error }) {
        if (data) {
          try {
            const media = data?.contentBody?.['sfdc_cms:media'];
            let mediaUrl = media?.url;
            this.brochure = {
              url:  mediaUrl ? `${basePath}/sfsites/c${mediaUrl}` : '',
              name: data?.urlName ?? 'brochure'
            };
          } catch (e) {
            console.error('Error parsing brochure data', e);
          }
        } else if (error) {
          console.error('####### Erreur de récupération brochure ' + JSON.stringify(error));
        }
      }
      
   handleTelechargerPDF() {
      if (!this.brochure) {
        console.warn('No brochure URL available to download.');
        return;
      }
      let cmp = this.template.querySelector('c-ppro-telecharger-pdf');
      if(cmp){
         cmp.brochure= this.brochure;
         cmp.downloadBrochure();
      }
  }
}