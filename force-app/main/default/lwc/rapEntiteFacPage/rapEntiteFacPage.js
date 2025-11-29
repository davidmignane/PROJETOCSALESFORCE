/**
 * @description       : 
 * @author            : Khalidou I. Sow BA
 * @group             : 
 * @last modified on  : 11-27-2025
 * @last modified by  : Aymen MTIR
 * Modifications Log
 * Ver   Date         Author               Modification
 * 1.0   02-06-2023   Khalidou I. Sow BA   Initial Version
**/
import { api, LightningElement, wire, track } from 'lwc';
import { CloseActionScreenEvent } from 'lightning/actions';
import { CurrentPageReference } from 'lightning/navigation';
import getEntiteAdresses from '@salesforce/apex/RapController.getEntiteAdresses';
import updateEntiteFacturation from '@salesforce/apex/RapController.updateEntiteFacturation';
import Id from '@salesforce/schema/EntiteFacturation__c.Id';
import NomVoie__c from '@salesforce/schema/EntiteFacturation__c.NomVoie__c';
import AdresseComplement2__c from '@salesforce/schema/EntiteFacturation__c.AdresseComplement2__c';
import AdresseComplement3__c from '@salesforce/schema/EntiteFacturation__c.AdresseComplement3__c';
import AdresseComplement4__c from '@salesforce/schema/EntiteFacturation__c.AdresseComplement4__c';
import AdresseComplement__c from '@salesforce/schema/EntiteFacturation__c.AdresseComplement__c';
import Pays__c from '@salesforce/schema/EntiteFacturation__c.Pays__c';
import Ville__c from '@salesforce/schema/EntiteFacturation__c.Ville__c';
import INSEE__c from '@salesforce/schema/EntiteFacturation__c.INSEE__c';
import CodePostal__c from '@salesforce/schema/EntiteFacturation__c.CodePostal__c';
import NumeroVoie__c from '@salesforce/schema/EntiteFacturation__c.NumeroVoie__c';
import CodeAdresseRAP__c from '@salesforce/schema/EntiteFacturation__c.CodeAdresseRAP__c';
import MatriculeVoieHexavia__c from '@salesforce/schema/EntiteFacturation__c.MatriculeVoieHexavia__c';
// import { showToast } from 'c/rapUtils';
import { updateRecord } from 'lightning/uiRecordApi';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';


export default class RapEntiteFacPage extends LightningElement {
    @api recordId ;
    @track getCodePostalCommune;
    @track initData;
    title = "Adresse de Facturation" 
    
    @api mode;
    get isPortailMode() {
        return this.mode === 'portail';
    }

    isEmbeddedInFlow = false;
    useDefaultValueEF = false;
    @wire(CurrentPageReference)
    /* A wire method that gets the recordId from the URL. */
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            const providedId = (this.recordId && String(this.recordId).trim().length > 0) ? String(this.recordId).trim() : null;
            const urlId = currentPageReference?.state?.recordId || '';
            this.recordId = providedId ?? urlId;

            console.log('this.recordId EF to update', this.recordId);

            if (this.recordId) {
                getEntiteAdresses({ recordId: this.recordId }).then(result => {
                    this.initData = result[0];
                    console.log('initData: ', JSON.stringify(this.initData));
                })
                    .catch(error => {
                        console.error(error);
                    });
            }
        }

    }

    /**
     * It sets the default values of the fields in the form.
     */
    renderedCallback() {
        try {
            const {CodePostal__c, NumeroVoie__c, Pays__c, NomVoie__c,AdresseComplement2__c,Ville__c, AdresseComplement__c,AdresseComplement3__c,AdresseComplement4__c} = this.initData;
            if(!this.isPortailMode) {
                const rap_form = this.template.querySelector('c-rap-form');
                rap_form.setDefaultPays(Pays__c || '');
                rap_form.setDefaultCommune(CodePostal__c || '');
                rap_form.setDefaultVoie(NomVoie__c || '');
                rap_form.setDefaultNumeroVoie(NumeroVoie__c || '');
                rap_form.setDefaultComplementNom(AdresseComplement2__c || '');
                rap_form.setDefaultComplementVoie(AdresseComplement3__c || '');
                rap_form.setDefaultComplementVille(AdresseComplement4__c || '');
            }            
        } catch (error) {
            console.error(error)
        }
    }


    closeActionComponent(e) {
        this.dispatchEvent(new CloseActionScreenEvent());
        this.dispatchEvent(new CustomEvent('close'))
    }

    /**
     * It updates the address of entity facturation.
     * @param event - The event that was fired.
     */
    handleUpdate(event) {
        const rap_form = this.template.querySelector('c-rap-form');
        try {
            const address = event.detail?.data
            const isDebugMode = event.detail?.isDebugMode;
            // console.log('   Updating Entite Facturation with address: ');
            // console.log(JSON.stringify(address));
            if (address) {
                let entite = {
                    [Id.fieldApiName]: this.recordId,
                    [NumeroVoie__c.fieldApiName]: address?.streetNumber || '',
                    [Pays__c.fieldApiName]: address.country || '',
                    [NomVoie__c.fieldApiName]: address?.streetName || '',
                    [AdresseComplement2__c.fieldApiName]: address?.nameComplement || '',
                    [AdresseComplement3__c.fieldApiName]: address?.streetComplement || '',
                    [AdresseComplement4__c.fieldApiName]: address?.cityComplement || '',
                    [AdresseComplement__c.fieldApiName]: `${address?.streetNumber || ''}  ${address?.streetName || ''}` ,
                    [INSEE__c.fieldApiName]: address?.inseeCode || '',
                    [CodePostal__c.fieldApiName]: address?.zipCode.toString() || '',
                    [CodeAdresseRAP__c.fieldApiName]: address?.IdRAP || '',
                    [MatriculeVoieHexavia__c.fieldApiName]: address?.hexaviaCode || '',
                    [Ville__c.fieldApiName]: address?.cityName || '',
                };
                // console.log('Prepared entite for update: ');
                // console.log(JSON.stringify(entite));
                updateEntiteFacturation({ entiteList: [entite] }).then(res => {
                    let hasFailed = res?.error;
                    // console.log('Result from updateEntiteFacturation: ');
                    // console.log(JSON.stringify(res));  
                    if (hasFailed === true) {
                        // console.log('Error in updateEntiteFacturation');
                        //showToast(this, 'Error', 'error', 'Une erreur s\'est produite lors de la mise à jour de l\'adresse de l\'entité de facturation.');
                        this.dispatchEvent(new ShowToastEvent({title: 'Error', message: 'Une erreur s\'est produite lors de la mise à jour de l\'adresse de l\'entité de facturation.',variant: 'error', mode: 'dismissible' }));

                    } else {
                        // console.log('updateEntiteFacturation successful');
                        //if (!isDebugMode) {
                            // console.log('Closing action screen');
                            this.dispatchEvent(new CloseActionScreenEvent());
                            this.dispatchEvent(new CustomEvent('close'))
                        //}
                        //showToast(this, 'Success', 'success', 'L\'adresse de l\'Entité de facturation a été mise à jour.');
                        this.dispatchEvent(new ShowToastEvent({title: 'Success', message: 'L\'adresse de l\'Entité de facturation a été mise à jour.',variant: 'success', mode: 'dismissible' }));

                        updateRecord({ fields: { Id: this.recordId }});
                    }
                }).catch(error => {
                    console.error('Error in updateEntiteFacturation');
                    console.error(JSON.stringify(error));
                })
            }
        } catch (error) {
            console.error('error');
            console.error(error);
            //showToast(this, 'Error', 'error', 'Une erreur s\'est produite.');
            this.dispatchEvent(new ShowToastEvent({title: 'Error', message: 'Une erreur s\'est produite.',variant: 'error', mode: 'dismissible' }));

        } finally {
            rap_form.toggleSFLoader(false);
        }


    }

}