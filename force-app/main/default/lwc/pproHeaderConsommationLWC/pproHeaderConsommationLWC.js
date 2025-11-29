import { LightningElement, api, track, wire } from 'lwc';
import getPdsDetails from '@salesforce/apex/PPRO_HandleFacturation.getPdsDetails';
import backgroundImgHeader from '@salesforce/resourceUrl/PPRO_BackgroundHeaderConsommation';
import backgroundImgHeaderMobile from '@salesforce/resourceUrl/PPRO_BackgroundHeaderConsommationMobile';
import SeparateurHeaderConsommation from '@salesforce/resourceUrl/PPRO_SeparateurHeaderConsommation';
import { CurrentPageReference } from 'lightning/navigation';

export default class pproHeaderConsommationLWC extends LightningElement {
    @track pds;
    @track isFactureARegler = true; 
    @api recordId; 
    Emplacement;
    ModeReleve;
    Matricule;
    Etat;
    Consommation;
    Pdsname;
    data;
    @api diametre;
    @api recordid;
    @api pdsId;
    @api jsonPds; 
    backgroundStyle = `background-image: url(${backgroundImgHeader});background-size: cover;background-repeat: no-repeat;background-position: center;width:auto;`;
    SeparateurHeaderConsommation = SeparateurHeaderConsommation;
    /*
    get jsonData() {
        return this.data ? JSON.stringify(this.data, null, 2) : 'Pas de données';
    }*/
    connectedCallback() {
        console.log('AJR dans TitleBloc1', this.TitleBloc1);
        console.log('AJR dans TitleBloc2', this.TitleBloc2);
        console.log('AJR dans TitleBloc3', this.TitleBloc3);
        const screenWith = window.innerWidth;
        if (screenWith <= 768){
            this.backgroundStyle = `background-image: url(${backgroundImgHeaderMobile});background-size: cover;background-repeat: no-repeat;background-position: center;width:auto;`;
        }
        
        console.log('AJR dans LWC pproHeaderConsommationLWC:', screenWith);
        try {
            this.handleGetAsset();
        } catch (error) {
            console.error('Erreur lors du chargement du PDS:', error);
        }
    }
  
    handleGetAsset() {
        getPdsDetails({
            pdsId: this.recordid})
            .then((result) => {
                if (result) {
                    try {
                        console.log('AJR dans this.Consommation', result);
                        this.data = result;
                        this.Emplacement = result.Emplacement;
                        this.ModeReleve = result.ModeReleve;
                        this.Matricule = result.Matricule;
                        this.Etat =result.Etat;
                        this.Fluide =result.Fluide;
                        console.log('AJR dans this.Consommation', result.Conso);
                        this.Consommation =result.Conso ;//+ ' m\u00B3';
                        this.Pdsname= result.Pdsname;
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