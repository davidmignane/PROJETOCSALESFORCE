import { api, LightningElement, wire } from 'lwc';
import { getContent } from 'experience/cmsDeliveryApi';
import siteId from '@salesforce/site/Id';

export default class pproTestCms extends LightningElement {
     @api
    contentKey;

    data;
    @wire(getContent, {channelOrSiteId: siteId, contentKeyOrId: '$contentKey'})
    onGetContent(result) {
        if (result.data) {
            console.log('####### data test '+JSON.stringify(result.data));
            this.data = result.data;
        }
    }

}