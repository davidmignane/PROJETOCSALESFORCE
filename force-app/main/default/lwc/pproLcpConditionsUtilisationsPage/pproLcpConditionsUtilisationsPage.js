import { LightningElement,api,track, wire } from 'lwc';
import { getContent } from 'experience/cmsDeliveryApi';
import siteId from '@salesforce/site/Id';
import getAllCmdtAsMapByDeveloperName from '@salesforce/apex/PPRO_Utils.getAllCmdtAsMapByDeveloperName';

export default class PproLcpConditionsUtilisationsPage extends LightningElement {
   @api contentKeyId;
  @api contentHtml;
  marque='SUEZ';
  @track brandData;
  

 
  @wire(getAllCmdtAsMapByDeveloperName, { cmdtApiName: 'PPRO_MDT003_CompanyBrands__mdt' })
  cmdtData({ data, error }) {
     console.log('##### wire adapter ');
    
    if (data) { 
      console.log('######## custom metadata data', JSON.stringify(data[this.marque]));
      this.brandData = data[this.marque];
      this.replaceLienPortail(this.contentHtml);
      //this.Brand_Name = data['SUEZ'].Brand_Name__c;
    } else if (error) {
      console.error('Error fetching cmdt data', JSON.stringify(error));
    }
  } 
  
 replaceLienPortail(html) {
    console.log('#### replaceLienPortail '+html);
    let elem = this.template.querySelector('[data-id="lienPortail"]');
    let siteUrlElem = this.template.querySelectorAll('[data-id="siteURL"]');
    console.log('#### siteURL 1 '+ siteUrlElem);

    console.log('~~~~~~~~~~  elem 2 '+elem);
    if(elem){
              elem.setAttribute('href',this.brandData.ppro_urlbrand__c);
          
            
          }
    if(siteUrlElem){
      siteUrlElem.forEach(element => {
        const originalHref = element.getAttribute('href');
        
        const updatedHref = originalHref.replace('[SiteURL]', 'www.suez.com');
        element.setAttribute('href', '/politique-confidentialite');

            console.log('#### siteURL 2'+ element);
      });
            
    }
  
    }
        
      decodeHtmlEntities(encodedString) {
        const txt = document.createElement('textarea');
        txt.innerHTML = encodedString;
        return txt.value;
      }
      renderedCallback() {
        const container = this.template.querySelector('[data-id="cmsContent"]');
        if (container && this.contentHtml) {
            container.innerHTML = this.contentHtml;
         }
    }
}