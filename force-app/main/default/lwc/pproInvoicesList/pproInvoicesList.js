import { LightningElement, api, wire, track } from 'lwc';
import getFactures from '@salesforce/apex/PPRO_FactureFlowCaller.getFactures';
import PPRO_previousPicto from '@salesforce/resourceUrl/PPRO_previousPicto';
import PPRO_nextPicto from '@salesforce/resourceUrl/PPRO_nextPicto';
import { CurrentPageReference } from 'lightning/navigation';
import PPRO_FACTURES_CHANNEL from '@salesforce/messageChannel/PPRO_FacturesMessageChannel__c';
import { publish, MessageContext } from 'lightning/messageService';
import { resolveEFId, sortStatusByValue, formatCustomDate, handleResize } from 'c/pproUtility';
import { exportCsvWithTransform, sortData } from 'c/pproUtility';
import { loadStyle } from 'lightning/platformResourceLoader';
import commonStyles from '@salesforce/resourceUrl/PPRO_commonStyles';
import arrowLeft from '@salesforce/resourceUrl/PPRO_arrowLeft';
import arrowRight from '@salesforce/resourceUrl/PPRO_arrowRight';


export default class pproInvoicesList extends LightningElement {
    @api recordId;
    isLoading = false;
    @api noData = false;
    PPRO_nextPicto = PPRO_nextPicto;
    PPRO_previousPicto = PPRO_previousPicto;
    @track factures = [];
    @track filteredFactures = [];
    @api listeFactures;
    @api dateprochaine;
    @api solde;
    @api odyCompte;
    dateProchaineFacture;
    soldeCourantCompte;
    isMultiEF;
    @api assets;
    @track sortedBy = '';
    @track sortDirection = 'asc';
    @track searchKey = '';
    @track currentPage = 1;

    //Parametères exp pages 
    @api pageTitle;
    @api pageSize;
    @api targetObjectName;
    @api targetPageName;
    @api baseUrl;

    nameCol1 = 'idDocument';
    nameCol2 = 'dateExtraction';
    nameCol3 = 'montantTtcFacture';
    nameCol4 = 'montantTtcRestantDu';
    nameCol5 = 'Status';
    nameCol6 = 'dateEcheance';

    arrowLeft = `${arrowLeft}`;
    arrowRight = `${arrowRight}`;

    connectedCallback() {
        loadStyle(this, commonStyles);
    }

    @wire(CurrentPageReference)
    async setCurrentPageReference(currentPageReference) {
        if (currentPageReference) {
            const result = await resolveEFId(currentPageReference);
            this.recordId = result.recordId;
            this.siteName = result.siteName;
            if (this.recordId) {
                this.loadFactures();
            }
        }
    }

    get showSearch() {
        return !this.noData && !this.isLoading;
    }
    get showMsgError() {
        return this.noData && !this.isLoading;
    }
    @wire(MessageContext)
    messageContext;

    loadFactures() {
        this.isLoading = true;
        getFactures({ recordId: this.recordId })
            .then(data => {
                this.factures = JSON.parse(data.listeFactures);
                console.log('AJR data invoiceliste', data);
                this.dateprochaine = data.dateProchaineFacture;
                this.solde = data.soldeCourantCompte;
                this.odyCompte = data.odyCompte;
                //Envoi via LMS
                const payload = {
                    solde: this.solde,
                    dateProchaineFacture: this.dateprochaine,
                    recordId: this.recordId,
                    siteName: this.siteName
                };
                publish(this.messageContext, PPRO_FACTURES_CHANNEL, payload);
                if (
                    this.factures.length === 0
                ) {
                    this.noData = true;
                    this.isLoading = false;
                } else {
                    this.noData = false;
                    this.isLoading = false;
                    // Formatage des dates
                    this.factures = this.factures.map(facture => ({
                        ...facture,
                        status: facture.montantTtcRestantDu > 0 ? 'À payer' : 'Payée',
                        dateEcheance: this.formatCustomDate(facture.dateEcheance)
                    }));
                    this.filteredFactures = this.factures;
                    console.log('AJR load factures avant updateRowClasses:', this.filteredFactures);
                    this.updateRowClasses();
                }
            })
            .catch(error => {
                this.noData = true;
                this.isLoading = false;
                console.error('AJR Erreur lors du chargement des factures', error);
            })
    }

    //Tri
    sortedField = '';
    sortByField(event) {
        const fieldName = event.target.dataset.field;
        console.log('AJR sortByField',fieldName );
        this.sortDirection = this.sortDirection === 'asc' ? 'desc' : 'asc';
        this.sortedField = fieldName;
        this.filteredFactures = sortData(this.filteredFactures, fieldName, this.sortDirection);
        this.updateRowClasses();
    }
    handleSearch(event) {
        this.searchKey = event.target.value;

        const normalize = str =>
            str.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();

        const searchKeyNormalized = normalize(this.searchKey.trim());

        const deepValues = obj => {
            const values = [];
            for (const key in obj) {
                if (obj[key] && typeof obj[key] === "object") {
                    values.push(...deepValues(obj[key]));
                } else {
                    values.push(obj[key]);
                }
            }
            return values;
        };

        this.filteredFactures = this.factures
            .filter(facture =>
                deepValues(facture).some(value =>
                    value &&
                    normalize(value.toString()).includes(searchKeyNormalized)
                )
            )
            .map(facture => ({
                ...facture,
                status: facture.montantTtcRestantDu > 0 ? 'À payer' : 'Payée',
                dateEcheance: this.formatCustomDate(facture.dateEcheance)
            }));

        this.currentPage = 1;
        this.updateRowClasses();
    }
    // Classe CSS pour le statut
    getStatusClass(status) {
        return status === 'Payée' ? 'status-badge status-actif' : 'status-badge status-inactif';
    }

    handleConsulter(event) {
        const selectedFacture = event.target.dataset.url;
        if (selectedFacture) {
            // Stocker dans localStorage
            localStorage.setItem('derniereFacture', JSON.stringify(selectedFacture));
            // Ouvrir le lien s'il existe
            if (selectedFacture) {
                window.open(selectedFacture, '_blank');
            } else {
                console.log('AJR URL de facture non trouvée');
            }
        }
    }
    handleDownloadFacture(event) {
        const selectedFacture = event.target.dataset.id;
        const dowloadCmp = this.template.querySelector('c-ppro-telecharger-pdf');
        if (dowloadCmp) {
            dowloadCmp.numeroFacture = selectedFacture;
            dowloadCmp.idClient = this.odyCompte;
            dowloadCmp.downloadFacture();
        }
    }

    handleDownload() {
        const headers = [
            'N° de facture',
            'Date de facture',
            'Montant TTC',
            'Montant restant',
            'Statut',
            'Date d\'échéance'
        ];

        const jsonKeys = [
            'numeroFacture',
            'dateFacture',
            'montantTTC',
            'montantRestant',
            'statut',
            'dateEcheance'
        ];
        exportCsvWithTransform({
            records: this.factures,
            headers,
            jsonKeys,
            filePrefix: 'FileFactures',
            jsonKey: 'jsonFactures',
            transformFn: (facture) => ({
                numeroFacture: facture.idDocument,
                dateFacture: formatCustomDate(facture.dateFinalisation),
                montantTTC: facture.montantTtcFacture,
                montantRestant: facture.montantTtcRestantDu,
                statut: facture.status,
                dateEcheance: formatCustomDate(facture.dateEcheance)
            })
        });
    }

    formatCustomDate(dateStr) {
        if (!dateStr) return null;
        return dateStr.split('-')[0];
    } 
   
    //Barre de redimensionnement 
    isResizing = false;
    currentTh;

    handleResize(event) {
        console.log('AJR resizable');
        handleResize(this, event);
    }

    // Classe CSS pour les lignes + statut
     updateRowClasses() {
        this.filteredFactures = this.filteredFactures.map((facture, index) => {
            return {
                ...facture,
                rowClass: index % 2 === 0 ? 'row-white' : 'row-gray',
                statusClass:this.getStatusClass(facture.status)
            };
        });
    } 

    // Pagination
    get paginatedFactures() {
        const start = (this.currentPage - 1) * this.pageSize;
        const end = start + this.pageSize;
        return this.filteredFactures.slice(start, end);
    }

    get totalPages() {
        return Math.ceil(this.filteredFactures.length / this.pageSize) || 1;
    }

    get pageNumbers() {
        return Array.from({ length: this.totalPages }, (_, i) => {
            const page = i + 1;
            return {
                number: page,
                dotClass: page === this.currentPage ? 'page-dot active' : 'page-dot'
            };
        });
    }

    prevPage() {
        if (this.currentPage > 1) {
            this.currentPage--;
        }
    }

    nextPage() {
        if (this.currentPage < this.totalPages) {
            this.currentPage++;
        }
    }

    get prevArrowClass() {
        return this.isFirstPage ? 'arrow disabled' : 'arrow active';
    }

    get nextArrowClass() {
        return this.isLastPage ? 'arrow disabled' : 'arrow active';
    }

    changePage(event) {
        const selectedPage = parseInt(event.target.dataset.page, 10);
        if (!isNaN(selectedPage) && selectedPage !== this.currentPage) {
            this.currentPage = selectedPage;
        }
    }
    get isFirstPage() {
        return this.currentPage === 1;
    }
    get isLastPage() {
        return this.currentPage === this.totalPages;
    }
}