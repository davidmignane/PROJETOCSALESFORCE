import { LightningElement ,api,track, wire} from 'lwc';
import { getContent } from 'experience/cmsDeliveryApi';
import siteId from '@salesforce/site/Id';


export default class PproLcpPolitiqueConfidentialitePage extends LightningElement {
  @api contentKeyId;
  body;
  contentHtml;
    /* @api Brand_Description;
    connectedCallback() {
      this.Brand_Description = 'SUEZ EAU France dont le siège social est situé à Altiplano - 4 place de la pyramide, 92800 Puteaux ';
    } */

       @wire (getContent, { channelOrSiteId: siteId, contentKeyOrId: '$contentKeyId' })
          wireGetBrochure({ data, error }) {
           
               if (data) {
    
      try {
        this.title = data?.title ?? '';
         this.contentHtml = data?.contentBody?.body ?? '';
         const container = this.template.querySelector('[data-id="cmsContent"]');
         container.innerHTML = this.contentHtml;
       /* this.body = this.decodeHtmlEntities(htmlBody);
         console.log('######## body politique'+this.body) */
        //this.excerpt = data?.contentBody?.excerpt ?? '';
      } catch (e) {
        // eslint-disable-next-line no-console
        console.error('Error politique de confidentialité data  data', e);
      }
    } else if (error) {
      this.bannerError = error;
      // eslint-disable-next-line no-console
      console.error('Error fetching politique de confidentialité', JSON.stringify(error));
    }
  }


  
decodeHtmlEntities(encodedString) {
  const txt = document.createElement('textarea');
  txt.innerHTML = encodedString;
  return txt.value;
}
/* 
 renderedCallback() {
        const container = this.template.querySelector('[data-id="cmsContent"]');
        if (container && this.contentHtml) {
            container.innerHTML = this.contentHtml;
        }
    } */

}