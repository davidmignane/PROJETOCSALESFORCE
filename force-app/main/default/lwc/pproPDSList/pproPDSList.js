import { LightningElement, wire, track, api } from 'lwc';
import getPDSByAsset from '@salesforce/apex/PPRO_PDSListController.getPDSByAsset';
import { NavigationMixin } from 'lightning/navigation';
import { CurrentPageReference } from 'lightning/navigation';
import { loadStyle } from 'lightning/platformResourceLoader';
import commonStyles from '@salesforce/resourceUrl/PPRO_commonStyles';
import arrowLeft from '@salesforce/resourceUrl/PPRO_arrowLeft';
import arrowRight from '@salesforce/resourceUrl/PPRO_arrowRight';
import basePath from '@salesforce/community/basePath';
import { resolveEFId, sortData, handleResize } from 'c/pproUtility';

export default class pproPdsList extends NavigationMixin(LightningElement) {
    @track objectList = [];
    @track filteredObjectList = [];
    @track sortedBy = '';
    @track sortDirection = 'asc';
    @track searchKey = '';
    @track currentPage = 1;
    @api siteName;
    @api noData = false;
    //Parametères exp pages 
    @api pageTitle;
    @api pageSize
    @api targetObjectName;
    @api targetPageName;
    @api recordId;
    @api pdsId; 
    @api baseUrl;

    //Nom des colonnes 
    nameCol1 = 'Name';
    nameCol2 = 'ModeRelevePDS__c';
    nameCol3 = 'MatriculeCompteurActif__c';
    nameCol4 = 'PPRO_Etat_PDS__c';

    arrowLeft = `${arrowLeft}`;
    arrowRight = `${arrowRight}`;

    connectedCallback() {
        loadStyle(this, commonStyles);
    }

    @wire(CurrentPageReference)
    async setCurrentPageReference(currentPageReference) {
        if (currentPageReference) {
            //console.log('AJR currentPageReference', this.recordId);
            const result = await resolveEFId(currentPageReference);
            this.recordId = result.recordId;
            this.siteName = result.siteName;
            if (this.recordId) {
                console.log('AJR currentPageReference', this.recordId);
                this.loadPDS();
            }
        }
    }
    async loadPDS() {
        try {
            this.noData
            const data = await getPDSByAsset({ assetId: this.recordId });
            if (data.length === 0 ){
                this.noData= true;
            } else{
            this.noData= false;
            this.objectList = data;
            this.filteredObjectList = [...data];
            this.updateRowClasses();
            }
        } catch (error) {
            console.error('Erreur lors du chargement des PDS:', error);
        }
    }
    // Classe CSS pour le statut
    getStatusClass(etat) {
        return etat === 'En service' ? 'status-badge status-actif' : 'status-badge status-inactif';
    }

    // Action "Sélectionner"
    handleSelect(event) {
        console.log('AJR handleseelct pds', this.targetPageName);
        const selectedRecordId = event.target.dataset.id;
        this.pdsId = selectedRecordId ; 
        this.navigateToCustomPage();
    }
    navigateToCustomPage() {
        const baseUrl = this.baseUrl;
        const encodedSiteName = encodeURIComponent(this.siteName);
       // const targetLink = `${basePath}/${baseUrl}${this.pdsId}`;
       console.log('AJR navigateToCustomPage recordId', this.recordId);
        const targetLink = `${basePath}/${baseUrl}${this.pdsId}?assetId=${this.recordId}`;
        console.log('AJR pds link', targetLink);
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: targetLink
                }
            });
        } 
    //Classe CSS pour les lignes + statut
    updateRowClasses() {
        this.filteredObjectList = this.filteredObjectList.map((record, index) => {
            return {
                ...record,
                rowClass: index % 2 === 0 ? 'row-white' : 'row-gray',
                statusClass: this.getStatusClass(record.PPRO_Etat_PDS__c)
            };
        });
    }
    // Pagination
    get paginatedObjectList() {
        const start = (this.currentPage - 1) * this.pageSize;
        const end = start + this.pageSize;
        return this.filteredObjectList.slice(start, end);
    }

    get totalPages() {
        return Math.ceil(this.filteredObjectList.length / this.pageSize) || 1;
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
    // Tri

        
    sortedField = '';
    sortByField(event) {
        const fieldName = event.target.dataset.field;
        this.sortDirection = this.sortDirection === 'asc' ? 'desc' : 'asc';
        this.sortedField = fieldName;
        this.filteredObjectList = sortData(this.filteredObjectList, fieldName, this.sortDirection);
        this.updateRowClasses();
    }


    get isFirstPage() {
        return this.currentPage === 1;
    }
    get isLastPage() {
        return this.currentPage === this.totalPages;
    }
    get prevArrowClass() {
        return this.isFirstPage ? 'arrow disabled' : 'arrow';
    }
    get nextArrowClass() {
        return this.isLastPage ? 'arrow disabled' : 'arrow';
    }

    //Barre de redimensionnement 
    isResizing = false;
    currentTh;

    handleResize(event) {
        handleResize(this, event);
    }


}