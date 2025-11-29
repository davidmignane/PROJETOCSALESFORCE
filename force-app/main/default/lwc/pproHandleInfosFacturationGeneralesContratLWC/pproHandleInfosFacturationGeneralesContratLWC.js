import { LightningElement, api, track, wire } from 'lwc';
import getContractInfos from '@salesforce/apex/PPRO_HandleContrats.getFacturationDetails';
import infoBullIcon from '@salesforce/resourceUrl/PPRO_InfoBullIcon';

export default class pproHandleInfosFacturationGeneralesContratsLWC extends LightningElement {
    @api showSiteName = false;
    @api infoBullIcon = infoBullIcon;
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
    //Acheteur 
    @api codeRoutage;
    @api siretAchteur ;
    @api compteAdresseA;
    @api identifiantAdressage;
    @api referenceBonCommande;
    @api referenceProjet ;
    @api referenceComptable;
    @api enseigneCommerciale;
   //Payeur 
    @api raisonSocialePayeur;
    @api siretPayeur;
    //Adresse a 
    @api raisonSocialeAdresseA;
    @api siretAdresseA;
    //Agent acheteur 
    @api raisonSocialeAchteur;
    @api siretSocialeAchteur;
    

    @api referenceAcheteur;
      
/*
  openModal() {
    this.isModalOpen = true;
  }
  handleCloseModal (){
    this.isModalOpen = false;
  }
  closeModal() {
    this.isModalOpen = false;
  }
*/
  connectedCallback() {
    this.handleAccountDetails();    
    }

  handleAccountDetails() {
        getContractInfos({
            assetId: this.recordId 
        })
            .then((result) => {
                if (result) {
                    try {
                        //Acheteur
                        this.codeRoutage = result.codeRoutage;
                        this.siretAchteur = result.siretAchteur;
                        this.compteAdresseA= result.compteAdresseA;
                        this.identifiantAdressage = result.identifiantAdressage ;
                        //Payeur 
                        this.raisonSocialePayeur= result.raisonSocialePayeur;
                        this.siretPayeur= result.siretPayeur ;
                        //Adresse a 
                          this.raisonSocialeAdresseA= result.raisonSocialeAdresseA ;
                          this.siretAdresseA= result.siretAdresseA ;
                        //Adresse a 
                          this.raisonSocialeAchteur= result.raisonSocialeAchteur ;
                          this.siretAcheteur= result.siretAcheteur ;
                          //c/pproHandleInfosFacturationGeneralesContratLWC  
                          this.referenceBonCommande = result.referenceBonCommande;
                          this.enseigneCommerciale = result.enseigneCommerciale;
                          this.referenceAcheteur = result.referenceAcheteur;
                          this.identifiantObjetFacture = result.identifiantObjetFacture; 
                          this.referenceAppelOffre = result.referenceAppelOffre;
                          this.numeroOrdreVente = result.numeroOrdreVente;
                          this.typeContrat = result.typeContrat;
                          this.referenceProjet = result.referenceProjet;
                          this.referenceContrat = result.referenceContrat;
                          this.referenceComptable = result.referenceComptable;
                          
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
    @api referenceContrat;
    @api identifiantObjetFacture;
    @api referenceAppelOffre;
    @api numeroOrdreVente;
    @api typeContrat;
}