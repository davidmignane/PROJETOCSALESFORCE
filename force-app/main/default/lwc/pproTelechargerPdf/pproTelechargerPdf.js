/**
 * composant LWC pour le téléchargement des facture
 */
import { api, LightningElement } from 'lwc';
import getFacture from '@salesforce/apex/PPRO_PdfController.getFacture';



export default class pproTelechargerPdf extends LightningElement {

    @api numeroFacture;
    @api idClient;

    @api brochure;

    @api 
    downloadFacture(){
        getFacture({cliendId: this.idClient,idFacture: this.numeroFacture})
        .then(result => {
                const byteCharacters = atob(result.file);
                const byteNumbers = new Array(byteCharacters.length);
                for (let i = 0; i < byteCharacters.length; i++) {
                    byteNumbers[i] = byteCharacters.charCodeAt(i);
                }
                const byteArray = new Uint8Array(byteNumbers);
                const blob = new Blob([byteArray], { type: 'application/pdf' });
                const url = URL.createObjectURL(blob);
                const link = document.createElement('a');
                link.href = url;
                link.download = 'facture.pdf';
                document.body.appendChild(link);
                link.click();
                document.body.removeChild(link);
                URL.revokeObjectURL(url);

        })
        .catch(error => {
            console.log('error pproTelechargerPdf ### ', JSON.stringify(error));
        });
    }
    
    @api
    downloadBrochure(){
        if(this.brochure){
            const link = document.createElement('a');
            link.href = this.brochure.url;
            const fileName = (this.brochure?.name || 'brochure') + '.pdf';
            link.setAttribute('download', fileName);
            link.setAttribute('target', '_blank');
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
            
        }
    }
}