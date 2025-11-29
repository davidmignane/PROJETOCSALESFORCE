import LightningDatatable from 'lightning/datatable';
import statutCellTemplate from './statutCellTemplate.html';

export default class ExtendedDatatable extends LightningDatatable {
    static customTypes = {
        custom: {
            template: statutCellTemplate,
            standardCellLayout: true,
            typeAttributes: ['statut', 'iconName', 'iconClass']
        }
    };
     connectedCallback(){
        console.log('AJR dans ExtendedDatatable');
    }
}