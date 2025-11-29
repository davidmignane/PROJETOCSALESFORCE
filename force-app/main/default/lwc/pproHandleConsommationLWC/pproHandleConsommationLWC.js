import { LightningElement, track, api, wire } from 'lwc';
import getJwtToken from '@salesforce/apex/PPRO_HandleConsommation.getJwtToken';
import smartCoachHTML from '@salesforce/resourceUrl/PPRO_SmartCoachWrapper';
import getPdsDetails from '@salesforce/apex/PPRO_HandleConsommation.getRecordData';
import generateFile from '@salesforce/apex/PPRO_HandleConsommation.generateFile';

export default class pproHandleConsommationLWC extends LightningElement {
    @track smartCoachHtmlUrl;
    @track showComponent = false;
    @api recordId;
    @api recordid;
    @api diametre;
    @api showdiametre;
    @api jsonPds;
    @api pds = [];
    @api idPds;
    factures = [];
    error;
    servicePoint;
    contractDate;

    handleIframeLoad(event) {
        console.log('AJR  redimensionner iframe');
    }

    get flowInputVariables() {
        return [
            {
                name: 'recordId',
                type: 'String',
                value: this.recordId
            }
        ];
    }
    loadPdsData() {
        getPdsDetails({ recordId: this.recordId })
            .then((data) => {
                const isEmpty = !data || Object.keys(data).length === 0;
                this.showComponent = !isEmpty;
                if (this.showComponent === true) {
                    this.servicePoint = data.servicePoint;
                    this.contractDate = data.contractDate;
                    // Appel du token
                    return getJwtToken({
                        servicePoint: this.servicePoint,
                        contractDate: this.contractDate
                    });
                } else {
                    this.servicePoint = null;
                    this.contractDate = null;
                    return null;
                }
            })
            .then((token) => {
                console.log('AJR token', token);
                if (token) {
                    this.smartCoachHtmlUrl = `${smartCoachHTML}?token=${encodeURIComponent(token)}`;
                }
            })
            .catch((error) => {
                this.error = error;
                this.showComponent = false;
                this.servicePoint = null;
                this.contractDate = null;
                console.log('AJR Erreur lors de la récupération des infos PDS ou du token:', error);
            });
    }

    handleStatusChange(event) {
        const status = event.detail.status;
        if (status === 'FINISHED' || status === 'STARTED') {
            const outputVariables = event.detail.outputVariables;
            outputVariables.forEach(variable => {
                if (variable.name === 'diametre') {
                    this.diametre = variable.value;
                } if (variable.name === 'jsonPds') {
                    this.jsonPds = variable.value;
                    let facturesFromJson = JSON.parse(this.jsonPds);
                    this.factures = facturesFromJson.map(record => ({
                        ...record
                    }));
                }
            });
        }
    }

    connectedCallback() {
        this.loadPdsData();
    }
    /*
    handleIframeLoad() {
        const iframe = this.template.querySelector('iframe');
        if (iframe) {
            iframe.style.height = `${window.innerHeight}px`;
        }
    }*/
    @track selectedTab = 'historique';

    get isHistorique() {
        return this.selectedTab === 'historique';
    }
    get isSuivi() {
        return this.selectedTab === 'suivi';
    }

    get tabClassHistorique() {
        return this.selectedTab === 'historique' ? 'tab selected' : 'tab';
    }
    get tabClassSuivi() {
        return this.selectedTab === 'suivi' ? 'tab selected' : 'tab';
    }

    selectSuivi() {
        console.log('AJR dans selectSuivi');
        if (document.activeElement) {
            document.activeElement.blur();
        }
        this.selectedTab = 'suivi';
    }

    selectHistorique() {
        if (document.activeElement) {
            document.activeElement.blur();
        }
        this.selectedTab = 'historique';
    }

    handleExport() {
        const jsonFactures = JSON.stringify(this.factures.map(facture => {
            return {
                ...facture
            };
        }));
        const headers = [
            'Date de relève',
            'Mode de relève',
            'Index',
            'Consommation'
        ].join(';');
        generateFile({ jsonPds: jsonFactures, headers: headers })
            .then(result => {
                if (result) {
                    const now = new Date();
                    const year = now.getFullYear();
                    const month = String(now.getMonth() + 1).padStart(2, '0');
                    const day = String(now.getDate()).padStart(2, '0');
                    const hours = String(now.getHours()).padStart(2, '0');
                    const minutes = String(now.getMinutes()).padStart(2, '0');
                    const seconds = String(now.getSeconds()).padStart(2, '0');
                    const fileName = `Historiques-${year}${month}${day}-${hours}${minutes}${seconds}.csv`;
                    const link = document.createElement('a');
                    link.href = 'data:text/csv;charset=utf-8;base64,' + result;
                    link.target = '_blank';
                    link.download = fileName;
                    document.body.appendChild(link);
                    link.click();
                    document.body.removeChild(link);
                } else {
                    console.error('AJR No file content returned');
                }
            })
            .catch(error => {
                console.error('AJR Error generating file:', this.factures);
            });
    }
}