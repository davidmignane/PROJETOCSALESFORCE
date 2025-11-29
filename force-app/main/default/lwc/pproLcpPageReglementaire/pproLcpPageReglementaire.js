import { api, LightningElement, track, wire } from 'lwc';
import getAllCmdtAsMapByDeveloperName from '@salesforce/apex/PPRO_Utils.getAllCmdtAsMapByDeveloperName';

export default class pproLcpPageReglementaire extends LightningElement {
    @api contentHtml;
    @api pageName;

    baseUrl;
    @track brandData;
    defaultSuezText = 'SUEZ Eau France, société par actions simplifiée au capital de 422.224.040 €, dont le siège social est sis Altiplano - 4 place de la pyramide, 92800 Puteaux, immatriculée au RCS de Nanterre sous le numéro 410 034 607. Numéro de TVA intracommunautaire : FR 79 410 034 607';

    // Flags pour synchroniser le rendu et éviter les traitements multiples
    _contentInjected = false;
    _replacementsApplied = false;

    // Récupération des brands
    @wire(getAllCmdtAsMapByDeveloperName, { cmdtApiName: 'PPRO_MDT003_CompanyBrands__mdt' })
    cmdtData({ data, error }) {
        if (data) {
            this.baseUrl = this.computeBaseUrl();
            // Recherche de la brand correspondant à l’URL
            this.brandData =
                Object.values(data).find((obj) => obj?.ppro_urlbrand__c === this.baseUrl) || null;

            // Appliquer si le contenu est déjà injecté
            this.tryApplyReplacements();
        } else if (error) {
            // eslint-disable-next-line no-console
            console.error('PPRO LCP Page Regl - CMDT error', error);
        }
    }

    // Calcul robuste de la base URL
    computeBaseUrl() {
        try {
            const href = typeof window !== 'undefined' && window.location ? window.location.href : '';
            if (!href) return '';
            const url = new URL(href);
            const parts = url.pathname.split('/').filter(Boolean);
            parts.pop(); // retire le dernier segment
            const newPath = '/' + parts.join('/');
            return `${url.protocol}//${url.host}${newPath}`;
        } catch (e) {
            return '';
        }
    }

    renderedCallback() {
        // Injecter le HTML CMS une seule fois
        if (!this._contentInjected) {
            const container = this.template.querySelector('[data-id="cmsContent"]');
            if (container && this.contentHtml) {
                // innerHTML nécessaire si contentHtml contient du markup CMS
                container.innerHTML = this.contentHtml;
                this._contentInjected = true;
                this.tryApplyReplacements();
            }
        }
    }

    // Tente d’appliquer les remplacements si toutes les conditions sont réunies
    tryApplyReplacements() {
        if (this._replacementsApplied) return;
        const ready = this._contentInjected && (this.brandData || this.baseUrl !== undefined);
        if (!ready) return;

        this.applyRegulatoryReplacements();
        this._replacementsApplied = true;
    }

    // Applique la logique selon pageName
    applyRegulatoryReplacements() {
        const container = this.template.querySelector('[data-id="cmsContent"]');
        if (!container) return;

        const brandUrl = this.brandData?.ppro_urlbrand__c ?? this.baseUrl ?? '';
        const brandLibelle = this.brandData?.ppro_libelle_marque__c || 'SUEZ Eau France';

        if (this.pageName === 'cgu') {
            const elems = container.querySelectorAll('[data-id="lienPortail"]');
            elems.forEach((el) => {
                el.setAttribute('href', brandUrl);
                el.textContent = brandUrl;
            });
            return;
        }

        if (this.pageName === 'mentionLegale') {
            const elem1 = container.querySelector('[data-id="desc_1"]');
            const elem2 = container.querySelector('[data-id="desc_2"]');
            const libeles = container.querySelectorAll('[data-id="libileId_1"]');

            const mentionLegaleOutput =
                (this.brandData?.mentionlegaleoutput__c ?? '') +
                (this.brandData?.mentionlegaleoutput_2__c ?? '');

            const finalText = mentionLegaleOutput || this.defaultSuezText;

            if (elem1 && typeof elem1.textContent === 'string') {
                elem1.textContent = elem1.textContent.replace('[desc_1]', finalText);
            }
            if (elem2 && typeof elem2.textContent === 'string') {
                elem2.textContent = elem2.textContent.replace('[desc_2]', finalText);
            }
            libeles.forEach((el) => {
                if (typeof el.textContent === 'string') {
                    el.textContent = el.textContent.replace('[SUEZ Eau France]', brandLibelle);
                }
            });
        }
    }
}