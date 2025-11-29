import { LightningElement,api,track } from 'lwc';

export default class PproLcpMentionsLegalesPage extends LightningElement {
    @api Brand_Description;
    connectedCallback() {
      this.Brand_Description = 'Le site entreprises-eau.suez.fr est édité par SUEZ Eau France, SAS au capital de 422.224.040 €, dont le siège social est sis Altiplano - 4 place de la pyramide, 92800 Puteaux, immatriculée au RCS de Nanterre sous le numéro B 410 034 607.Numéro de TVA intracommunautaire : FR 79 410 034 607'
    }
}