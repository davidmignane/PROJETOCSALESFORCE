import { api, LightningElement, wire } from 'lwc';
import siteId from '@salesforce/site/Id';
import getCmsContentCollection from '@salesforce/apex/PPRO_ManagedContentController.getCmsContentCollection';
import ButtonAccordion from '@salesforce/resourceUrl/buttonAccordion'; 
import buttonAccordionMoins from '@salesforce/resourceUrl/buttonAccordionMoins';
import userId from '@salesforce/user/Id';
import { NavigationMixin } from 'lightning/navigation';



export default class pproQuestionsLwc extends NavigationMixin(LightningElement){

     ButtonAccordion = ButtonAccordion;
     buttonAccordionMoins = buttonAccordionMoins;
     @api contentKey;
     questions= [];
      connectedCallback(){
         this.handleCmsContentCollection();
     } 

     toPlainText(html) {
          if (!html) return '';
          const tempDiv = document.createElement('div');
          tempDiv.textContent = html;
          tempDiv.innerHTML = tempDiv.textContent;
          const text = tempDiv.textContent || tempDiv.innerText || '';
          return text.trim();
     }
     
     handleCmsContentCollection(){
          getCmsContentCollection({siteId: siteId, collectionKeyOrId: this.contentKey})
          .then(result => {
                         this.questions = result[0].ContentItems.map(item => {
                         return {
                              id: item.key,
                              question: item.title,
                              answer: this.toPlainText(item.body),
                              isOpen: false,
                              icon: 'utility:add'
                         };
                    });
                    console.log('questions::', JSON.stringify(this.questions));
               })
               .catch(error => {
                    console.log('error1::', JSON.stringify(error));     
          });
     }
        handleToggle(event) {
        const selectedId =event.currentTarget.dataset.id;
        this.questions = this.questions.map(item => {

                const isSelected = item.id === selectedId;
                const isNowOpen = isSelected ? !item.isOpen : false;
               return {
                id: item.id,
                question: item.question,
                answer: item.answer,
                isOpen: isNowOpen,
                icon: isNowOpen ? 'utility:dash' : 'utility:add'
            };
            
        });
        this.questions= [...this.questions];
    }
   
    handleEspaceClient(event){
     const isGuest = !userId;

          if (isGuest) {
               // Use Lightning Navigation instead of window.location for SPA-friendly navigation
               this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                    url: '/login'
                    }
               });
               return;
          }
          this[NavigationMixin.Navigate]({
               type: 'standard__webPage',
               attributes: {
                    url: '/espace-client'
               }
          });
    }
}