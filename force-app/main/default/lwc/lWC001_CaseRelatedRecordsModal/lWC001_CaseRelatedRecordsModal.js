import { LightningElement,api, track } from 'lwc';
import LightningModal from 'lightning/modal';


export default class LWC001_CaseRelatedRecordsModal extends LightningModal {

    @api content;
    @api CurrentObject;
    @api SelectedRows ;
    Columns;
    ContentData;
    Preselectedrow ;
    rowId;
    objectName;
    @track initialRecords;
    @track sortBy;
    @track sortDirection;
    @track sortdata;

    async connectedCallback() {
        var CurColumns = [];
        var CurcontentData = [];
        this.Preselectedrow = [];
        if(this.CurrentObject.includes("EF")){
            console.log('##ContentEF##'+JSON.stringify(this.content));
            this.objectName = ' Search EF';
            CurColumns = [
                { label: 'Name', fieldName: 'Name' , sortable :"true"}, 
                { label: 'Id Acteur', fieldName: 'ODYActeurID__c', sortable :"true"},
                { label: 'Id Compte', fieldName: 'ODYCompteID__c', sortable :"true"},
                { label: 'Adresse de Facturation', fieldName: 'AdresseEntiteFacturation__c', sortable :"true"},
                { label: 'Client/Prospect', fieldName: 'Client_Prospect__c', sortable :"true"},
                { label: 'Date de Création', fieldName: 'CreatedDate',sortable: "true",type: 'date',
                typeAttributes:{day:'numeric',month:'short',year:'numeric',hour:'2-digit',minute:'2-digit',second:'2-digit',hour12:true}
                }
            ];
            this.Columns = CurColumns;
        }
        if(this.CurrentObject.includes('Site')){
            this.objectName = 'Search Site';
            CurColumns = [
                { label: 'Name', fieldName: 'Name',sortable :"true" },
                { label: 'TypeSite', fieldName: 'TypeSite__c',sortable :"true" },
                { label: 'Matricule Compteur', fieldName: 'MatriculeCompteurActif__c',sortable :"true" },
                { label: 'Type Compteur', fieldName: 'TypePDS__c',sortable :"true" }
            ];
            this.Columns = CurColumns;
        }
        if(this.CurrentObject.includes('PDS')){
            this.objectName = 'Search PDS';
            CurColumns = [
                { label: 'Name', fieldName: 'Name' ,sortable :"true"},
                { label: 'Matricule compteur', fieldName: 'MatriculeCompteurActif__c',sortable :"true" },
                { label: 'Etat', fieldName: 'EtatPDSValue',sortable :"true" },
                { label: 'Etat Source', fieldName: 'EtatSourcePDSValue',sortable :"true" }
            ];
            this.Columns = CurColumns;
        }
        this.ContentData = this.content;
        this.initialRecords = this.content;
        var PreselectedRowArray = [];
        for(var i=0; i<this.ContentData.length; i++){
            if(this.ContentData[i].checked==true) {
                PreselectedRowArray.push(this.ContentData[i].Id);
                this.rowId = this.ContentData[i].Id
            }
            this.Preselectedrow = [...PreselectedRowArray];
        }
    }
    handleSearch(e){
        const searchKey = e.target.value.toLowerCase();
        this.ContentData = this.initialRecords;
        if (searchKey) {
            if (this.ContentData) {
                let searchRecords = [];
                for (let record of this.ContentData) {
                    //let valuesArray = record.Name;
                    let valuesArray = Object.values(record);
                    let valuesArrays = valuesArray.slice(1);
                    let valuesArraysLast = valuesArrays.splice(-1);
                    let strVal = String(valuesArrays);
                    if (strVal) {
                        if (strVal.toLowerCase().includes(searchKey)) {
                            searchRecords.push(record);
                        }
                    }
                }
                this.ContentData = searchRecords;
            }
        }
        else {
            this.data = this.initialRecords;
        }
    }
    handleClose() {
        this.close('close');
    }
    handleRowSelection() {
        this.SelectedRows = this.template.querySelector("lightning-datatable").getSelectedRows();
    }
    handleSave() {
        if(this.SelectedRows != null && this.SelectedRows.length != 0 ){
            this.rowId = this.SelectedRows[0].Id;
        }
        console.log('##rowselectionevent##'+JSON.stringify(this.SelectedRows));
        this.close(this.rowId);
        /*const rowselectionevent = new CustomEvent("rowselection", {
            detail: this.SelectedRows
        });
        this.dispatchEvent(rowselectionevent);*/
    }

    doSorting(event) {
        this.sortBy = event.detail.fieldName;
        this.sortDirection = event.detail.sortDirection;
        this.sortData(this.sortBy, this.sortDirection);
    }

    sortData(fieldname, direction) {
        let parseData = JSON.parse(JSON.stringify(this.ContentData));
        // Return the value stored in the field
        let keyValue = (a) => {
            return a[fieldname];
        };
        // cheking reverse direction
        let isReverse = direction === 'asc' ? 1: -1;
        // sorting data
        parseData.sort((x, y) => {
            x = keyValue(x) ? keyValue(x) : ''; // handling null values
            y = keyValue(y) ? keyValue(y) : '';
            // sorting values based on direction
            return isReverse * ((x > y) - (y > x));
        });
        this.ContentData = parseData;
    }    
}