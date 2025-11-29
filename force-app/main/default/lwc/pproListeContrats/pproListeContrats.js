import { LightningElement, wire, track, api } from 'lwc';
import getAssetsByUser from '@salesforce/apex/PPRO_ListeContratsController.getEFDataForUser';
import { NavigationMixin } from 'lightning/navigation';

//const PAGE_SIZE = 4; // AJR à modifier  dans un paramètre 

export default class pproListeContrats extends NavigationMixin(LightningElement) {
    @track assets = [];
    @track filteredAssets = [];
    @track sortedBy = '';
    @track sortDirection = 'asc';
    @track searchKey = '';
    @track currentPage = 1;
    @api showFactureDetails;
    @api showAssetList;

    //Parametères exp pages 
    @api pageTitle;
    @api pageSize; 
    @api targetObjectName;
    @api targetPageName;

    @wire(getAssetsByUser)
    wiredAssets({ error, data }) {
        if (data) {
            this.assets = data;
            console.log('AJR liste des contrats from Apex', data);
            this.filteredAssets = [...data];
            this.updateRowClasses();
        }
    }
    // Tri
    sortData(field) {
        const sorted = [...this.filteredAssets];
        sorted.sort((a, b) => {
            let v1 = a[field] || '';
            let v2 = b[field] || '';
            if (typeof v1 === 'string') v1 = v1.toLowerCase();
            if (typeof v2 === 'string') v2 = v2.toLowerCase();
            if (v1 === v2) return 0;
            return this.sortDirection === 'asc' ? (v1 > v2 ? 1 : -1) : (v1 < v2 ? 1 : -1);
        });
        this.filteredAssets = sorted;
        this.sortedBy = field;
        this.sortDirection = this.sortDirection === 'asc' ? 'desc' : 'asc';
        this.currentPage = 1;
        this.updateRowClasses();
    }

    sortByName() { this.sortData('Name'); }
    sortByCompte() { this.sortData('PPRO_ODY_Compte_Id__c'); }
    sortByEntite() { this.sortData('EntiteFacturation__c'); }
    sortBySite() { this.sortData('Site__c'); }
    sortByMatricule() { this.sortData('Matricule_compteur_actif__c'); }
    sortByStatus() { this.sortData('Status'); }

    // Recherche


    /* this.searchKey = event.target.value; // garde la saisie telle quelle
 
     const normalize = str =>
         str.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
 
     const searchKeyNormalized = normalize(this.searchKey.trim());
 
     this.filteredAssets = this.assets.filter(asset =>
         Object.values(asset).some(value =>
             value &&
             normalize(value.toString()).includes(searchKeyNormalized)
         )
     );
     this.currentPage = 1;
     this.updateRowClasses();
 }*/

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

        this.filteredAssets = this.assets.filter(asset =>
            deepValues(asset).some(value =>
                value &&
                normalize(value.toString()).includes(searchKeyNormalized)
            )
        );

        this.currentPage = 1;
        this.updateRowClasses();
    }
    // Classe CSS pour le statut
    getStatusClass(status) {
        return status === 'Actif' ? 'status-badge status-actif' : 'status-badge status-inactif';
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

    // Pagination
    get paginatedAssets() {
        const start = (this.currentPage - 1) * this.pageSize;
        const end = start + this.pageSize;
        return this.filteredAssets.slice(start, end);
    }

    get totalPages() {
        return Math.ceil(this.filteredAssets.length / this.pageSize) || 1;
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
    // Action "Sélectionner"
    handleSelect(event) {
        const selectedAssetId = event.target.dataset.id;
        const selectedEFId = event.target.dataset.efid;
        console.log('AJR assetid :', selectedAssetId, 'EFid:', selectedEFId);

        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                name:  this.targetPageName, //'PPRO_Invoice_Detail__c'
            },
            state: {
                _Object: this.targetObjectName,//  'EntiteFacturation__c',
                assetid: selectedAssetId,
                _Title: selectedEFId
            }
        });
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
    /*
        renderedCallback() {
        const headers = this.template.querySelectorAll('.resizable');
    
        headers.forEach(th => {
            if (!th.querySelector('.resize-handle')) {
                const handle = document.createElement('div');
                handle.className = 'resize-handle';
                th.appendChild(handle);
                let startX, startWidth;
    
                handle.addEventListener('mousedown', (e) => {
                    e.preventDefault();
                    startX = e.pageX;
                    startWidth = th.offsetWidth;
    
                    const onMouseMove = (e) => {
                        const newWidth = startWidth + (e.pageX - startX);
                        th.style.width = `${newWidth}px`;
                    };
    
                    const onMouseUp = () => {
                        document.removeEventListener('mousemove', onMouseMove);
                        document.removeEventListener('mouseup', onMouseUp);
                    };
    
                    document.addEventListener('mousemove', onMouseMove);
                    document.addEventListener('mouseup', onMouseUp);
                });
            }
        });
    }*/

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

}