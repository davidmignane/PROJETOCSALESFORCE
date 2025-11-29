import { api, LightningElement, track, wire } from 'lwc';
import SUEZ_RESSOURCES from '@salesforce/resourceUrl/PPRO_Suez_Assets';
import { CurrentPageReference } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getNavigationMenuItems from '@salesforce/apex/PPRO_NavigationMenuItemsController.getNavigationMenuItems';
import isGuestUser from '@salesforce/user/isGuest';
import basePath from '@salesforce/community/basePath';
import { subscribe, MessageContext } from 'lightning/messageService';
import PPRO_BURGER_MENU_Channel from "@salesforce/messageChannel/PPRO_HangleSubHeaderToggleMessageChannel__c";




export default class pproSubHeader extends LightningElement {
        LogoSuez =  SUEZ_RESSOURCES + "/suezLogo.png";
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
        icon_house = SUEZ_RESSOURCES + '/house-icon.png';
        @api  menuName
        lastSegtment= '/';
        error;
        isLoaded;
        menuItems = [];
        publishedState;
    
        dropdownVisible = false;
        showMenu= false;

        @track selectedId = null;
        itemSelected =false;

        @wire(MessageContext)
        messageContext;
    connectedCallback(){
        this.subscribeToMessageChannel();
    }

    @wire (getNavigationMenuItems, {
            menuName: '$menuName',
            publishedState: '$publishedState'
        })
    wiredMenuItems({ error, data }) {
        if (data && !this.isLoaded) {
            console.log('###### Footer data ', data);
            this.menuItems = data
                .map((item, index) => {
                    return {
                        target: item.Target,
                        id: index,
                        keyId:item.Id,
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
            console.log('###### menuItems Footer ', JSON.stringify(this.menuItems));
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
      const currentUrl = window.location.href;
        this.lastSegtment='/'+ this.getSegmentAfterEspaceClient(currentUrl);
        const app =
            currentPageReference &&
            currentPageReference.state &&
            currentPageReference.state.app;
        if (app === 'commeditor') {
            this.publishedState = 'Draft';
        } else {
            this.publishedState = 'Live';
        }
        if(!this.menuItems){
            getNavigationMenuItems({menuName: '$menuName',publishedState: '$publishedState'})
            .then((data)=>{
                this.menuItems = data
                .map((item, index) => {
                    return {
                        target: item.Target,
                        id: index,
                        keyId:item.Id,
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
            })
            .catch((error) =>{

            })
        }
        for(const item of this.menuItems){
            this.handleAddCSSClass(this.lastSegtment);
        }

    }

        
    handleItemSelected(event) {
            this.selectedId = event.detail.id;
            const allItems = this.template.querySelectorAll('li');
            allItems.forEach(item => {
              
                const itemId = item.dataset.id;
                  if(itemId === this.selectedId){
                     item.classList.add('navli');
                  }
                  else {
                    item.classList.remove('navli');
                    item.classList.add('navigation-li');
                  }
            });
    }
   
    renderedCallback(){
        const currentUrl = window.location.href;
        this.lastSegtment='/'+ this.getSegmentAfterEspaceClient(currentUrl);
        this.handleAddCSSClass(this.lastSegtment);
    }
    handleAddCSSClass( idItem){
        if(idItem === null){
            idItem = '/';
        }
         const allItems = this.template.querySelectorAll('li');
            allItems.forEach(item => {
                const itemId = item.dataset.id;
                  if(itemId === idItem){
                     item.classList.add('navli');
                  }
                  else {
                    item.classList.remove('navli');
                    item.classList.add('navigation-li');
                  }
            });
    }
    
    subscribeToMessageChannel() {
    subscribe(this.messageContext, PPRO_BURGER_MENU_Channel, (message) => {
        const element = this.template.querySelector('[data-id="page-id"]');
        if(element){
            element.classList.toggle('active');
        }
    });
    }

    getSegmentAfterEspaceClient(url) { 
        const match = url.match(/espace-client(?:\/([^\/]+))?/);
        if (match) {
            return match[1] ? `espace-client/${match[1]}` : "espace-client";
        }
        return null;

    }

}