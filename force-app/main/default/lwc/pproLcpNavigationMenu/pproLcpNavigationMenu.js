/**
 * PPRO TSME
 * @author Madicke BALDE
 *  @description composant LWC pour une custom navigation
 * 
 */
import { api, LightningElement, track, wire } from 'lwc';
import SUEZ_RESSOURCES from '@salesforce/resourceUrl/PPRO_Suez_Assets';
import { CurrentPageReference } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getNavigationMenuItems from '@salesforce/apex/PPRO_NavigationMenuItemsController.getNavigationMenuItems';
import getInfosInterlocuteur from '@salesforce/apex/PPRO_InterlocuteurService.getInfosInterlocuteur';
import isGuestUser from '@salesforce/user/isGuest';
import { NavigationMixin } from 'lightning/navigation';
import idUser from '@salesforce/user/Id';
import basePath from "@salesforce/community/basePath";
import OdiveaLogo from '@salesforce/resourceUrl/odiveaLogo';
import OdiveaLogoLight from '@salesforce/resourceUrl/odiveaLogoLight';
import { publish, MessageContext } from 'lightning/messageService';
import PPRO_BURGER_MENU_Channel from "@salesforce/messageChannel/PPRO_HangleSubHeaderToggleMessageChannel__c";



export default class pproLcpNavigationMenu extends NavigationMixin(LightningElement) {
    LogoSuez =  SUEZ_RESSOURCES + "/suezLogo.svg";
    IframeBarHeader = SUEZ_RESSOURCES + "/Frame_31.png";
    help_icon = SUEZ_RESSOURCES + '/help_2.png';
    help_icon_2 = SUEZ_RESSOURCES + '/help-icon.png';
    devider_barre_icon = SUEZ_RESSOURCES + '/divider_1.png';
    vector_icon = SUEZ_RESSOURCES + '/Vector-icon.png';
    elipse_icon = SUEZ_RESSOURCES + '/elipse.png';
    profile_icon = SUEZ_RESSOURCES + '/profile-icon.png';
    burger_icon = SUEZ_RESSOURCES + '/burger-icon.png';
    searchIcon = SUEZ_RESSOURCES + '/Search.png';
    icon_bnt_logout = SUEZ_RESSOURCES + '/btn-logout.png';
    icon_divider_horizontal = SUEZ_RESSOURCES + '/divider-horizontal.png';
    
    @api  menuName;
    currentPath;
    showHamburgerMenu =false;
    
    error;
    isLoaded;
    menuItems = [];
    publishedState;
    userId =idUser;
    @track interlocuteur={'name':'Non utilisateur'};
    @track _fullName='Non utilisateur';

    dropdownVisible = false;
    @wire(MessageContext)
    messageContext;
    
     connectedCallback(){
        try{
            //set brand:
            const currentUrl = window.location.href;
            if (currentUrl.toLowerCase().includes('odivea')) {
                this.agnecy='Odivea';
                document.title = 'ODIVEA | Entreprises & Administrations';
                console.log('odivea logo sr link:',OdiveaLogo);
                this.LogoSuez =  OdiveaLogo;
             /*    this.LogoSuezLight =  OdiveaLogoLight; */
            }
            else{
                this.updateFavicon(this.FaviconSuez );
            }
           /*  console.log('lien particuliers:', this.lien_particuliers); */


        } catch(error) {
            console.log('erreur lors de recu',error);
        }
    }

     
     get dropdownClass(){
         return this.dropdownVisible ? 'dropdown-content-visible' : 'dropdown-content';
     }
     get fullName(){
            return this._fullName;
     }
    handleTogleNavigation(evt){
        evt.stopPropagation();
        evt.preventDefault();
        if(this.showHamburgerMenu){
            this.showHamburgerMenu=false;
        }
        else {
            this.showHamburgerMenu=true;
        }
         const payload = {};
            publish(this.messageContext, PPRO_BURGER_MENU_Channel, payload);
    }
    
    handleMouseOver(event){
          this.dropdownVisible =true;
    }
    handleMouseLeave(event){
        this.dropdownVisible=false;
    }
    @wire (getNavigationMenuItems, {
            menuName: '$menuName',
            publishedState: '$publishedState'
        })
        wiredMenuItems({ error, data }) {
            if (data && !this.isLoaded) {
                this.menuItems = data
                    .map((item, index) => {
                        return {
                            target: item.Target,
                            id: index,
                            label: item.Label,
                            defaultListViewId: item.DefaultListViewId,
                            type: item.Type,
                            accessRestriction: item.AccessRestriction
                        };
                    })
                    .filter((item) => {
                        // Only show "Public" items if guest user
                        return (
                            item.accessRestriction === 'None' ||
                            (item.accessRestriction === 'LoginRequired' &&
                                !isGuestUser)
                        );
                    });
                this.error = undefined;
                this.isLoaded = true;
            } else if (error) {
                this.error = error;
                this.menuItems = [];
                this.isLoaded = true;
                let message = `Navigation menu error: ${JSON.stringify(
                    this.error
                )}`;
                let note = new ShowToastEvent({
                    title: 'Error',
                    message: message,
                    variant: 'error'
                });
                this.dispatchEvent(note);
            }
        }
    
    @wire(CurrentPageReference)
    setCurrentPageReference(currentPageReference) {
        const app =
            currentPageReference &&
            currentPageReference.state &&
            currentPageReference.state.app;
        if (app === 'commeditor') {
            this.publishedState = 'Draft';
        } else {
            this.publishedState = 'Live';
        }
    }
    @wire(getInfosInterlocuteur, {
        idInterlocuteur: '$userId'
    })
    wiredgetInterlocuteurdata({data, error}){
       if(data){
          this.interlocuteur.nom= data.Name;
          this._fullName = data.Name
       }
       else if(error){
         console.log('##### error ', error);
       }
    }
   
   handleMouseOverli(evt){
      const targetId = evt.currentTarget.dataset.id;
      const elem = this.template.querySelector(`[data-id="${targetId}"]`);
      elem.classList.add('selected-item'); 
   }
   handleMouseLeaveli(evt){
    const targetId = evt.currentTarget.dataset.id;
      const elem = this.template.querySelector(`[data-id="${targetId}"]`);
      elem.classList.remove('selected-item'); 
   }
    get logoutLink() {
        const sitePrefix = basePath.replace(/\/s$/i, ""); // site prefix is the community basePath without the trailing "/s"
        return sitePrefix + "/secur/logout.jsp";
    }
    get showMenu(){
        return !isGuestUser;
    }
    
    handleNavigation(event){
          this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/'
            }
        });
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
    
    toggleDropdown(event){}
    handleBurgerClick(event){}

}