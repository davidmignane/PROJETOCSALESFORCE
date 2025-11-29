/**
 * @description composant pour l'affichage des informations personnelles
 * @author Madicke BALDE 
 */
import { api, LightningElement, track, wire } from 'lwc';
import SUEZ_RESSOURCES from '@salesforce/resourceUrl/PPRO_Suez_Assets';
import getInfosInterlocuteur from '@salesforce/apex/PPRO_InterlocuteurService.getInfosInterlocuteur';
import updateInfosInterlocuteur from '@salesforce/apex/PPRO_InterlocuteurService.updateInfosInterlocuteur'; 
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import INTERLOCUTEUR_OBJECT from '@salesforce/schema/Contact';
import CIVILITE_FIELD from '@salesforce/schema/Contact.Salutation';
import MODE_DE_CONTACT_FIELD from '@salesforce/schema/Contact.ModeContactPriviligie__c';
import LANGUE_FIELD from '@salesforce/schema/Contact.Langue__c';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import userId from '@salesforce/user/Id';
import pproLcpUtilfs from 'c/pproLcpUtils';
import{ refreshApex } from '@salesforce/apex';
import FORM_FACTOR from '@salesforce/client/formFactor';

export default class pproProfilePageLWC extends LightningElement {
     @track backgroundImgHeaderProfile = SUEZ_RESSOURCES + "/bckground-img-profile.png";
    iconInformation = SUEZ_RESSOURCES + "/icon-information.png";
    editbtn = SUEZ_RESSOURCES + "/edit-btn.svg";
    @track coordUpdateMode =false;
    @track civiliteFieldClass='input-edit-field';
    @track prenomFieldClass='input-edit-field';
    @track mobileFieldClass='input-edit-field';
    @track nomFieldClass='input-edit-field';
    @track fonctionFieldClass='input-edit-field';
    @track autreTelephoneFieldClass='input-edit-field';
    @track modeContactFieldClass='input-edit-field';
    @track langueFieldClass='input-edit-field';
    @track telephoneFieldClass='input-edit-field';
    @track telephoneEtrangerFieldClass='input-edit-field';
    mobile;
    @track addressEmailFieldClass='input-edit-field';
    otherPhone;
    isOtherPhoneInvalid;
    otherPhonePlaceholder;
    footerMenu="custom footer";
    @track civilitesOptions= [];
    modeDeContactsOptions =[];
    languesOptions =[];
    civiliteSelected='';
    langueSelected='';
    modeContactSelected='';
    @track formContainerStyle='form-container';
    /* @track selectedCivilite =''; */
    @track _isMobileInvalid = false;
    @track _isEmailIvalid =false;
    _isNameInvalid;
    _isTelephoneInvalid;
    _isAutreTelephoneInvalid;
    _isTelephoneEtrangerInvalid;

    mobilePlaceholder='Renseigner votre téléphone mobile';

    isInputValid = true;
    wireInterlocuteurData;
    @track isLoading = false;
    connectedUserId = userId
    @track interlocuteur={ email:'',    prenom:'',  langue:'',  id: '',
       civilite:'',telephone:'',telephoneMobile:'',fonction:'',
       autreTelephone:'',modeContact:'',telephoneEtranger:'',langue:''
    };
    interlocuteurToUpdate ={};
    isLoaded = false;
    interlocuteurOlValues= {};
    
    get isEmailInvalid(){
       /*  return this.addressEmailFieldClass === 'error-input'; */
       return this._isEmailIvalid;
    }
    
    get isMobileInvalid(){
     /*    return this.mobileFieldClass === 'error-input'; */
       return this._isMobileInvalid;
    }
     /* set isMobileInvalid(value){
       this._isMobileInvalid=value;
    } */
    get isNameInvalid(){
       /*  return this.nomFieldClass === 'error-input'; */
       return this._isNameInvalid;
    }
    get isTelephoneInvalid(){
       /* return this.telephoneFieldClass === 'error-input'; */
       return this._isTelephoneInvalid;
    }
    get isAutreTelephoneInvalid(){
    /*    return this.autreTelephoneFieldClass === 'error-input'; */
          return this._isAutreTelephoneInvalid;
    }
    get isTelephoneEtrangerInvalid(){
      return this._isTelephoneEtrangerInvalid;
    }

    @wire(getObjectInfo, { objectApiName: INTERLOCUTEUR_OBJECT })
    objectInfo;
    
    
   @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: CIVILITE_FIELD
    })
    getCivilitePicklistValues({ error, data }) {
        if (data) {
            this.civilitesOptions = data.values.map(option => ({
                label: option.label,
                value: option.value
            }));
        } else if (error) {
            console.error('Error fetching picklist values', error);
        }
        console.log('##### getCivilitePicklistValues  '+this.civilitesOptions);
    } 
    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: MODE_DE_CONTACT_FIELD
    })
    getModeContactPicklistValues({ error, data }) {
        if (data) {
            this.modeDeContactsOptions = data.values.map(option => ({
                label: option.label,
                value: option.value
            }));
        } else if (error) {
            console.error('Error fetching picklist values', error);
        }
    }
    
     @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: LANGUE_FIELD
    })
    getLanguePicklistValues({ error, data }) {
        if (data) {
            this.languesOptions = data.values.map(option => ({
                label: option.label,
                value: option.value
            }));
        } else if (error) {
            console.error('Error fetching picklist values', error);
        }
    }
    
    connectedCallback(){
        if(FORM_FACTOR === 'Small'){
        this.backgroundImgHeaderProfile = SUEZ_RESSOURCES + "/img-banniere-prifle-mobile.png";
        }
        else if (FORM_FACTOR === 'Large' || FORM_FACTOR === 'Medium'){
              this.backgroundImgHeaderProfile = SUEZ_RESSOURCES + "/bckground-img-profile.png";
        }
    }
    

    @wire (getInfosInterlocuteur, {idInterlocuteur: '$connectedUserId'})
    wiredinfos(value){
    this.wireInterlocuteurData = value;
    const {data, error} = value;
    if(data && data.Contact){
        this.interlocuteur = {
            email: data.Contact.Email ?? ' ',
            prenom: data.Contact.FirstName ?? ' ',
            nom: data.Contact.LastName ?? ' ',
            langue: data.Contact.Langue__c ?? ' ',
            civilite : data.Contact.Salutation ?? ' ',
            id: data.ContactId,
            telephone: data.Contact.Phone ?? ' ',
            telephoneMobile: data.Contact.MobilePhone ?? ' ',
            fonction: data.Contact.Title ?? ' ',
            autreTelephone: data.Contact.OtherPhone ?? ' ',
            modeContact: data.Contact.ModeContactPriviligie__c ?? ' ',
            telephoneEtranger: data.Contact.TelephoneEtranger__c ?? ' ',
            recordTypeId : data.Contact.RecordTypeId ?? ' '
        }
        this.interlocuteurOlValues = { ...this.interlocuteur};
    }
    else if (error){
        console.log('######### error '+ JSON.stringify(error));
    }
    }

    get backgroundImg(){
    if(this.backgroundImgHeaderProfile !== undefined){
        return `background-image: url(${this.backgroundImgHeaderProfile});
        background-size: cover;background-repeat: no-repeat;background-position: center; 
        height:170px;`;
        
      }
    }
    get civilite(){
        let value = this.getValueFromPickletValue(this.civilitesOptions, this.interlocuteur.civilite);
        this.civiliteSelected = value;
        return value;
    }
    get langue(){
        let value = this.getValueFromPickletValue(this.languesOptions, this.interlocuteur.langue);
        this.langueSelected = value;
        return value;
    }

    get modeContact(){
        let value = this.getValueFromPickletValue(this.modeDeContactsOptions, this.interlocuteur.modeContact);
        this.modeContactSelected = value;
        return value;
    }
    activateCoordUpdate(evt){
         this.coordUpdateMode=true;
         const elem =  this.template.querySelector('.form-container');
         elem.classList.add('form-container-remove-margin');
         this.nomFieldClass = 'input-edit-field';
    }
    renderedCallback(){
          if(this.coordUpdateMode){
                    const select = this.template.querySelector('[data-id="selectLangue"]');
                    const modeContactSelect = this.template.querySelector('[data-id="inputSelectModeContact"]');
                    const civiliteSelect = this.template.querySelector('[data-id="inputSelectCivilite"]');
                    this.fillSelect(select, this.languesOptions, this.langueSelected);
                    this.fillSelect(modeContactSelect, this.modeDeContactsOptions, this.modeContactSelected); 
                    this.fillSelect(civiliteSelect, this.civilitesOptions, this.civiliteSelected);
          }
    }
    cancelCoordUpdate(evt){
        this.coordUpdateMode=false; 
         const elem =  this.template.querySelector('.form-container');
         elem.classList.remove('form-container-remove-margin');
         this.interlocuteurToUpdate ={};
         this._isMobileInvalid = false;
         this._isEmailIvalid =false;
         this._isAutreTelephoneInvalid= false;
         this._isAutreTelephoneInvalid= false;
         this._isNameInvalid= false;
         this.interlocuteur = { ...this.interlocuteurOlValues};
         this.nomFieldClass = 'input-edit-field';

    }

    saveCoordonnees(evt){
      if(this.isInputValid) {
        this.isLoading = true;
        this.interlocuteurToUpdate.Id = this.interlocuteur.id;
        updateInfosInterlocuteur({sObjectInterlocuteur: JSON.stringify(this.interlocuteurToUpdate)})
         .then(result => {
             this.coordUpdateMode=false;
             refreshApex(this.wireInterlocuteurData);
          })
          .catch(error => {
              console.log('######## error ', JSON.stringify(error));
          });
          
        setTimeout(() => {
            this.isLoading = false;
        }, 2000);
      this.interlocuteurToUpdate={};
    }
    const elem =  this.template.querySelector('.form-container');
    elem.classList.remove('form-container-remove-margin');
    } 
    setSelectOptions(){
         if(this.interlocuteur){
         const select = this.template.querySelector('.optclass');
         this.civilitesOptions.forEach(option => {
             const el = document.createElement('option');
             el.value = option;
             el.textContent = option;
             select.appendChild(el);
         });  

      }
    }
    handleChange(evt){

        if(evt.target.dataset.input === 'email'){
            const isValid = pproLcpUtilfs.validateEmail(evt.target.value);
            this.addressEmailFieldClass = isValid ? 'input-edit-field' : 'error-input';
            this._isEmailIvalid = !isValid;
            this.isInputValid = isValid;
            this.interlocuteurToUpdate.Email = evt.target.value;
            this.interlocuteur.email = evt.target.value;
        }
        else if(evt.target.dataset.input === 'mobile'){
             let isValid = pproLcpUtilfs.estNumeroValide(evt.target.value,false);
             this.mobileFieldClass = isValid ? 'input-edit-field' : 'error-input';
             this.isInputValid = isValid;
             this._isMobileInvalid = !isValid;
             this.interlocuteurToUpdate.MobilePhone =evt.target.value;
             this.interlocuteur.telephoneMobile = evt.target.value;
           
            

        }
          else if(evt.target.dataset.input ==='telephoneEtranger'){
             let isValid = pproLcpUtilfs.estNumeroValide(evt.target.value,false);
             this.telephoneEtrangerFieldClass = isValid ? 'input-edit-field' : 'error-input';
             this.isInputValid = isValid;
             this._isTelephoneEtrangerInvalid = !isValid;
             this.interlocuteurToUpdate.TelephoneEtranger__c = evt.target.value;
             this.interlocuteur.telephoneEtranger = evt.target.value;

        }
        else if(evt.target.dataset.input ==='telephone'){
            let isValid = pproLcpUtilfs.estNumeroValide(evt.target.value,false);
            this.telephoneFieldClass = isValid ? 'input-edit-field' : 'error-input';
            this.isInputValid = isValid;
            this._isTelephoneInvalid = !isValid;
            this.interlocuteurToUpdate.Phone = evt.target.value;
            this.interlocuteur.telephone = evt.target.value;

        }
         else if(evt.target.dataset.input ==='auteTelephone'){
             let isValid = pproLcpUtilfs.estNumeroValide(evt.target.value,false);
             this.autreTelephoneFieldClass = isValid ? 'input-edit-field' : 'error-input';
             this.isInputValid = isValid;
             this._isAutreTelephoneInvalid = !isValid;
             this.interlocuteurToUpdate.OtherPhone = evt.target.value;
             this.interlocuteur.autreTelephone = evt.target.value;

        }
        else if(evt.target.dataset.input === 'nom'){
               let isValid = pproLcpUtilfs.estNomValide(evt.target.value);
               this.nomFieldClass = isValid ? 'input-edit-field' : 'error-input';
               this.isInputValid = isValid;
               this._isNameInvalid = !isValid;
               this.interlocuteurToUpdate.LastName = evt.target.value;
               this.interlocuteur.nom = evt.target.value;
        }
        else if(evt.target.dataset.input === 'prenom'){
             this.interlocuteurToUpdate.FirstName = evt.target.value; 
             this.interlocuteur.prenom = evt.target.value;
            }
        else if(evt.target.dataset.input === 'fonction'){
             this.interlocuteurToUpdate.Title = evt.target.value;
             this.interlocuteur.fonction = evt.target.value;
            } 
        else if(evt.target.dataset.input === 'civilite'){
            let value =this.civilitesOptions.find(opt => opt.label === evt.target.value).value;
            this.interlocuteurToUpdate.Salutation = value;
            this.interlocuteur.civilite = value;
        } 
        else if(evt.target.dataset.input === 'langue'){ 
             let value = this.languesOptions.find(opt => opt.label === evt.target.value).value
             this.interlocuteurToUpdate.Langue__c = value;
           this.interlocuteur.langue = value;
        } 
        else if(evt.target.dataset.input === 'modeContact'){ 
            let value = this.modeDeContactsOptions.find(opt => opt.label === evt.target.value).value;
            this.interlocuteurToUpdate.ModeContactPriviligie__c = value;
            this.interlocuteur.modeContact = value;
        } 
    }

    getValueFromPickletValue(picklistOptions, value){ 
        const match = picklistOptions.find(option => option.value === value);
        return match ? match.label : value;
    }

    fillSelect(selectElement, options, selectedValue){
        selectElement.innerHTML = ''; 
            options.forEach(option => {
                const el = document.createElement('option');
                el.value = option.label;
                el.textContent = option.label;
                if (option.label === selectedValue) {
                    el.selected = true;
                }
                selectElement.appendChild(el);
            });

    }
}