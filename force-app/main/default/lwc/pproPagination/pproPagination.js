import { LightningElement, api, track } from 'lwc';

export default class pproPagination extends LightningElement {
    @api pageSize = 2;
 
    
 /*   set records(value) {
    console.log('AJR page',newRecords );
    const newRecords = value || [];
    const hasChanged = JSON.stringify(newRecords) !== JSON.stringify(this._records);

    if (hasChanged) {

        this._records = newRecords;
        this.totalItems = this._records.length;
        this.totalPages = Math.ceil(this.totalItems / this.pageSize) || 1;

        // Si la page actuelle dépasse le total, on revient à la dernière page
        if (this.currentPage > this.totalPages) {
            this.currentPage = this.totalPages;
        }
        this.updatePaginatedData();
    }
}
 */

connectedcallback (){
    console.log('AJR page');
}
set records(value) {
    const newRecords = value || [];
    console.log('AJR page', newRecords);

    const hasChanged = JSON.stringify(newRecords) !== JSON.stringify(this._records);

    if (hasChanged) {
        this._records = newRecords;
        this.totalItems = this._records.length;
        this.totalPages = Math.ceil(this.totalItems / this.pageSize) || 1;

        if (this.currentPage > this.totalPages) {
            this.currentPage = this.totalPages;
        }

        this.updatePaginatedData();
    }
}
    get records() {
        console.log('AJR records', this._records);
        return this._records;
    }

    @track _records = [];
    @track currentPage = 1;
    @track totalItems = 0;
    @track totalPages = 1;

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

    get pageNumbers() {
        console.log('AJR page numbers ' , page);
        return Array.from({ length: this.totalPages }, (_, i) => {
            const page = i + 1;
            return {
                number: page,
                dotClass: page === this.currentPage ? 'page-dot active' : 'page-dot'
            };
              // console.log('AJR page numbers 2' , number);

        });
    }

    handlePrev() {
        if (!this.isFirstPage) {
            this.currentPage--;
            this.updatePaginatedData();
        }
    }

    handleNext() {
        if (!this.isLastPage) {
            this.currentPage++;
            this.updatePaginatedData();
        }
    }

    handlePageClick(event) {
        console.log('AJR page2:', this.currentPage, paginated);
        const selectedPage = parseInt(event.target.dataset.page, 10);
        if (!isNaN(selectedPage) && selectedPage !== this.currentPage) {
            this.currentPage = selectedPage;
            this.updatePaginatedData();
        }
    }

updatePaginatedData() {
    console.log('AJR page', this.currentPage);
    const start = (this.currentPage - 1) * this.pageSize;
    const end = start + this.pageSize;
    const paginated = this._records.slice(start, end);

    console.log('AJR page', this.currentPage, paginated);
    this.dispatchEvent(new CustomEvent('pagechange', {
        detail: paginated
    }));
}
}