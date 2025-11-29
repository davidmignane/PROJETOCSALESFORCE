import { LightningElement, track, wire } from 'lwc';
import LogoFoyer from '@salesforce/resourceUrl/profilePME'; 
import SuezLogo from '@salesforce/resourceUrl/suezLogo';
import SuezLogoLight from '@salesforce/resourceUrl/suezLogoLight';
import OdiveaLogo from '@salesforce/resourceUrl/odiveaLogo';
import OdiveaLogoLight from '@salesforce/resourceUrl/odiveaLogoLight';
import FaviconSuez  from '@salesforce/resourceUrl/suez_tabIcon';
import IconArraw from '@salesforce/resourceUrl/IconArraw';
import pictoUser from '@salesforce/resourceUrl/pictoUser';
import IconburgerMenu from '@salesforce/resourceUrl/burgerIcon';
import IconCrossMenu from '@salesforce/resourceUrl/crossIcon';
import SUEZ_RESSOURCES from '@salesforce/resourceUrl/PPRO_Suez_Assets';
import { CurrentPageReference } from 'lightning/navigation';
import 	lien_particuliers_odivea from '@salesforce/label/c.PPRO_lien_particuliers_odivea';
import 	lien_particuliers_suez from '@salesforce/label/c.PPRO_lien_particulier_suez';
import { NavigationMixin } from 'lightning/navigation';







export default class PproNavigationUnAuth extends NavigationMixin(LightningElement) {
    LogoSuez =  SuezLogo;
    LogoSuezLight =  SuezLogoLight;
    IframeBarHeader = SUEZ_RESSOURCES + "/Frame_31.png";
     IconArraw = IconArraw;
    pictoUser = pictoUser;
    IconCrossMenu = IconCrossMenu;
    IconburgerMenu = IconburgerMenu;
    
    currentPath;


    @track lien_particuliers=lien_particuliers_suez;
    @track iconMenuReplaceCross =  false;

        connectedCallback(){
        try{
            //set brand:
            const currentUrl = window.location.href;
            if (currentUrl.toLowerCase().includes('odivea')) {
                this.agnecy='Odivea';
                document.title = 'ODIVEA | Entreprises & Administrations';
                console.log('odivea logo sr link:',OdiveaLogo);
                this.LogoSuez =  OdiveaLogo;
                this.LogoSuezLight =  OdiveaLogoLight;
                this.lien_particuliers= lien_particuliers_odivea;
            }
            else{
                this.updateFavicon(this.FaviconSuez );
            }
            console.log('lien particuliers:', this.lien_particuliers);


        } catch(error) {
            console.log('erreur lors de recu',error);
        }
    }

      handleRefresh(){
        localStorage.setItem('fromClick','0');
        
        setTimeout(() => {
        window.location.reload();
        }, 800);

        //window.location.reload();
        
    }
    handleToggleMenu(event){
        const toogleId = event.currentTarget.dataset.id;
        if(toogleId === '1'){
            this.iconMenuReplaceCross = true;
            const icon =  this.template.querySelector('.iconMenuReplace');
        }
        if(toogleId === '2'){
            this.iconMenuReplaceCross = false;
        }
    }

      updateFavicon(faviconUrl) {
        // eslint-disable-next-line @lwc/lwc/no-document-query
        let link = document.querySelector("link[rel*='icon']");

        if (!link) {
            link = document.createElement('link');
            link.setAttribute('rel', 'icon');
            document.head.appendChild(link);
        }

        link.setAttribute('href', faviconUrl);
    }

    @wire(CurrentPageReference)
    getStateParameter(currentPageReference){
        console.log('########  currentPageReference '+JSON.stringify(currentPageReference));
        if (currentPageReference) {
            this.currentPath = currentPageReference.attributes?.name || 'unknown';
        }

    }
    handleToggleMenu(event){
        const toogleId = event.currentTarget.dataset.id;
        if(toogleId === '1'){
            this.iconMenuReplaceCross = true;
            const icon =  this.template.querySelector('.iconMenuReplace');
        }
        if(toogleId === '2'){
            this.iconMenuReplaceCross = false;
        }
    }
    
    get showbtn(){
        return this.currentPath === 'Home' 
         || this.currentPath === 'onConnectFluids__c' || 
         this.currentPath === 'OnConnectSwith__c' 
         || this.currentPath === 'suezWaterDataTransfert__c'
         || this.currentPath === 'mentions_legales__c'
         || this.currentPath === 'conditions_utilisation__c'
         || this.currentPath === 'Politique_confidentialite__c';
    }

    handleBackToLogin(event) {
        this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: '/login'
                }
            });
    }
    handleNavigation(event){
          this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/'
            }
        });
    }
}