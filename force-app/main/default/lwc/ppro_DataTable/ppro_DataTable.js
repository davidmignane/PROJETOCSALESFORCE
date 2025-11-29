import { LightningElement, wire, track } from 'lwc';
import getAssets from '@salesforce/apex/PPRO_DataTableController.getAssets';
import getAssetsByAccounts from '@salesforce/apex/PPRO_DataTableController.getAssetsByAccounts';

const PAGE_SIZE = 10;

export default class ppro_DataTable extends LightningElement {
    @track assets = [];
    @track filteredAssets = [];
    @track sortedBy = '';
    @track sortDirection = 'asc';
    @track searchKey = '';
    @track currentPage = 1;

    @wire(getAssets)
    wiredAssets({ error, data }) {
        if (data) {
            this.assets = data;
            console.log('AJR  data', data);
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
    handleSearch(event) {
        this.searchKey = event.target.value.toLowerCase();
        this.filteredAssets = this.assets.filter(asset =>
            Object.values(asset).some(value =>
                value && value.toString().toLowerCase().includes(this.searchKey)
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
                statusClass: this.getStatusClass(asset.StatutService__c	)
            };
        });
    }

    // Pagination
    get paginatedAssets() {
        const start = (this.currentPage - 1) * PAGE_SIZE;
        const end = start + PAGE_SIZE;
        return this.filteredAssets.slice(start, end);
    }

    get totalPages() {
        return Math.ceil(this.filteredAssets.length / PAGE_SIZE) || 1;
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
        const selectedId = event.target.dataset.id;
        console.log('AJR Contrat sélectionné :', selectedId);

    }

    /*LWC Global  : header 1 : showHerader 1 
    1 : header 
    2 : tableau   : je clique ici showHeaderDetail True Show header A = false
    param: Id + variable _ controle monoEF ou MultiEF : LWC global 
     */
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
}
}