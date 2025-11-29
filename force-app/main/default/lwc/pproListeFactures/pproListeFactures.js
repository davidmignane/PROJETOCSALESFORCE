import { LightningElement, api, wire, track } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import USER_ID from '@salesforce/user/Id';
import PPRO_MULTI_EF_FIELD from '@salesforce/schema/User.PPRO_MultiEF__c';
import getFactures from '@salesforce/apex/PPRO_FactureFlowCaller.getFactures';
import generateFile from '@salesforce/apex/PPRO_HandleFacturation.generateFile';
import getUniqueEFByUser from '@salesforce/apex/PPRO_ListeContratsController.getEFDataForUser';
import PPRO_previousPicto from '@salesforce/resourceUrl/PPRO_previousPicto';
import PPRO_nextPicto from '@salesforce/resourceUrl/PPRO_nextPicto';

const PAGE_SIZE = 3; // AJR à modifier 

export default class pproListeFactures extends LightningElement {
    @api recordId;
    @api assetId;
    isLoading = false;
    loadInputs = false;
    @api noData = false;
    PPRO_nextPicto = PPRO_nextPicto;
    PPRO_previousPicto= PPRO_previousPicto;
    @track factures = [];
    @track filteredFactures = [];
    @api listeFactures;
    @api dateprochaine;
    @api solde;
    @api odyCompte;
    dateProchaineFacture;
    soldeCourantCompte;
    isMultiEF;

    @track sortedBy = '';
    @track sortDirection = 'asc';
    @track searchKey = '';
    @track currentPage = 1;

    @wire(getRecord, { recordId: USER_ID, fields: [PPRO_MULTI_EF_FIELD] })
    wiredUser({ error, data }) {
        if (data) {
            //this.noData = true;
            this.isMultiEF = data.fields.PPRO_MultiEF__c.value;
            if (this.isMultiEF) {
                const urlParams = new URLSearchParams(window.location.search);
                this.assetId = urlParams.get('assetid');
                this.recordId = urlParams.get('_Title');
                console.log('AJR MultiEF → assetId:', this.assetId, 'efid:', this.recordId);
                this.loadInputs = true;
            } else {
                this.getUniqueEFByUser();
                console.log('AJR Utilisateur MonoEF → pas de lecture des paramètres');
                // Récupération de l'id via Apex si MonoEF 
                this.loadInputs = true;
            }
            this.loadFactures();
        } else if (error) {
            console.error('Erreur lors de la récupération du User :', error);
        }
    }
    get showSearch() {
        return !this.noData && !this.isLoading;
    }
    get showMsgError() {
        return this.noData && !this.isLoading;
    }

    loadFactures() {
        this.isLoading = true;
        getFactures({ recordId: this.recordId })
            .then(data => {
                this.factures = JSON.parse(data.listeFactures);
                this.dateprochaine = data.dateProchaineFacture;
                this.solde = data.soldeCourantCompte;
                this.odyCompte = data.odyCompte;
                if (
                    this.factures.length === 0
                ) {
                    this.noData = true;
                } else {
                    this.noData = false;
                    // Formatage des dates
                    this.factures = this.factures.map(facture => ({
                        ...facture,//,
                        status: facture.montantTtcRestantDu > 0 ? 'À payer' : 'Payée',
                        dateEcheance: this.formatCustomDate(facture.dateEcheance),
                        dateExtraction: this.formatCustomDate(facture.dateExtraction)
                    }));
                    this.filteredFactures = this.factures;
                }
                this.updateRowClasses();
            })
            .catch(error => {
                console.error('AJR Erreur lors du chargement des factures', error);
            })
            .finally(() => {
                this.isLoading = false;
            });
    }
    // Tri
    sortData(field) {
        const sorted = [...this.filteredFactures];
        sorted.sort((a, b) => {
            let v1 = a[field] || '';
            let v2 = b[field] || '';
            if (typeof v1 === 'string') v1 = v1.toLowerCase();
            if (typeof v2 === 'string') v2 = v2.toLowerCase();
            if (v1 === v2) return 0;
            return this.sortDirection === 'asc' ? (v1 > v2 ? 1 : -1) : (v1 < v2 ? 1 : -1);
        });
        this.filteredFactures = sorted;
        this.sortedBy = field;
        this.sortDirection = this.sortDirection === 'asc' ? 'desc' : 'asc';
        this.currentPage = 1;
        this.updateRowClasses();
    }

    sortByIdFacture() { this.sortData('idDocument'); }
    sortByDateFacture() { this.sortData('dateExtraction'); }
    sortByMontantTTC() { this.sortData('montantTtcFacture'); }
    sortByMontantRestant() { this.sortData('montantTtcRestantDu'); }
    sortByStatus() { this.sortData('Status'); }
    sortByDateEcheance() { this.sortData('dateEcheance'); }

    handleSearch(event) {
        this.searchKey = event.target.value;
        const normalize = str =>
            str.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();

        const searchKeyNormalized = normalize(this.searchKey.trim());

        // Filtrage des factures
        this.filteredFactures = this.factures.filter(facture => {
            const allValues = Object.values(facture).map(val =>
                normalize(String(val))
            );
            this.currentPage = 1;
            this.updateRowClasses();
            return allValues.some(val => val.includes(searchKeyNormalized));

        });
    }
    // Classe CSS pour le statut
    getStatusClass(status) {
        return status === 'Payée' ? 'status-badge status-actif' : 'status-badge status-inactif';
    }
    // Classe CSS pour les lignes + statut
    updateRowClasses() {
        this.filteredFactures = this.filteredFactures.map((facture, index) => {
            return {
                ...facture,
                rowClass: index % 2 === 0 ? 'row-white' : 'row-gray',
                statusClass: this.getStatusClass(facture.status)
            };
        });
    }

    // Pagination
    get paginatedFactures() {
        const start = (this.currentPage - 1) * PAGE_SIZE;
        const end = start + PAGE_SIZE;
        return this.filteredFactures.slice(start, end);
    }

    get totalPages() {
        return Math.ceil(this.filteredFactures.length / PAGE_SIZE) || 1;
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

    changePage(event) {
        const selectedPage = parseInt(event.target.dataset.page, 10);
        if (!isNaN(selectedPage) && selectedPage !== this.currentPage) {
            this.currentPage = selectedPage;
        }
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
    }
    get isFirstPage() {
        return this.currentPage === 1;
    }
    get isLastPage() {
        return this.currentPage === this.totalPages;
    }
    get prevArrowClass() {
        console.log('AJR test rotate');
        return this.isFirstPage ? 'arrow disabled' : 'arrow active rotate';
        
    }
    get nextArrowClass() {
        return this.isLastPage ? 'arrow disabled' : 'arrow active rotate';
    }

    

    //Barre de redimensionnement 
    handleResize(event) {
        this.isResizing = true;
        this.currentTh = event.target.parentElement;

        document.addEventListener('mousemove', this.resizeColumn.bind(this));
        document.addEventListener('mouseup', this.stopResize.bind(this));
    }

    resizeColumn(event) {
        if (this.isResizing && this.currentTh) {
            const newWidth = event.clientX - this.currentTh.getBoundingClientRect().left;
            const columnIndex = Array.from(this.currentTh.parentElement.children).indexOf(this.currentTh);

            this.currentTh.style.width = `${newWidth}px`;

            // Appliquer la largeur à tous les <td> de la même colonne
            const rows = this.template.querySelectorAll('tbody tr');
            rows.forEach(row => {
                const cell = row.children[columnIndex];
                if (cell) {
                    cell.style.width = `${newWidth}px`;
                }
            });
        }
    }
    stopResize() {
        this.isResizing = false;
        document.removeEventListener('mousemove', this.resizeColumn.bind(this));
        document.removeEventListener('mouseup', this.stopResize.bind(this));
    }

    //Export des données 
    handleDownload() {
        const headers = [
            'N° de facture',
            'Date de facture',
            'Montant TTC',
            'Montant restant',
            'Statut',
            'Date d\'échéance'
        ].join(';');

        const jsonFactures = JSON.stringify(this.factures.map(facture => {
            return {
                ...facture,
                status: facture.montantTtcRestantDu > 0 ? 'À payer' : 'Payée',
                dateFinalisation: this.formatCustomDate(facture.dateFinalisation),
                dateEcheance: this.formatCustomDate(facture.dateEcheance)
            };
        }));
        generateFile({ jsonFactures, headers })
            .then(result => {
                if (result) {
                    // Get the current date and time
                    const now = new Date();
                    const year = now.getFullYear();
                    const month = String(now.getMonth() + 1).padStart(2, '0');
                    const day = String(now.getDate()).padStart(2, '0');
                    const hours = String(now.getHours()).padStart(2, '0');
                    const minutes = String(now.getMinutes()).padStart(2, '0');
                    const seconds = String(now.getSeconds()).padStart(2, '0');
                    const fileName = `FileFactures-${year}${month}${day}-${hours}${minutes}${seconds}.csv`;
                    const link = document.createElement('a');
                    link.href = 'data:text/csv;charset=utf-8;base64,' + result;
                    link.target = '_blank';
                    link.download = fileName;
                    document.body.appendChild(link);
                    link.click();
                    document.body.removeChild(link);
                } else {
                    console.log('AJR No file content returned');
                }
            })
            .catch(error => {
                console.log('AJR Error generating file:', error);
            });
    }
    encodeSpecialCharacters(str) {
        // Encode special characters in UTF-8
        return str.normalize('NFD').replace(/[\u0300-\u036f]/g, '');
    }

    formatCustomDate(dateStr) {
        const datePart = dateStr.split('-')[0];
        return datePart;
    }

    getUniqueEF() {
        getUniqueEFByUser()
        if (data) {
            this.assets = data;
            console.log('AJR liste des assets from Apex', data);
            // Cas où un seul asset est retourné
            if (data.length === 1) {
                const asset = data[0];
                this.recordId = asset.EntiteFacturation__c;
                console.log('AJR → Entité de facturation unique :', this.recordId);
            }
        } else if (error) {
            console.error('Erreur lors de la récupération des Assets :', error);
        }
    }
}