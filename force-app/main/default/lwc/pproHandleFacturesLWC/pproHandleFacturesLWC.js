import { LightningElement, api, wire, track } from 'lwc';
import generateFile from '@salesforce/apex/PPRO_HandleFacturation.generateFile';

export default class pproHandleFacturesLWC extends LightningElement {

    filteredFactures = [];
    factures = [];
    noData = false;
    //Reçu depuis le Flow 
    @api jsonFactures;
    @api AccountId;
    @api soldeCourantCompte;
    @api dateProchaineFacture;

    @track error;
    @track searchString;
    @track isFiltered = false;

    invoices = [
        {
            id: 1,
            number: '1091787976',
            date: '27/08/2025',
            total: '376,68 €',
            remaining: '376,68 €',
            status: 'À payer',
            statusClass: 'status-unpaid',
            dueDate: '11/09/2024'
        },
        {
            id: 2,
            number: '1091787976',
            date: '27/08/2025',
            total: '191,78 €',
            remaining: '0 €',
            status: 'Payée',
            statusClass: 'status-paid',
            dueDate: '11/09/2024'
        }
        // Ajoute d'autres factures ici
    ];


    /*
    @track columns = [

        {
            label: 'Numéro de facture', fieldName: 'idDocument', initialWidth: 120
        },
        {
            label: 'Date de facturation', fieldName: 'dateFinalisation', initialWidth: 120
        },
        { label: 'Montant TTC restant', fieldName: 'montantTtcRestantDu', type: 'currency', initialWidth: 120 },
        { label: 'Montant TTC facturé', fieldName: 'montantTtcFacture', type: 'currency', initialWidth: 120 },
        { label: 'Statut', fieldName: 'statut', initialWidth: 120 },// Utilisée pour tester 
        { label: "Date d'échéance", fieldName: 'dateEcheance', initialWidth: 120 },
        {
            label: '',
            type: 'button',
            typeAttributes: {
                label: 'Télécharger ',
                name: 'telecharger',
                iconName: 'utility:download',
                iconPosition: 'right',
                variant: 'base'
            },
            initialWidth: 150
        }, {
            label: '',
            type: 'button',
            typeAttributes: {
                label: 'Consulter ',
                name: 'afficherFacture',
                variant: 'base',
                iconName: 'utility:preview',
                iconPosition: 'right'
            },
            initialWidth: 150
        },
        {
    label: 'Statut',
    type: 'custom',
    typeAttributes: {
        statut: { fieldName: 'statut' },
        iconName: { fieldName: 'statutIcon' },
        iconClass: { fieldName: 'statutVariant' }
    },
    initialWidth: 150
    }
    ];
*/

    @track columns = [
        { label: 'Numéro de facture', fieldName: 'idDocument', initialWidth: 120 },
        { label: 'Date de facturation', fieldName: 'dateFinalisation', initialWidth: 120 },
        { label: 'Montant TTC restant', fieldName: 'montantTtcRestantDu', type: 'currency', initialWidth: 120 },
        { label: 'Montant TTC facturé', fieldName: 'montantTtcFacture', type: 'currency', initialWidth: 120 },
        { label: 'Statut', fieldName: 'statut', initialWidth: 120 },
        { label: "Date d'échéance", fieldName: 'dateEcheance', initialWidth: 120 },
        {
            label: '',
            type: 'button',
            typeAttributes: {
                label: 'Télécharger',
                name: 'telecharger',
                iconName: 'utility:download',
                iconPosition: 'right',
                variant: 'base'
            },
            initialWidth: 150
        },
        {
            label: '',
            type: 'button',
            typeAttributes: {
                label: 'Consulter',
                name: 'afficherFacture',
                iconName: 'utility:preview',
                iconPosition: 'right',
                variant: 'base'
            },
            initialWidth: 150
        },
        {
            label: 'Statut',
            type: 'custom',
            typeAttributes: {
                statut: { fieldName: 'statut' },
                iconName: { fieldName: 'statutIcon' },
                iconClass: { fieldName: 'statutVariant' }
            },
            initialWidth: 150
        }
    ];

    connectedCallback() {
        this.noData = true;
        try {
            this.factures = JSON.parse(this.jsonFactures);
            if (!this.factures || this.factures.length === 0 || this.jsonFactures === 'undefined') {
                this.noData = true;
            } else {
                this.noData = false;



















                //AJR debut Test
                this.factures = this.factures.map(record => {
    let statut = 'Payée';
    let statutIcon = 'utility:check';
    let statutVariant = 'slds-icon-text-success';

    if (record.montantTtcRestantDu > 0) {
        statut = 'À payer';
        statutIcon = 'utility:warning';
        statutVariant = 'slds-icon-text-warning';
    }

    // Exemple de condition pour "En attente"
    if (record.statutTechnique === 'EN_ATTENTE') {
        statut = 'En attente';
        statutIcon = 'utility:clock';
        statutVariant = 'slds-icon-text-default';
    }

    return {
        ...record,
        statut,
        statutIcon,
        statutVariant,
        dateEcheance: this.formatCustomDate(record.dateEcheance)
    };
});







                //Fin test
              /*  this.factures = this.factures.map(record => ({
                    ...record,
                    statut: record.montantTtcRestantDu > 0 ? 'À payer' : 'Payée',
                    statutIcon: record.montantTtcRestantDu > 0 ? 'utility:warning' : 'utility:check',
                    statutVariant: record.montantTtcRestantDu > 0 ? 'slds-icon-text-warning' : 'slds-icon-text-success',
                    dateEcheance: this.formatCustomDate(record.dateEcheance)
                }));*/
                this.filteredFactures = [...this.factures];
                this.pagedFactures = [...this.filteredFactures]; // à adapter si pagination
            }
        } catch (error) {
            console.error('Erreur parsing JSON :', error);
        }
    }

    renderedCallback() {
        if (this.noData === true) {
            const tableHeaders = this.template.querySelectorAll('lightning-datatable th');
            tableHeaders.forEach(header => {
                header.classList.add('custom-header-style');
            });
        }
        
 // Appliquer le style alterné aux lignes
    const rows = this.template.querySelectorAll('lightning-datatable tbody tr');
    rows.forEach(row => {
        row.classList.add('alternate-row');
    });

    }





   /* renderedCallback() {
        if (  this.noData === true){
            const tableHeaders = this.template.querySelectorAll('lightning-datatable th');
            tableHeaders.forEach(header => {
                header.classList.add('custom-header-style');
            });
        }
    }*/
/*
renderedCallback() {
    if (this.noData === true){
        const tableHeaders = this.template.querySelectorAll('lightning-datatable th');
        tableHeaders.forEach(header => {
            header.classList.add('custom-header-style');
        });
    }
}*/

    connectedCallback() {
       this.noData = true;
       // if (this.jsonFactures) {
            try {
                this.factures = JSON.parse(this.jsonFactures);
                if ( this.factures.length === 0 || this.jsonFactures === 'undefined' || this.factures === null) {//Array.isArray(this.factures) ||
                 //this.noData = true;
                } else {
                    this.noData = false;
                    this.filteredFactures = [...this.factures];
                    this.factures = this.factures.map(record => ({
                    ...record,
                    statut: record.montantTtcRestantDu > 0 ? 'À payer' : 'Payée',
                    dateEcheance: this.formatCustomDate(record.dateEcheance)
                }));
                this.filteredFactures = [...this.factures];
                   }
            } catch (error) {
                console.error('Erreur parsing JSON :', error);
            }
            //}
    }
    // Pagination
    currentPage = 1;
    pageSize = 5;
    get totalPages() {
        return Math.ceil(this.filteredFactures.length / this.pageSize);
    }
    get disablePrevious() {
        return this.currentPage === 1;
    }
    get disableNext() {
        return this.currentPage === this.totalPages || this.totalPages === 0;
    }

    get pagedFactures() {
        const start = (this.currentPage - 1) * this.pageSize;
        return this.filteredFactures.slice(start, start + this.pageSize);
    }
    handlePrevious() {
        if (this.currentPage > 1) {
            this.currentPage--;
        }
    }

    handleNext() {
        if (this.currentPage < this.totalPages) {
            this.currentPage++;
        }
    }

    handleSearch(event) {
        const keyword = event.target.value.toLowerCase();
        this.currentPage = 1;

        if (!keyword) {
            this.filteredFactures = [...this.factures];
        } else {
            this.filteredFactures = this.factures.filter(f =>
                (f.idDocument && f.idDocument.toLowerCase().includes(keyword))
            );
        }
    }

    handleRowAction(event) {
        try {
            const actionName = event.detail.action?.name;
            const row = event.detail.row;
            if (actionName === 'afficherFacture') {
                if (row) {
                    // Stocker dans localStorage
                    localStorage.setItem('derniereFacture', JSON.stringify(row));
                    // Ouvrir le lien s'il existe
                    if (row.urlFacture) {
                        window.open(row.urlFacture, '_blank');
                    } else {
                        console.log('AJR URL de facture non trouvée');
                    }
                    // Mettre à jour le composant recap
                    const recapComp = this.template.querySelector('c-lwc003-recap-ef-details');
                    if (recapComp?.refreshData) {
                        recapComp.refreshData();
                    }
                } else {
                    console.warn('Aucune ligne sélectionnée');
                }
            }
        } catch (error) {
            console.error('Erreur dans handleRowAction :', error);
        }
    }

    get statusText() {
        return this.montantRestant > 0 ? 'À payer' : 'Payée';
    }

    get statusCircleClass() {
        return this.montantRestant > 0 ? 'status-circle red' : 'status-circle green';
    }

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
                statut: this.encodeSpecialCharacters(facture.statut),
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
}