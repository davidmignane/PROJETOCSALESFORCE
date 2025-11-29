import { api, LightningElement, wire , track} from 'lwc';
import { getContent } from 'experience/cmsDeliveryApi';
import siteId from '@salesforce/site/Id';
import basePath from '@salesforce/community/basePath';
import SUEZ_RESSOURCES from '@salesforce/resourceUrl/PPRO_Suez_Assets';
import { canShowExtraButtons } from 'c/pproUtility';

export default class pproLcpBanniereSection extends LightningElement {

  @track showExtraButtons = false;
  @api btn1; 
  @api contentKey;
  @api iconImage;
  @api brochureKeyId;

  _imageUrl = '';
  _iconImage = '';
  title = '';
  body = '';
  excerpt = '';
  urlBrochure = '';
  brochure = { url: '', name: '' };
  iconTelechargement = SUEZ_RESSOURCES + '/icon-telechargement.png';
   iconEmail = SUEZ_RESSOURCES + "/icon-email.png";

  data;
  bannerData;
  iconData;
  brochureData;
  bannerError;
  iconError;
  brochureError;
  @wire(getContent, { channelOrSiteId: siteId, contentKeyOrId: '$contentKey' })
  onGetContent({ data, error }) {
    if (data) {
      this.bannerData = data;
      try {
        const bannerImageUrl = data?.contentBody?.bannerImage?.url;
        this._imageUrl = bannerImageUrl ? `${basePath}/sfsites/c${bannerImageUrl}` : '';
        this.title = data?.title ?? '';
        const htmlBody = data?.contentBody?.body ?? '';
        this.body = this.toPlainText(htmlBody);
        console.log('####  data?.contentBody?.excerpt  1'+data.contentBody.excerpt);
        this.excerpt = data.contentBody.excerpt;
      } catch (e) {
        // eslint-disable-next-line no-console
        console.error('Error parsing banner data', e);
      }
    } else if (error) {
      this.bannerError = error;
      // eslint-disable-next-line no-console
      console.error('Error fetching banner content', JSON.stringify(error));
    }
  }

  @wire(getContent, { channelOrSiteId: siteId, contentKeyOrId: '$iconImage' })
  wireGetImage({ data, error }) {
    if (data) {
      this.iconData = data;
      try {
        console.log('######### icon data  '+JSON.stringify(data));
         const media = data?.contentBody?.['sfdc_cms:media'];
        let mediaUrl = media?.url;
        this._iconImage =mediaUrl ? `${basePath}/sfsites/c${mediaUrl}` : '';
      } catch (e) {
        console.error('Error parsing icon data', e);
      }
    } else if (error) {
      this.iconError = error;
      console.error('Error fetching icon content', JSON.stringify(error));
    }
  }
  @wire(getContent, { channelOrSiteId: siteId, contentKeyOrId: '$brochureKeyId' })
  wireGetBrochure({ data, error }) {
    if (data) {
      this.brochureData = data;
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
      this.brochureError = error;
      console.error('####### Erreur de récupération brochure ' + JSON.stringify(error));
    }
  }
        
  connectedCallback(){ 
  console.log('AJR   this.btn1',  this.btn1);
    canShowExtraButtons().then(result => {
        this.showExtraButtons = result;
    });
  }

  get backgroundImg() {
    if (this._imageUrl) {
      return `background-image:url(${this._imageUrl});background-size:cover;background-repeat:no-repeat;background-position:center;width:100%;height:auto;`;
    }
    return '';
  }
  get iconBanniere() {
    return this._iconImage || '';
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
        
  toPlainText(html) {
    if (!html) return '';
    const tempDiv = document.createElement('div');
    tempDiv.textContent = html;
    tempDiv.innerHTML = tempDiv.textContent;
    const text = tempDiv.textContent || tempDiv.innerText || '';
    return text.trim();
  }
  get contactNousLabel(){
    console.log('####### btn '+this.btn1);
     return this.btn1;
  }

}