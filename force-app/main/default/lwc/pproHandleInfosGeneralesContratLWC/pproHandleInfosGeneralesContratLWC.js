import { LightningElement, api, track, wire } from 'lwc';
import getContractInfos from '@salesforce/apex/PPRO_HandleContrats.getContractInfos';

export default class pproHandleInfosGeneralesContratLWC extends LightningElement {
    @api showSiteName = false;
    @api selectedSiteId; 
    @api recordId;
    name;
    siretAccount;
    naf;
    raisonSociale;
    pays;  
    tva;
    odyCompte;
    siretPaiement;
/*
  openModal() {
    this.isModalOpen = true;
  }
  handleCloseModal (){
    this.isModalOpen = false;
  }
  closeModal() {
    this.isModalOpen = false;
  }fv
*/
  connectedCallback() {
        console.log('recordId infos', this.recordId);
    this.handleAccountDetails();    
    }

  handleAccountDetails() {
        getContractInfos({
            assetId: this.recordId 
        })
            .then((result) => {
                if (result) {
                    try {
                      console.log('result');
                      console.log(result);
                        this.odyCompte ='98-'+result.odyCompteId;
                        this.siretAccount=result.siretAccount ;
                        this.naf=result.naf;
                        this.siretPaiement= result.siretPaiement;
                        this.raisonSociale=result.raisonSociale;
                        this.pays=result.paysActeur;
                        this.tva=result.tva;
                        this.name =   this.odyCompte + '- ' +  this.raisonSociale;
                    } catch (err) {
                        console.log('AJR Erreur de parsing JSON :', err);
                    }
                } else {
                    console.log('AJR Réponse vide de Apex');
                }
            })
            .catch((error) => {
                console.log('AJR Erreur lors de l’appel Apex :', error);
            });
    }
}