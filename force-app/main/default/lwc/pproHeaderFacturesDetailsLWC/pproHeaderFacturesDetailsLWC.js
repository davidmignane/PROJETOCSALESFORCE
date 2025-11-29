import { LightningElement, api, track, wire } from 'lwc';
import getAssetDetails from '@salesforce/apex/PPRO_FactureFlowCaller.getAssetDetails';
import backgroundImgHeader from '@salesforce/resourceUrl/PPRO_BackgroundHeaderFacturation';
import backgroundImgHeaderMobile from '@salesforce/resourceUrl/PPRO_BackgroundHeaderFactureMobile';

export default class pproHeaderFacturesDetailsLWC extends LightningElement {
    @track facture;
    @track isFactureARegler = true;
    @track showStatus = true;
   @api soldeCourantCompte; //AJR à supprimer
    @api dateProchaineFacture;
    @api solde;
    @api dateprochaine;
    @api recordId;
    @api assetId;
    siteName;
    accountName;
    status;
    refContrat;
    matricule;

    backgroundStyle = `background-image: url(${backgroundImgHeader});background-size: cover;background-repeat: no-repeat;background-position: center;width:auto;`;
    
    connectedCallback() {
 

        console.log('AJR details solde', this.solde);
        console.log('AJR details ef', this.recordId);
        console.log('AJR details asset', this.assetId);

        const screenWith = window.innerWidth;
                if (screenWith <= 768){
                    this.backgroundStyle = `background-image: url(${backgroundImgHeaderMobile});background-size: cover;background-repeat: no-repeat;background-position: center;width:auto;`;
                }
        try {
            this.handleFactures();
        } catch (error) {
            console.error('Erreur lors du chargement de la facture :', error);
        }
    }

    handleFactures() {
        getAssetDetails({
            EFId: this.recordId,
            assetId: this.assetId
        })
            .then((result) => {
                if (result) {
                    try {
                        console.log('AJR data from lwc recordId', this.recordId);
                        console.log('AJR data from lwc assetid', this.assetId);
                        console.log('AJR data from lwc apex ',  result );

                        this.accountName = result.accountName;
                        this.siteName = result.siteName;
                        this.status = result.status;
                        if(!result.status || result.status.trim()=== ''){
                            this.showStatus = false;
                        }
                        this.matricule = result.matricule;
                        this.refContrat = result.refContrat;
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
    handlePasserPrelevement() {
        console.log('AJR Passer au prélèvement automatique cliqué');
    }
    handleVoirDetails() {
        console.log('AJR Bouton Voir détails cliqué');
    }
}