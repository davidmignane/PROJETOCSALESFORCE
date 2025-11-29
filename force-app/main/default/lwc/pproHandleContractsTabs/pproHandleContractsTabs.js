import {
    LightningElement,
    track,
    api,
    wire
} from 'lwc';
import CONFIG_BRAND_DATA from '@salesforce/messageChannel/PPRO_MultiMarqueMessageChannel__c';

import {subscribe,unsubscribe,APPLICATION_SCOPE,MessageContext } from 'lightning/messageService';

export default class pproHandleContractsTabs extends LightningElement {
    @api recordId;
    assetId;
    readyToRender = false;
       @wire(MessageContext)
            messageContext;

    connectedCallback() {
        this.subscribeToMessageChannel();
        const url = new URL(window.location.href);
        console.log('URL', url);
        console.log('assetId', url.searchParams.get('recordId'));
        this.assetId = url.searchParams.get('recordId');
        this.readyToRender = true;
    }

    @track selectedTab = 'infosGenerales';
    get isInfosGenerales() {
        return this.selectedTab === 'infosGenerales';
    }
    get isListeSites() {
        return this.selectedTab === 'listeSites';
    }
    f
    get isAdresse() {
        return this.selectedTab === 'adresse';
    }
    get isFacturation() {
        return this.selectedTab === 'facturation';
    }
    get isInfosBancaires() {
        return this.selectedTab === 'infosBancaires';
    }

    get tabClassInfosGenerales() {
        return this.selectedTab === 'infosGenerales' ? 'tab-items selected' : 'tab-items';
    }

    get tabClassListeSites() {
        return this.selectedTab === 'listeSites' ? 'tab-items selected' : 'tab-items';
    }
    get tabClassFacturation() {
        return this.selectedTab === 'facturation' ? 'tab-items selected' : 'tab-items';
    }
    get tabClassAdresse() {
        return this.selectedTab === 'adresse' ? 'tab-items selected' : 'tab-items';
    }
    get tabClassInfoBancaires() {
        return this.selectedTab === 'infosBancaires' ? 'tab-items selected' : 'tab-items';
    }


    selectInfosGenerales() {
        this.selectedTab = 'infosGenerales';
    }
    selectSite() {
        this.selectedTab = 'listeSites';
    }
    selectAdresse() {
        this.selectedTab = 'adresse';
    }
    selectFacturation() {
        this.selectedTab = 'facturation';
    }
    selectInfosBancaires() {
        this.selectedTab = 'infosBancaires';
    }

    //
     subscribeToMessageChannel() {
                console.log('~~~~~subscribeToMessageChannel 1');
              
                   try {
                    if (!this.subscription) {
                    this.subscription = subscribe(
                        this.messageContext,
                        CONFIG_BRAND_DATA,
                        (message) => this.handleMessage(message),
                        { scope: APPLICATION_SCOPE }
                    );
                      console.log('~~~~~subscribeToMessageChannel 2');
                }
                    
                   } catch (error) {
                     console.log('########### error mc'+error)
                    
                    
                }
            
           
           
        }
          handleMessage(message){
               console.log('~~~~~handleMessage context handleContratctsTabs ', JSON.stringify(message));
            } 
}