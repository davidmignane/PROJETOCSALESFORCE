import { LightningElement, api, track, wire } from 'lwc';
import backgroundImgHeader from '@salesforce/resourceUrl/PPRO_BackgroundHeaderContrat';
import backgroundImgHeaderMobile from '@salesforce/resourceUrl/PPRO_BackgroundHeaderContratMobile';
import getContractInfos from '@salesforce/apex/PPRO_HandleContrats.getContractInfos';
// import SUEZ_RESSOURCES from '@salesforce/resourceUrl/PPRO_Suez_Assets';
import SeparateurHeaderConsommation from '@salesforce/resourceUrl/PPRO_SeparateurHeaderConsommation';

export default class pproHeaderContratLWC extends LightningElement {
    @api showSiteName = false;
    @api selectedSiteId; 
    @api recordId; // EFId;
    @api recordid;
    // @api assetId;
    // @api isCalledFromPortail;
    @api name;
    // @track isModalOpen = false;
    // @api showCMP = false;
    @track backgroundImgHeaderContrat = backgroundImgHeader;
    SeparateurHeaderConsommation = SeparateurHeaderConsommation;
    // siretAccount;
    // naf;
    // raisonSociale;
    // pays;  
    // tva;
    // odyCompte;
    // siretPaiement;

    // openModal() {
    //     this.isModalOpen = true;
    // }

    // closeModal() {
    //     this.isModalOpen = false;
    // }

    connectedCallback() {
        const screenWidth = window.innerWidth;
        console.log('AJR dans contrat recordId : ', screenWidth);
        if (screenWidth <= 768){
            console.log('AJR dans contrat recordId : ', screenWidth);
            this.backgroundImgHeaderContrat = backgroundImgHeaderMobile ;
        }
        
        console.log('GMA recordid', this.recordid);
        this.isCalledFromPortail = true;
        this.handleAccountDetails();
    }

  handleAccountDetails() {
        getContractInfos({
            assetId: this.recordid
        })
            .then((result) => {
                if (result) {
                    try {
                        console.log('GMA test ', result);
                        console.log('AJR dans ', this.selectedSiteId);
                        // this.odyCompte ='98-'+result.odyCompteId;
                        // this.siretAccount=result.siretAccount ;
                        // this.naf=result.naf;
                        // this.siretPaiement= result.siretPaiement;
                        // this.raisonSociale=result.raisonSociale;
                        // this.pays=result.pays;
                        // this.tva=result.tva;
                        console.log('AJR raisonSociale', this.raisonSociale);
                        this.name = '98-' + result.odyCompteId + ' - ' +  result.raisonSociale;
                        console.log('AJR name', this.name);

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

  get backgroundImg(){
    if(this.backgroundImgHeaderContrat !== undefined){
        return `background-image: url(${this.backgroundImgHeaderContrat});
        background-size: cover;background-repeat: no-repeat;background-position: center; 
        height:170px;width:auto;`;
        
    }
    
  }
}