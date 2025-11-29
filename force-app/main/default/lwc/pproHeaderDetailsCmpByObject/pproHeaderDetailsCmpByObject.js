import { LightningElement, api, wire, track } from 'lwc';
import getPdsDetails from '@salesforce/apex/PPRO_PDSListController.getPdsDetails';
import getAssetDetails from '@salesforce/apex/PPRO_FactureFlowCaller.getAssetDetails';
import SeparateurHeader from '@salesforce/resourceUrl/PPRO_SeparateurHeaderConsommation';
import PPRO_ImageFactures from "@salesforce/resourceUrl/PPRO_ImageFactures";
import PPRO_ImageConsommations from "@salesforce/resourceUrl/PPRO_ImageConsommations";
import { subscribe, MessageContext } from 'lightning/messageService';
import PPRO_FACTURES_CHANNEL from '@salesforce/messageChannel/PPRO_FacturesMessageChannel__c';
import PPRO_PDS_CHANNEL from '@salesforce/messageChannel/PPRO_PDSMessageChannel__c';
import { CurrentPageReference } from 'lightning/navigation';
import { canShowExtraButtons } from 'c/pproUtility';
import basePath from '@salesforce/community/basePath';
import { NavigationMixin } from 'lightning/navigation';

export default class pproHeaderDetailsCmpByObject extends NavigationMixin(LightningElement) {

    @api recordId;
    @api showStatus;
    @api showConsoDetails;
    //From Exp Cloud 
    @api titleBloc1;
    @api titleBloc2;
    @api titleBloc3;
    @api valueBloc1;
    @api valueBloc2;
    @api valueBloc3;
    @api pageName;
    @api siteName;

    // From LMS 
    soldeFromLMS;
    dateProchaineFromLMS;

    @api backgroundImageUrl;        // nom de la Static Resource desktop
    @api backgroundImageMobileUrl;  // nom de la Static Resource mobile
    baseimageUrl;
    backgroundStyle;

    SeparateurHeader = SeparateurHeader;
    @track showExtraButtons = false;


    //Bckground en fonction de l'objet 
     connectedCallback() {
        canShowExtraButtons()
            .then(result => {
                this.showExtraButtons = result;
                console.log('AJR thi.showExtraButtons', this.showExtraButtons);
            })
            .catch(error => {
                console.error('Erreur:', error);
            });
        this.subscribeToMessageChannel();
        const screenWidth = window.innerWidth;
        if (this.pageName === 'Consommations') {
            this.baseimageUrl = PPRO_ImageConsommations;
            this.showConsoDetails = true;
        } else if (this.pageName === 'Factures') {
            this.showConsoDetails = false;
            this.baseimageUrl = PPRO_ImageFactures;
        }

        if (screenWidth <= 768) {
            this.backgroundImageUrl = this.backgroundImageMobileUrl;
        }

        const imageUrl = this.baseimageUrl + "/PPRO_Images" + this.pageName + "/" + this.backgroundImageUrl + ".png";
        // Construction de l'URL vers la Static Resource
        this.backgroundStyle = `background-image: url(${imageUrl});
                    background-size: cover;
                    background-repeat: no-repeat;
                    background-position: center;width:auto;`;
    }



    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.recordId = currentPageReference.attributes.recordId;
        }
    }

    @wire(MessageContext)
    messageContext;

    subscribeToMessageChannel() {
        let messageReceived = false;
        if (this.pageName === 'Factures') { 
            subscribe(this.messageContext, PPRO_FACTURES_CHANNEL, (message) => {
            messageReceived = true;
            this.soldeFromLMS = message.solde;
            this.dateProchaineFromLMS = message.dateProchaineFacture;
            this.recordId = message.recordId ; 
            this.siteName = message.siteName;
            this.handleDetails();
            });
        }else if (this.pageName === 'Consommations') {
            subscribe(this.messageContext, PPRO_PDS_CHANNEL, (message) => {
            messageReceived = true;
            this.diametre = message.diametre;
            console.log('AJR this.diametre ', this.diametre);
            this.handleDetails();
             });
        }
        //Fallback si aucun message reçu
        setTimeout(() => {
            if (!messageReceived) {
                this.handleDetails(); // Appel sans données LMS
            }
        }, 2000);
    }
    //Récupération du détails
    handleDetails() {
        if (!this.pageName || !this.recordId) {
            return;
        }
        let apexMethod;
        // Choix de la méthode Apex à appeler
        switch (this.pageName) {
            case 'Consommations':
                apexMethod = getPdsDetails;
                break;
            case 'Factures':
                apexMethod = getAssetDetails;
                break;
            default:
                console.log('Page inconnue :', this.pageName);
                return;
        }
        // Appel de la méthode choisie
        apexMethod({ recordId: this.recordId })
            .then(result => {
                if (result) {
                    this.data = result;
                    if (this.pageName.toLowerCase() === 'consommations') {
                        this.showStatus = false;
                        // Champs spécifiques à PDS
                        this.efName = result.siteName;
                        this.valueBloc1 = result.etat;
                        this.valueBloc2 = result.conso;
                        this.Emplacement = result.emplacement;
                        this.ModeReleve = result.modeReleve;
                        this.Matricule = result.matricule;
                        this.Fluide = result.fluide;
                        //this.diametre = this.diametre; //From LMS 
                    } else if (this.pageName.toLowerCase() === 'factures') {
                        this.showStatus = true;
                        // Utilisation des valeurs reçues via LMS
                        this.valueBloc1 = this.formatMontant(this.soldeFromLMS);
                        this.valueBloc2 = this.dateProchaineFromLMS;
                        // Champs spécifiques à Facture
                        this.efName = result.efName;
                        this.status = result.statut;
                        if (!result.statut || result.statut.trim() === '') {
                            this.showStatus = false;
                        }
                        this.matricule = result.matricule;
                        this.refContrat = result.referenceContrat;
                    }
                } else {
                    console.log('AJR Réponse vide de Apex');
                }
            })
            .catch(error => {
                console.log(' AJR Erreur lors de l’appel Apex :', error);
            });
    }
    handleVoirDetails(event){
        const encodedSiteName = encodeURIComponent(this.siteName);
        const baseUrl = 'espace-client/contrats/asset/Asset/Default';//his.baseUrl;
        const targetLink = `${basePath}/${baseUrl}?siteName=${encodedSiteName}&recordId=${this.recordId}`;
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: targetLink
            }
        });
    }

    handlePasserPrelevement(event){
        console.log('AJR dans handlePasserPrelevement');
    }
    formatMontant(montant) {
        if (!montant) return '';
        
        const montantNum = parseFloat(montant);
        if (isNaN(montantNum)) return '';

        return montantNum
            .toFixed(2) // deux décimales
            .replace(/\B(?=(\d{3})+(?!\d))/g, ' ') + ' €';
    }
}