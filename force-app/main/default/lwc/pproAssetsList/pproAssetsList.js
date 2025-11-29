import { LightningElement, wire, track, api } from 'lwc';
import getAssetsByUser from '@salesforce/apex/PPRO_AssetsListController.getEFDataForUser';
import { NavigationMixin } from 'lightning/navigation';
import basePath from '@salesforce/community/basePath';
import arrowLeft from '@salesforce/resourceUrl/PPRO_arrowLeft';
import arrowRight from '@salesforce/resourceUrl/PPRO_arrowRight';
import {  exportCsvWithTransform,loadPDS, resolveEFId, sortStatusByValue, sortData, handleResize } from 'c/pproUtility';
import { CurrentPageReference } from 'lightning/navigation';
import commonStyles from '@salesforce/resourceUrl/PPRO_commonStyles';

export default class pproAssetsList extends NavigationMixin(LightningElement) {
    @track assets = [];
    @track filteredAssets = [];
    @track sortedBy = '';
    @track sortDirection = 'asc';
    @track searchKey = '';
    @track currentPage = 1;
    @api showFactureDetails;
    @api showAssetList;
    @api pdsId;
    //Parametères exp pages 
    @api recordId;
    @api pageTitle;
    @api pageSize
    @api targetObjectName;
    @api targetPageName;
    @api baseUrl;
    isLoading = false;

    nameCol1 = 'PPRO_ODY_Compte_Id__c';
    nameCol2 = 'EntiteFacturation__c';
    nameCol3 = 'Site__c';
    nameCol4 = 'Matricule_compteur_actif__c';
    nameCol5 = 'StatutService__c';

    arrowLeft = `${arrowLeft}`;
    arrowRight = `${arrowRight}`;


    @wire(CurrentPageReference)
    async setCurrentPageReference(currentPageReference) {
        if (currentPageReference) { // Ajouter le cas Mono EF sur le champs directement TODO 
            const result = await resolveEFId(currentPageReference);
            this.assetId = result.recordId;
            this.recordId = result.recordId;
            this.siteName = result.siteName;

            if (this.assetId) {
                switch (true) {
                    case this.targetPageName === 'ppro_invoiceList__c':
                        this.navigateToNamedPage();
                        break;
                    case this.targetObjectName === 'Asset':
                        this.navigateToCustomPage();
                        break;
                    case this.targetObjectName === 'PDS__c':
                        this.handlePDSNavigation();
                        break;
                    default:
                        console.log('AJR Aucun cas spécifique', this.targetPageName);
                        break;
                }
            }
            else {
                try {
                    this.isLoading = true;
                    const data = await getAssetsByUser();
                    if (data) {
                        this.assets = data;
                        // MULTI EF
                        this.filteredAssets = data.map(asset => ({
                            ...asset,
                            name: asset.Site__r?.Name || '',
                            efName: asset.EntiteFacturation__r?.Name || ''
                        }));
                        this.updateRowClasses();
                        this.isLoading = false;
                    }
                } catch (error) {
                    console.error('Erreur lors de la récupération des assets', error);
                }
            }
        }
    }

    get showSearch() {
        return !this.isLoading;
    }

    async handlePDSNavigation() {
        try {
            const pdsResult = await loadPDS(this.assetId);
            switch (pdsResult.status) {
                case 'single':
                    const baseUrl =  'espace-client/consommations/pds/';
                    console.log('AJR mono PDS ou zero', this.targetPageName, this.baseUrl, pdsResult.data);
                    this.pdsId  =  pdsResult.data ; 
                    const targetLink = `${basePath}/${baseUrl}${this.pdsId}?assetId=${this.assetId}`;
                    console.log('AJR pds link', targetLink);
                    this[NavigationMixin.Navigate]({
                        type: 'standard__webPage',
                        attributes: {
                            url: targetLink
                        }
                    });
                    break;
                case 'empty':
                case 'multiple':
                    this.navigateToCustomPage();
                    break;
                default:
                    console.warn('AJR statut PDS inconnu', pdsResult.status);
                    break;
            }
        } catch (error) {
            console.error('Erreur lors du chargement PDS', error);
        }
    }
    //Tri 
    sortedField = '';

    sortByField(event) {
        const fieldName = event.target.dataset.field;
        this.sortDirection = this.sortDirection === 'asc' ? 'desc' : 'asc';
        this.sortedField = fieldName;
        this.filteredAssets = sortData(this.filteredAssets, fieldName, this.sortDirection);
        this.updateRowClasses();
    }
    sortByStatus() {
        this.filteredAssets = sortStatusByValue(this.filteredAssets, this.nameCol5, this.sortDirection, 'site');
        this.sortDirection = this.sortDirection === 'asc' ? 'desc' : 'asc';
        this.updateRowClasses();
    }
    getStatusClass(status) {
        if (!status) {
            return '';
        }
        return status === 'Actif' ? 'status-badge status-actif' : 'status-badge status-inactif';
    }
    // Recherche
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

        this.filteredAssets = this.assets
            .filter(asset =>
                deepValues(asset).some(value =>
                    value &&
                    normalize(value.toString()).includes(searchKeyNormalized)
                )
            )
            .map(asset => ({
                ...asset,
                name: asset.Site__r?.Name || '',
                efName: asset.EntiteFacturation__r?.Name || ''
            }));

        this.currentPage = 1;
        this.updateRowClasses();
    }
    // Classe CSS pour les lignes + statut
    updateRowClasses() {
        this.filteredAssets = this.filteredAssets.map((asset, index) => {
            return {
                ...asset,
                rowClass: index % 2 === 0 ? 'row-white' : 'row-gray',
                statusClass: this.getStatusClass(asset.StatutService__c)
            };
        });
    }

    //Méthode appeleé lors du Multi EF 
    handleSelect(event) {
        this.recordId = event.target.dataset.id;
        this.assetId = event.target.dataset.id;
        this.siteName = event.target.dataset.sitename;
        console.log('AJR selected record', this.assetId, this.siteName, this.targetPageName);
        if (this.targetPageName === 'PDS_List__c') {
            this.handlePDSNavigation();
        } else if (this.targetPageName === 'ppro_invoiceList__c') {
            this.navigateToNamedPage();
        } else if (this.targetObjectName === 'Asset') {
            this.navigateToCustomPage();
        }
    }
    navigateToNamedPage() {
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                name: this.targetPageName
            },
            state: {
                recordId: this.recordId,
                siteName: this.siteName
            }
        });
    }

    navigateToCustomPage() {
        const encodedSiteName = encodeURIComponent(this.siteName);
        const baseUrl = this.baseUrl;
       //const targetLink = `${basePath}/${baseUrl}?siteName=${encodedSiteName}&recordId=${this.recordId}`;
        const targetLink = `${basePath}/${baseUrl}?siteName=${encodedSiteName}&recordId=${this.recordId}`;
        console.log('AJR navigateToCustomPage', this.assetId);
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: targetLink
            }
        });
    }

    // Pagination
    get paginatedAssets() {
        const start = (this.currentPage - 1) * this.pageSize;
        const end = start + this.pageSize;
        return this.filteredAssets.slice(start, end);
    }

    get totalPages() {
        return Math.ceil(this.filteredAssets.length / this.pageSize) || 1;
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

    handleDownload() {
        const headers = [
            'Référence contrat',
            'Entité',
            'Nom/Adresse du site',
            'Matricule compteur',
            'Statut'
        ];

        const jsonKeys = [
            'idDocument',
            'efName',
            'name',
            'matricule',
            'statut'
        ];
        exportCsvWithTransform({
            records: this.assets,
            headers,
            jsonKeys,
            filePrefix: 'FileSites',
            jsonKey: 'jsonSites',
            transformFn: (asset) => ({
                idDocument: asset.PPRO_ODY_Compte_Id__c,
                name: asset.Site__r?.Name || '',
                efName: asset.EntiteFacturation__r?.Name || '',
                matricule: asset.Matricule_compteur_actif__c,
                statut: asset.StatutService__c
            })
        });
    }
}