import { LightningElement, track, api, wire } from 'lwc';
import getHistoriquePds from '@salesforce/apex/PPRO_PDSListController.getHistoriquePds';
import getJwtToken from '@salesforce/apex/PPRO_PDSListController.getJwtToken';
import smartCoachHTML from '@salesforce/resourceUrl/PPRO_SmartCoach';
import getPdsDetails from '@salesforce/apex/PPRO_PDSListController.getRecordData';
import { CurrentPageReference } from 'lightning/navigation';
import { publish, MessageContext } from 'lightning/messageService';
import PPRO_PDS_CHANNEL from '@salesforce/messageChannel/PPRO_PDSMessageChannel__c';
import { exportCsvWithTransform, updateRowClasses, formatCustomDate, handleResize, sortData } from 'c/pproUtility';
import { loadStyle } from 'lightning/platformResourceLoader';
import commonStyles from '@salesforce/resourceUrl/PPRO_commonStyles';
import arrowLeft from '@salesforce/resourceUrl/PPRO_arrowLeft';
import arrowRight from '@salesforce/resourceUrl/PPRO_arrowRight';

export default class pproHistoriquePds extends LightningElement {
    @track smartCoachHtmlUrl;
    @track showComponent = false;
    @api recordId;
    @api assetId;
    @api diametre;
    @api jsonPds;
    error;
    servicePoint;
    contractDate;
    //from EXP Cloud 
    @api titleBloc1;
    @api titleBloc2;
    @api siteName;
    @api pageName;
    @api targetObjectName;
    @api pageSize;

    //Déclaration des noms des colonnes 
    @api titleCol1 = 'Date de relève';
    @api titleCol2 = 'Mode de relève';
    @api titleCol3 = 'Index';
    @api titleCol4 = 'Consommation';

    arrowLeft = `${arrowLeft}`;
    arrowRight = `${arrowRight}`;


    handleIframeLoad(event) {
        console.log('AJR  redimensionner iframe');
    }

    loadPdsData() {
        getPdsDetails({ recordId: this.recordId, assetId: this.assetId })
            .then((data) => {
                console.log('AJR coach Data', data);
                const isEmpty = !data || Object.keys(data).length === 0;
                this.showComponent = !isEmpty;

                if (!this.showComponent) {
                    this.servicePoint = null;
                    this.contractDate = null;
                    return null;
                }

                this.servicePoint = data.servicePoint;
                this.contractDate = data.contractDate;

                // Appel du token
                return getJwtToken({
                    servicePoint: this.servicePoint,
                    contractDate: this.contractDate
                });
            })
            .then((token) => {
                if (token) {
                    this.smartCoachHtmlUrl = `${smartCoachHTML}?token=${encodeURIComponent(token)}`;
                }
            })
            .catch((error) => {
                console.error('AJR Erreur lors de la récupération des infos PDS ou du token:', error);
                this.error = error;
                this.showComponent = false;
                this.servicePoint = null;
                this.contractDate = null;
            });
    }

    @wire(MessageContext)
    messageContext;

    isLoading = true;
    noData= false;

    async loadHistoriquePds() {
    this.isLoading = true;
    try {
        const data = await getHistoriquePds({ recordId: this.recordId });
        console.log('AJR data: ', Object.keys(data).length, data);
        const listePds = JSON.parse(data?.listePds || '[]');
        this.noData = !data || Object.keys(data).length === 0 || listePds.length === 0;

        if (this.noData) {
            this.isLoading = false;
            return;
        }
        // Cas avec données
        this.objectList = listePds;
        this.diametre = data.diametre;
        publish(this.messageContext, PPRO_PDS_CHANNEL, { diametre: this.diametre });
        // Formatage
        this.objectList = this.objectList.map(obj => ({
            ...obj,
            horodateReleve: formatCustomDate(obj.horodateReleve),
            index: obj.index ? parseInt(obj.index, 10) : 0,
            consommation: obj.consommation ? parseInt(obj.consommation, 10) : 0
        }));

        this.filteredObjectList = updateRowClasses(this.objectList);
        this.isLoading = false;
    } catch (error) {
        this.noData = true;
        this.isLoading = false;
        console.error('Erreur lors du chargement des PDS:', error);
    }
}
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

    @track objectList = [];
    @track filteredObjectList = [];
    @track sortedBy = '';
    @track sortDirection = 'asc';
    @track searchKey = '';
    @track currentPage = 1;

    handleDownload() {
        const headers = [
            'Date de relève',
            'Mode de relève',
            'Index',
            'Consommation'
        ];
        const jsonKeys = [
            'horodateReleve',
            'sourceReleve',
            'index',
            'consommation'
        ];
        exportCsvWithTransform({
            records: this.objectList,
            headers: headers,
            jsonKeys,
            filePrefix: 'FilePDS',
            jsonKey: 'jsonPDS',
            transformFn: (pds) => ({
                horodateReleve: formatCustomDate(pds.horodateReleve),
                sourceReleve: pds.sourceReleve,
                index: pds.index,
                consommation: pds.consommation + ' m³'
            })
        });
    }
    @wire(CurrentPageReference)
        setCurrentPageReference(ref) {
            this.currentPageReference = ref;
        }

    connectedCallback() {
        if (this.currentPageReference) {
            this.recordId = this.currentPageReference.attributes?.recordId;
            this.assetId = this.currentPageReference.state?.assetId;
        }
        loadStyle(this, commonStyles);
          if (this.recordId) {
            this.loadPdsData();
            this.loadHistoriquePds();
        }
    }

     updateRowClasses() {
         this.filteredObjectList = updateRowClasses(this.filteredObjectList);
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
    //Redimensionnement
    isResizing = false;
    currentTh;

    handleResize(event) {
        handleResize(this, event);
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