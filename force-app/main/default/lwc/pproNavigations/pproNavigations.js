import { api, LightningElement, wire } from 'lwc';
import idUser from '@salesforce/user/Id';
import { CurrentPageReference } from 'lightning/navigation';
import getAllCmdtAsMapByDeveloperName from '@salesforce/apex/PPRO_Utils.getAllCmdtAsMapByDeveloperName';




export default class PproNavigations extends LightningElement {
    @api menuNameAuth;
    @api menuNameNonAuth;
    currentPath;
     titleSet =false;
     brandData;
     baseUrl;

    get showAuthNavigation() {
       
        console.log('####### idUser ##### ', idUser);
       return idUser !== null;
    }
    
    
        // Calcul robuste de la base URL
        computeBaseUrl() {
            try {
                const href = typeof window !== 'undefined' && window.location ? window.location.href : '';
                if (!href) return '';
                const url = new URL(href);
                const parts = url.pathname.split('/').filter(Boolean);
                parts.pop(); // retire le dernier segment
                const newPath = '/' + parts.join('/');
                return `${url.protocol}//${url.host}${newPath}`;
            } catch (e) {
                return '';
            }
        }

    @wire(CurrentPageReference)
    async setCurrentPageReference(currentPageReference) {
         console.log('####### brandData 7 ##### ', this.brandData);
        if(!this.brandData){
            await    getAllCmdtAsMapByDeveloperName({ cmdtApiName: 'PPRO_MDT003_CompanyBrands__mdt' })
                    .then (result => {
                        this.baseUrl = this.computeBaseUrl();
                        this.brandData =
                        Object.values(result).find((obj) => obj?.ppro_urlbrand__c === this.baseUrl) || null;
                        console.log('####### brandData 8 ##### ', this.brandData);
                    })
                    .catch (error => {
                       console.log('####### brandData 8 error ##### ', JSON.stringify(error));

                    })
        }  
      
            const app = currentPageReference;
            let apiNamepage;
            if (app.type === 'comm__namedPage') {
            apiNamepage = app.attributes.name;
            }
            else if(app.type === 'standard__recordPage' && app.state?.recordName !== null && app.state?.recordName !== undefined){
            apiNamepage = app.attributes.objectApiName +'_'+ app.state.recordName;
            } else {
            apiNamepage = app.attributes.objectApiName;
            }
           

          
            //updateTitlePage(this.brandData?.masterlabel, apiNamepage);


        

    
       
    }

    
 

 


}