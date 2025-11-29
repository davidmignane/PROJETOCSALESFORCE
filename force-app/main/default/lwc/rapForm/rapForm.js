/**
 * @description       : 
 * @author            : Khalidou I. Sow BA
 * @group             : 
 * @last modified on  : 11-27-2025
 * @last modified by  : Aymen MTIR
 * Modifications Log
 * Ver   Date         Author               Modification
 * 1.0   02-03-2023   Khalidou I. Sow BA   Initial Version
 * 1.1 16/10/2024  david diop - 367530 -Renseigner les champs adresse de facturation dans le RAP
 * 1.2 26/11/2024 - DD - 368583 - Adresse de facturation étranger
 * 1.2 13/01/2025 - AJ - 375974 - Adresse de facturation étranger par défaut
 * 30/04/2025 - DD - 374898 - Contourner le RAP lorsque indisponible
 *  DD - 388073 - 14-10-2025 -le champ Complement Adresse ne doit pas contenir plus de 38 carac et en Majuscule
 * DD - 388072 - 21-10-2025 -[24/7] Robustesse de l'implémentation sur le LWC RAP
**/
import { api, LightningElement, track, wire } from 'lwc';
import getCities from '@salesforce/apex/RapController.getCities';
import getStreets from '@salesforce/apex/RapController.getStreets';
import addVerifyAddress from '@salesforce/apex/RapController.addVerifyAddress';
import getAccountAdresses from '@salesforce/apex/RapController.getAccountAdresses';  
import getCaseAdresses from '@salesforce/apex/RapController.getCaseAdresses';
import { FlowNavigationFinishEvent, FlowNavigationNextEvent } from 'lightning/flowSupport';
import addNormalizedAddress from '@salesforce/apex/RapController.addNormalizedAddress';
import getCountryList from '@salesforce/apex/RapController.getCountryList';
import isDebugMode from '@salesforce/apex/RapController.isDebugMode';

import { showToast, capitalizeString, normalizeString } from 'c/rapUtils';

export default class RapForm extends LightningElement {

    @track debugMode = false;
    @track showDebugPanel = false;
    @track displayJsonOutput;
    @track displayInputAddress;
    @track callCapAdresse = false;

    /*FORM INPUTS*/
    @api inCodePostal = "";
    @api inVoie = "";
    @api inPays = "";
    @api inNumeroVoie = "";
    @api inCompNom = "";
    @api inCompVoie = "";
    @api inCompVille = "";
    DEFAULTCOUNTRY = 'France';
    DEFAULTINPUTCOUNTRY = 'France';
    WAITDELAY = 1000;
    QCODEFORCE = "";
    INITCOUNT  = 0;
    @track timeoutId = null;

    /*END*/

    @api isEmbeddedInFlow = false;
    @api useDefaultValueInFlow =  false;
    @api useDefaultValueEf=  false;
    @api titre = "Saisie d'adresse"
    @api recordId = "";
    @api efId = "";
    @api flowOutPays = '';
    @api flowOutCommune = "";
    @api flowOutVoie = "";
    @api flowOutNumeroVoie = "";
    @api flowOutVille = "";
    @api flowOutCompNom = "";
    @api flowOutCompVoie = "";
    @api flowOutCompVille = "";
    @api flowOutIdRAP = "";
    @api flowOutHexaviaCode = "";
    @api flowOutInseeCode = "";
    @api flowOutCapAdresse = false;

    @track rapOutputAddress = {}
    @track inputAddress = {}

    @track SAVECONTEXT = undefined


    //RENDERING
    @track showCommuneResults = false;
    @track showVoieResults = false;
    @track nextScreenActive = false;
    @track promptActive = false;
    @track promptActiveCapAdresse =  false;
    @track paysNotFrance = false;
    @track cityComplementNotEditable = false;
    @track displayFoundAddress = false;
    @track cantSave = false;
    @track isLoading = false;
    @track isWaitingSF = false;

    @track availableAdressCommune = [];
    @track availableAdressVoie = [];
    @track promptMessage = '';
    @track promptMessageCapAdresse = '';

    @track selectedCity = {};
    @track selectedVoie = {};

    messageDisplay42_20 = 'Aucune adresse normalisée ne correspond à votre saisie, souhaitez-vous modifier votre saisie ou forcer l\'enregistrement de l\'adresse ?'
    messageDisplay00_01_53_63 = 'L\'adresse normalisée présente une différence avec l\'adresse saisie (et/ou le numéro de voie saisi est inexistant), veuillez modifier votre saisie ou enregistrer l\'adresse normalisée'

    MESSAGETYPE = {
        '00201': 'Adresse ajoutée avec succès',
        '00203': 'Cette adresse existe déjà dans le RAP',
        '42': this.messageDisplay42_20,
        '20': this.messageDisplay42_20,
        '10': 'L\'adresse normalisée la plus proche de l\'adresse saisie est la suivante. Souhaitez-vous forcer la création de l\'adresse saisie ou enregistrer la proposition ?',
        '00': this.messageDisplay00_01_53_63,
        '01': this.messageDisplay00_01_53_63,
        '53': this.messageDisplay00_01_53_63,
        '63': this.messageDisplay00_01_53_63,
        'none': 'Impossible de récupérer une adresse dans le RAP, veuillez modifier votre saisie ou passer à l\'étape suivante'
    }

    countryList = []

    /**
     * The function is called when the component is loaded. It checks if the component is embedded in a
     * flow, if it is, it gets the account's address and sets the default values for the country, postal
     * code and street, otherwise when it is in Entite Facturation Record Page, it get address data from the entite facturation record
     */
    async connectedCallback() {
        try {
            const data = await isDebugMode();
            this.debugMode = data;
    
            const response = await getCountryList();
            const countries = JSON.parse(response);
            this.countryList = Object.keys(countries)?.map((key) => {
            const str= normalizeString(countries[key] );
            const strInputPays = normalizeString(this.inPays);
                if(str === strInputPays){ 
                    this.DEFAULTINPUTCOUNTRY = countries[key];
                }
                return { label:countries[key], value:countries[key]};
            });

            this.setDefaultPays(this.DEFAULTINPUTCOUNTRY);
            if (this.isEmbeddedInFlow) {
                const result = await getAccountAdresses({ recordId: this.recordId });
                if (result?.length > 0) {
                    const { ShippingCountry, ShippingPostalCode, ShippingStreet } = result[0];
                    this.setDefaultPays(ShippingCountry);
                    this.setDefaultCommune(ShippingPostalCode || '');
                    this.setDefaultVoie(ShippingStreet || '');
                }
            }
            if(this.useDefaultValueInFlow){
                // add adresse case
                const result = await getCaseAdresses({ recordId: this.recordId });
                if(result?.length > 0) {
                    if(typeof result[0].Web_CP_Facturation__c === "undefined" || result[0].Web_CP_Facturation__c === null){
                        result[0].Web_CP_Facturation__c = ''
                    }
                    if(typeof result[0].Web_Ville_Facturation__c === "undefined" || result[0].Web_Ville_Facturation__c === null){
                        result[0].Web_Ville_Facturation__c = ''
                    }
                    this.setDefaultCommune(result[0].Web_CP_Facturation__c  +' '+result[0].Web_Ville_Facturation__c);
                    this.setDefaultVoie(result[0].Web_Adresse_Facturation__c || '');
                    this.setDefaultComplementVoie(result[0].Web_Adresse_Facturation_Ligne_2__c || '');
                    this.setDefaultComplementNom(result[0].Web_Adresse_Facturation_Ligne_3__c || '');
                }
            } 
        } catch (error) {
            console.error(error);
        }
    }
    

    /* The above code is creating a function that will show the debug panel when the button is clicked. */
    handleShowPanel() {
        this.showDebugPanel = true;
    }

    /**
     * It sets the `showDebugPanel` property to `false` when the `hidePanel` event is emitted from the
     * `DebugPanel` component
     */
    handleHidePanel() {
        this.showDebugPanel = false;
    }

    /**
     * It sets the country of the user to the country passed in the parameter
     * @param data - the country name to be set as the default country.
     */
    @api setDefaultPays(data) {
        data = data.trim();
        if (data == 'FRA' ) {
            data = 'France';
        }
        //this.inPays = capitalizeString(data) || this.DEFAULTCOUNTRY;
        this.inPays = data;
        this.paysNotFrance = this.inPays.toUpperCase().trim() !== this.DEFAULTCOUNTRY.toUpperCase();
        this.cityComplementNotEditable = !this.paysNotFrance;
    }

    @api setDefaultCommune(data) {
        this.inCodePostal = data;
    }

    @api setDefaultVoie(data) {
        this.inVoie = data;
    }

    @api setDefaultNumeroVoie(data) {
        this.inNumeroVoie = data;
    }

    @api setDefaultComplementVoie(data) {
        this.inCompVoie = data;
    }

    @api setDefaultComplementVille(data) {
        this.inCompVille = data;
    }
    @api setDefaultComplementNom(data) {
        this.inCompNom = data;
    }


    @api toggleSFLoader(value) {
        this.isWaitingSF = value;
    }

    /**
     * It takes the value of the country input field and compares it to the default country. If the
     * country is not the default country, it sets the paysNotFrance variable to true
     * @param event - the event that triggered the change
     */
    handleCountryChange(event) {
        this.setDefaultPays(event.target.value)
    }

    /**
     * It takes the value of the input and stores it in a variable
     * @param event - the event that triggered the function
     */
    handleInputValueChange(event) {
        let origin = event.target.name;
        let inValue = event.target.value || '';
        switch (origin) {
            case 'pays-input':
                this.inPays = inValue
                break;
            case 'commune-input':
                this.inCodePostal = inValue
                break;
            case 'voie-input':
                this.inVoie = inValue
                break;
            case 'num-voie-input':
                this.inNumeroVoie = inValue
                break;
            case 'comp-nom-input':
                this.inCompNom = inValue.toUpperCase()
                break;
            case 'comp-ville-input':
                this.inCompVille = inValue
                break;
            case 'comp-voie-input':
                this.inCompVoie = inValue.toUpperCase()
                break;

            default:
                break;
        }
    }

    /**
     * It sets the value of the commune input field to the commune selected in the dropdown
     * @param event - the event that triggered the function
     */
    setValueCommune(event) {
        let city = event.detail?.data;
        this.inCodePostal = city?.zipCity || '';
        this.showCommuneResults = false;
        if (city) {
            this.selectedCity = city;
            this.inVoie = ''
        } else {
            this.selectedCity = {}
        }
    }

    setValueVoie(event) {
        let voie = event.detail?.data;
        this.inVoie = voie?.streetName || '';
        this.showVoieResults = false;
        if (voie) {
            this.selectedVoie = voie;
        } else {
            this.selectedVoie = {}
        }
    }

    /**
     * This method hides the search results after 200ms
     */
    hideSearchResults() {
        this.showCommuneResults = false;
        this.showVoieResults = false;
    }

    showPrompt() {
        this.promptActive = true;
    }

    hidePrompt() {
        this.promptActive = false;
    }

    /**
     * This function toggles the promptActive and nextScreenActive variables to true or false
     */
    toggleNextScreen() {
        this.promptActive = !this.promptActive;
        this.nextScreenActive = !this.nextScreenActive;
    }

    /**
     * If the screen is not embedded in a flow, dispatch a close event. Otherwise, dispatch a
     * FlowNavigationFinishEvent
     */
    closeScreenHandler() {
        !this.isEmbeddedInFlow
            ? this.dispatchEvent(new CustomEvent('close'))
            : this.dispatchEvent(new FlowNavigationFinishEvent())
    }

    backToSearchForm() {
        this.toggleNextScreen()
    }

    informUser() {
        if (!this.paysNotFrance) showToast(this, 'Information', 'info', 'Pour une recherche efficace, veuillez selectionner d\'abord le code postal ou la commune.')
    }

    //FUNCTIONAL
    /**
     * > The function is called when the user types in the input field. It checks the input field name
     * and calls the appropriate function to get the data from the server
     * @param event - the event that triggered the function
     */
    handleSuggestResults(event) {
        clearTimeout(this.timeoutId);
        let value = event.target.value;
        let recordId = this.recordId
        if (!this.paysNotFrance) {
            
            switch (event.target.name) {
                case 'commune-input':
                    this.inCodePostal = value
                    
                    if (this.inCodePostal.length >= 3) {
                        if(this.INITCOUNT >= 1 ){
                            this.callCapAdresse = true;
                            this.flowOutCapAdresse = true;
                            this.promptActiveCapAdresse =  true;
                            this.promptMessageCapAdresse = 'Nous allons basculer sur CAP Adresse pour vérifier la validité de l\'adresse saisie.';
                        }
                        this.timeoutId = setTimeout(() => {
                            getCities({ key: this.inCodePostal ,recordId: recordId,callCapAdresse: this.callCapAdresse })
                                .then(cities => {
                                    cities = JSON.parse(cities);
                                    this.showCommuneResults = cities?.length > 0;
                                    if (cities) {
                                        this.availableAdressCommune = cities;
                                    } else {
                                        throw 'Internal error.'
                                    }
                                }).catch(error => {
                                    console.error(error);
                                    showToast(this, 'Information', 'info', 'L\'aide à la saisie est indisponible, merci de réessayer.')
                                    this.INITCOUNT++
                                    if(this.INITCOUNT >= 1 ){
                                        //showToast(this, 'Information', 'warning', 'Nous allons basculer sur CAP Adresse pour vérifier la validité de l\'adresse saisie.')
                                    }
                                });
                            this.selectedCity = {}
                        }, this.WAITDELAY);
                    } else {
                        this.showCommuneResults = false;
                    }

                    break;
                case 'voie-input':
                    this.inVoie = value;
                    if (this.inVoie.length >= 3) {
                        if (this.inCodePostal && this.selectedCity) {
                            this.timeoutId = setTimeout(() => {
                                const payload = { street: this.inVoie, inseeCode: this.selectedCity?.inseeCode || '' }
                                getStreets({ keys: payload,recordId: recordId ,postalCode: this.selectedCity?.postalCode ,city: this.selectedCity?.city,qualityCode: this.selectedCity?.qualityCode,callCapAdresse: this.callCapAdresse}).then(res => {
                                    const streets = JSON.parse(res)?.Street
                                    this.showVoieResults = streets?.length > 0;
                                    if (streets) {
                                        this.availableAdressVoie = streets
                                    } else {
                                        throw 'Internal error.'
                                    }
                                }).catch(error => {
                                    console.error(error);
                                    showToast(this, 'Information', 'info', 'L\'aide à la saisie est indisponible.')
                                });
                                this.selectedVoie = {}
                            }, this.WAITDELAY);
                        }
                    } else {
                        this.showVoieResults = false;
                    }

                    break;
                default:
                    break;
            }
        } else {
        switch (event.target.name) {
            case 'commune-input':
                this.inCodePostal = value;
            break;
                case 'voie-input':
                    this.inVoie = value;
            }
        }
    }

    blockBlurEffect(event) {
        event.preventDefault();
    }


    /**
     * It takes the input address, calls the Apex method to verify the address, and then displays the
     * result
     * @param event - The event that triggered the action.
     */
    async handleAddress(event) {
        try {
            if (!this.inCodePostal?.trim() || !this.inVoie?.trim() || !this.inPays) {
                showToast(this, 'Information', 'warning', 'Veuillez renseigner les champs obligatoires.')
                return
            };
            

            this.isLoading = true;
            let result = undefined
            let payload = {
                hexaviaCode: '',
                streetName: this.inVoie,
                streetNumber: this.inNumeroVoie,
                streetExt: '',
                zipCode: this.selectedCity?.zipCode || this.inCodePostal.split(' ')[0],
                zipCity: this.selectedCity?.zipCity || this.inCodePostal,
                inseeCode: this.selectedCity?.inseeCode || '',
                cityName: this.selectedCity?.city || this.inCodePostal,
                hexaviaCode: this.selectedVoie?.hexaviaCode || '',
                country: this.inPays.toUpperCase(),
                nameComplement: this.inCompNom,
                streetComplement: this.inCompVoie,
                cityComplement :  this.selectedVoie?.cityComplement|| ''
            }
            if (this.inPays?.toUpperCase() != this.DEFAULTCOUNTRY.toUpperCase()) {
                const postal = this.inCodePostal.match(/\d+/);
                payload.zipCode = postal ?postal[0]:this.inCodePostal;
                const city = this.inCodePostal.match(/[a-zA-Z]+/);
                payload.cityName = city ?city[0]:this.inCodePostal;
                payload.country = this.inPays.toUpperCase();
            }

            if (this.paysNotFrance) {
                payload.cityComplement =  this.inCompVille;
            }

            
            this.displayInputAddress = JSON.stringify(payload);
            this.inputAddress = payload
            let recordId =  this.recordId;
            // test check variable
            if (!this.callCapAdresse) {
                result = await this.handleAddVerifyAddress(payload);  
                this.cantSave = false;
                let responseCode = result.responseCode;
                if(result.parametrageSynchro.includes(responseCode)){
                    this.callCapAdresse =  true;
                    this.flowOutCapAdresse = true;
                    this.prepareSFData(payload);
                } else 
                {
                const foundAddress = JSON.parse(result.response) ;
                if (!foundAddress) {
                    showToast(this, 'Error', 'error', 'Une erreur interne s\'est produite.');
                    return;
                }
                const codeRetour = foundAddress?.returnCode;
                // console.log('qualityCode'+JSON.stringify(foundAddress?.address));

                const addressRapNorm = foundAddress?.address?.find(e => e.QualityCode != null);
                const addressRapNorm2 = foundAddress?.address?.find(e => e.IdRAP != null);
                this.QCODEFORCE = addressRapNorm?.QualityCode;
                if(addressRapNorm2?.IdRAP != null){
                    this.nextScreenActive = false;
                    this.prepareSFData(this.buildAddressOutput(addressRapNorm2));
                } else {
                switch (codeRetour) {
                    case '00201':
                    case '00203':
                        this.nextScreenActive = false;
                        // console.log('test1111'+JSON.stringify(foundAddress?.address[0]));
                        this.prepareSFData(this.buildAddressOutput(foundAddress?.address[0]));
                        break;
                    case '42':
                    case '20':
                        // modification des informations ou création d'une nouvelle adresse dans le RAP. 
                        this.nextScreenActive = true;
                        this.displayFoundAddress = false;
                        this.cantSave = false;

                        break;
                    case '10':
                        this.nextScreenActive = true;
                        this.displayFoundAddress = true;
                        this.cantSave = false;
                        const addressWithQCode10 = foundAddress?.address?.find(e => e.QualityCode != null)
                        this.rapOutputAddress = this.buildAddressOutput(addressWithQCode10);

                        break;
                    case '01':
                    case '53':
                    case '63':
                    case '00':
                        this.nextScreenActive = true;
                        this.displayFoundAddress = true;
                        this.cantSave = true
                        const addressWithQCode = foundAddress?.address?.find(e => e.QualityCode != null)
                        this.rapOutputAddress = this.buildAddressOutput(addressWithQCode)

                        break;
                    default:
                        this.displayFoundAddress = false;
                        this.nextScreenActive = false;
                        this.cantSave = true;

                        break;
                }
                this.SAVECONTEXT = `SAVE_${codeRetour}`
                this.promptMessage = this.MESSAGETYPE.hasOwnProperty(`${codeRetour}`) ? this.MESSAGETYPE[`${codeRetour}`] : this.MESSAGETYPE['none']
                this.displayJsonOutput = JSON.stringify(foundAddress);
                this.showPrompt();
            }
            }
            //test debut
            } else {
                //call addNormalizeAddress
               /* result = await this.handleAddNormalizedAddress(payload, this.QCODEFORCE);
                if (!result) {
                    showToast(this, 'Error', 'error', 'Une erreur s\'est produite lors de la création de l\'adresse.');
                    return;
                }
                let createdAddress = JSON.parse(result);
                this.selectedCity = {}
                this.selectedVoie = {}
                this.rapOutputAddress = createdAddress?.address;
                this.displayJsonOutput = JSON.stringify(createdAddress);*/
                this.prepareSFData(payload);
            }
            //test fin 
        } catch (error) {
            console.error(error)
        } finally {
            this.isLoading = false;
        }

    }

    /**
     * It takes an address object, and if it's valid, it saves it to Salesforce
     * @param event - The event that triggered the action.
     * @returns The result of the handleAddNormalizedAddress method.
     */
    async handleSaveAddress(event) {
        try {
            let results = undefined;
            let origin = event.target.name
            let output = {}
            this.isWaitingSF = true;
            const outputCopy = { ...this.rapOutputAddress };
            delete outputCopy?.IdRAP;
            delete outputCopy?.zipCity;
            //delete outputCopy?.cityComplement;
            if (this.SAVECONTEXT) {
                switch (this.SAVECONTEXT) {
                    case 'SAVE_42':
                    case 'SAVE_20':
                        if (origin === 'from-user') {
                            results = await this.handleAddNormalizedAddress(this.inputAddress, this.QCODEFORCE);
                            output = this.buildAddressOutput(JSON.parse(results.response)?.address);
                        }
                        break;
                    case 'SAVE_01':
                    case 'SAVE_53':
                    case 'SAVE_63':
                    case 'SAVE_00':
                        if (origin === 'from-rap') {
                            results = await this.handleAddNormalizedAddress(outputCopy, this.QCODEFORCE);
                            output = this.buildAddressOutput(JSON.parse(results.response)?.address);
                        }
                        break;
                    case 'SAVE_10':
                        origin == 'from-rap' ?
                            results = await this.handleAddNormalizedAddress(outputCopy, this.QCODEFORCE) :
                            results = await this.handleAddNormalizedAddress(this.inputAddress, this.QCODEFORCE);

                        output = this.buildAddressOutput(JSON.parse(results.response)?.address);
                        break;

                    default:
                        break;
                }
                this.displayJsonOutput = results.response;
                this.displayInputAddress = JSON.stringify(this.rapOutputAddress)

                let responseCode = results.responseCode;
                // Ajout Etape pour le RAP KO 
                if(results.parametrageSynchro.includes(responseCode)){
                    this.callCapAdresse =  true;
                    this.flowOutCapAdresse = true;
                    this.prepareSFData(output);
                }
                else 
                {
                    if (results.response == 'null' || results.response === null) {
                        showToast(this, 'Error', 'error', 'L\'operation dans le RAP a échoué.')
                        return;
                    }
                // console.log('output'+JSON.stringify(output));
                this.prepareSFData(output)
                }
                
            }
        } catch (error) {
            console.error('error');
            console.error(error);
        } finally {
            this.isWaitingSF = false;
        }
    }

    /**
     * It takes a payload and a qualityCode as parameters, then it adds the qualityCode to the payload,
     * then it calls the addNormalizedAddress function from the Apex controller, and finally it returns
     * the normalizedAddress
     * @param payload - The payload is the address object that you want to normalize.
     * @param qualityCode - The quality code of the address.
     * @returns The normalized address
     */
    async handleAddNormalizedAddress(payload, qualityCode) {
        let normalizedAddress = undefined;
        let recordId = this.recordId;
        if (qualityCode) {
            payload = { ...payload, 'qualityCode': qualityCode }
        }
        try {
            normalizedAddress = await addNormalizedAddress({ payload , recordId });
        } catch (error) {
            console.error(error);
            await showToast(this, 'Error', 'error', 'Une erreur s\'est produite.Reéssayer.');
            throw error;
        }
        return normalizedAddress;
    }

    /**
     * It adds a new address to the database and returns the added address
     * @param payload - {
     * @returns The added address.
     */
    async handleAddVerifyAddress(payload) { 
        let addedAddress = undefined;
        let recordId = this.recordId
        try {
            addedAddress = await addVerifyAddress({ payload, recordId });
        } catch (error) {
            console.error(error);
            await showToast(this, 'Error', 'error', 'Une erreur s\'est produite.Reéssayer.');
            throw error;
        }
        return addedAddress;
    }

    /**
     * It takes the output of the address search and passes it to the flow if the component is embedded in a flow
     * Send the output through Lightning Event when embedded in Record Page
     * @param output - The output of the address search.
     */
    prepareSFData(output) {
        if (this.isEmbeddedInFlow === false && this.useDefaultValueInFlow === false) {
            const event = new CustomEvent('saverap', {
                detail: {
                    data: output,
                    isDebugMode: this.debugMode
                }
            });
            this.dispatchEvent(event);
        } else {
            //PASS VALUE
            // console.log('flowOutCommune'+JSON.stringify(output));
            this.flowOutCommune = output?.zipCode || '';
            this.flowOutVoie = output?.streetName || '';
            this.flowOutPays = output?.country || '';
            this.flowOutNumeroVoie = output?.streetNumber || '';
            this.flowOutCompNom = output?.nameComplement || '';
            this.flowOutCompVoie = output?.streetComplement || '';
            this.flowOutCompVille = output?.cityComplement || '';
            this.flowOutVille = output?.cityName || '';
            this.flowOutIdRAP = output?.IdRAP || '';
            this.flowOutHexaviaCode = output?.hexaviaCode || '';
            this.flowOutInseeCode = output?.inseeCode|| '';

            this.dispatchEvent(new FlowNavigationNextEvent());
        }
    }

    buildAddressOutput(addressIn) {
        if (!addressIn) return;
        const { IdRAP, city, street, country, name } = addressIn;
        function formatZipCity(city) {
            const zipCode = city?.zipCode || '';
            const cityName = city?.cityName || '';
            return [zipCode, cityName].filter(Boolean).join(' ');
        }
        // this.inCompVille
        return {
            'streetName': street?.streetName || '',
            'streetNumber': street?.streetNumber || '',
            'streetComplement': this.inCompVoie , 
            'cityComplement': city?.cityComplement || '',
            'nameComplement': this.inCompNom ,
            'country': country || '',
            'IdRAP': IdRAP || '',
            'zipCode': city?.zipCode || '',
            'inseeCode': city?.inseeCode || '',
            'cityName': city?.cityName || '',
            'hexaviaCode': street?.hexaviaCode || '',
            'zipCity': formatZipCity(city),
            'qualityCode':this.QCODEFORCE != null ?this.QCODEFORCE : '',
        }
    }


}