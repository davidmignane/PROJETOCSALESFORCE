import { LightningElement } from 'lwc';

export default {
    // Barre de redimensionnement
    handleResize(context, event) {
        context.isResizing = true;
        context.currentTh = event.target.parentElement;

        document.addEventListener('mousemove', context.resizeColumn.bind(context));
        document.addEventListener('mouseup', context.stopResize.bind(context));
    },

    resizeColumn(context, event) {
        if (context.isResizing && context.currentTh) {
            const newWidth = event.clientX - context.currentTh.getBoundingClientRect().left;
            const columnIndex = Array.from(context.currentTh.parentElement.children).indexOf(context.currentTh);

            context.currentTh.style.width = `${newWidth}px`;

            const rows = context.template.querySelectorAll('tbody tr');
            rows.forEach(row => {
                const cell = row.children[columnIndex];
                if (cell) {
                    cell.style.width = `${newWidth}px`;
                }
            });
        }
    },

    stopResize(context) {
        context.isResizing = false;
        document.removeEventListener('mousemove', context.resizeColumn.bind(context));
        document.removeEventListener('mouseup', context.stopResize.bind(context));
    },

    //Mise à jour des classes de lignes (sans status)
    updateRowClasses(list) {
        console.log('AJR pproDataTable', list);
        return list.map((record, index) => {
            return {
                ...record,
                rowClass: index % 2 === 0 ? 'row-white' : 'row-gray'
            };
        });
    },

    // Tri alphabétique
    sortData(list, field, direction = 'asc') {
        const sorted = [...list];
        sorted.sort((a, b) => {
            let v1 = a[field] || '';
            let v2 = b[field] || '';
            v1 = typeof v1 === 'string' ? v1.toLowerCase() : v1;
            v2 = typeof v2 === 'string' ? v2.toLowerCase() : v2;

            if (v1 === v2) return 0;
            return direction === 'asc' ? (v1 > v2 ? 1 : -1) : (v1 < v2 ? 1 : -1);
        });
        return sorted;
    },

    //Tri par date (format DD/MM/YYYY ou ISO)
    sortDates(list, field, direction = 'asc') {
        const sorted = [...list];
        sorted.sort((a, b) => {
            const dateA = new Date(a[field]);
            const dateB = new Date(b[field]);
            if (dateA.getTime() === dateB.getTime()) return 0;
            return direction === 'asc' ? dateA - dateB : dateB - dateA;
        });
        return sorted;
},

    //Tri status

sortStatusByValue(list, field, direction = 'asc') {
    const order = ['actif', 'inactif']; // ordre personnalisé

    const sorted = [...list];
    sorted.sort((a, b) => {
        let v1 = (a[field] || '').toLowerCase();
        let v2 = (b[field] || '').toLowerCase();

        const index1 = order.indexOf(v1);
        const index2 = order.indexOf(v2);

        if (index1 === index2) return 0;
        return direction === 'asc' ? index1 - index2 : index2 - index1;
    });

    return sorted;
}
    /*APPEL sortByStatus(field) {
    sortStatusColumn() {
        this.filteredObjectList = pproUtility.sortStatusByValue(this.filteredObjectList, 'PPRO_Etat_PDS__c', this.sortDirection);
        this.filteredObjectList = pproUtility.updateRowClasses(this.filteredObjectList);
        this.sortedBy = 'PPRO_Etat_PDS__c';
        this.sortDirection = this.sortDirection === 'asc' ? 'desc' : 'asc';
        this.currentPage = 1;
    }*/
};