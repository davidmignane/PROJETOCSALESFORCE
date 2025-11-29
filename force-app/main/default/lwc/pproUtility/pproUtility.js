import isUserMultiEF from '@salesforce/apex/PPRO_AssetsListController.isUserMultiEF';
import getUniqueEFByUser from '@salesforce/apex/PPRO_AssetsListController.getEFDataForUser';
import generateFile from '@salesforce/apex/PPRO_FactureFlowCaller.generateFile';
import getPDSByAsset from '@salesforce/apex/PPRO_PDSListController.getPDSByAsset';
import hasCustomPermission from '@salesforce/apex/PPRO_AssetsListController.hasCustomPermission';
import getBrandConfig from '@salesforce/apex/PPRO_Utils.getBrandConfig';

let permissionCache = null;

export async function resolveEFId(currentPageReference) {
    try {
        const isMultiEF = await isUserMultiEF();
        if (isMultiEF) {
            const recordIdFromURL = currentPageReference?.state?.recordId;
            const urlParams = new URLSearchParams(window.location.search);
            const siteName = urlParams.get('siteName');
            return {
                recordId: recordIdFromURL,
                siteName: siteName
            };
        } else {
            const result = await getUniqueEFByUser();
            console.log('AJR getUniqueEFByUser', result);
            if (result && result.length === 1) {
                const assetId = result[0].Id;
                const siteName = result[0].Site__r.Name;
                console.log('AJR infos from PPRO_Utility ', siteName);
                return {
                    recordId: assetId,
                    siteName: siteName
                };

            } else {
                console.warn('AJR PPRO_Utility → Aucun ou plusieurs EF retournés');
                return {
                    recordId: null,
                    siteName: null
                };
            }
        }
    } catch (error) {
        console.error('AJR PPRO_Utility → Erreur lors de la résolution de l’EF ID :', error);
        return {
            recordId: null,
            siteName: null
        };
    }
}
export function exportCsvWithTransform({
    records,
    headers,
    jsonKeys,
    filePrefix,
    transformFn = (r) => r
}) {

    if (!Array.isArray(records) || records.length === 0) {
        return;
    }

    const csvHeaders = headers.join(';');
    const csvKeys = jsonKeys.join(';');

    try {
        const transformedData = records.map((r, index) => {
            try {
                // Conversion du Proxy LWC en objet simple
                const plainRecord = JSON.parse(JSON.stringify(r));
                return transformFn(plainRecord);
            } catch (e) {
                console.error(`AJR Erreur de transformation à l'index ${index}`, e);
                return {};
            }
        });
        const jsonData = JSON.stringify(transformedData);
        const payload = {
            jsonData,               // clé attendue par Apex
            headers: csvHeaders,
            jsonKeys: csvKeys
        };

        return generateFile(payload)
            .then(result => {
                if (result) {
                    const now = new Date();
                    const fileName = `${filePrefix}-${now.toISOString().replace(/[:.]/g, '-')}.csv`;
                    const link = document.createElement('a');
                    link.href = 'data:text/csv;charset=utf-8;base64,' + result;
                    link.target = '_blank';
                    link.download = fileName;
                    document.body.appendChild(link);
                    link.click();
                    document.body.removeChild(link);
                } else {
                    console.error('AJR Aucun contenu de fichier retourné');
                }
            })
            .catch(error => {
                console.error(`AJR Erreur lors de la génération du fichier pour ${filePrefix} :`, error);
            });

    } catch (error) {
        console.error('AJR Erreur pendant la transformation ou la sérialisation :', error);
    }


}
export function updateRowClasses(list) {
    return list.map((record, index) => {
        return {
            ...record,
            rowClass: index % 2 === 0 ? 'row-white' : 'row-gray'
        };
    });
}
/**
 * Tri alphabétique
 */
export function sortData(list, field, direction = 'asc') {
    const sorted = [...list];
    sorted.sort((a, b) => {
        let v1 = a[field] || '';
        let v2 = b[field] || '';
        if (typeof v1 === 'string') v1 = v1.toLowerCase();
        if (typeof v2 === 'string') v2 = v2.toLowerCase();
        if (!isNaN(v1) && !isNaN(v2)) {
            v1 = parseFloat(v1);
            v2 = parseFloat(v2);
        }
        if (field.includes('date') && typeof v1 === 'string' && typeof v2 === 'string') {
            v1 = new Date(v1.split('-')[0].replace(/(\d{2})\/(\d{2})\/(\d{4})/, '$2/$1/$3'));
            v2 = new Date(v2.split('-')[0].replace(/(\d{2})\/(\d{2})\/(\d{4})/, '$2/$1/$3'));
        }
        if (v1 === v2) return 0;
        return direction === 'asc' ? (v1 > v2 ? 1 : -1) : (v1 < v2 ? 1 : -1);
    });
    return sorted;

}

export function sortDates(list, field, direction = 'asc') {
    const sorted = [...list];
    sorted.sort((a, b) => {
        const dateA = parseDate(a[field]);
        const dateB = parseDate(b[field]);

        if (dateA.getTime() === dateB.getTime()) return 0;
        return direction === 'asc' ? dateA - dateB : dateB - dateA;
    });
    return sorted;
}

function parseDate(dateStr) {
    const [day, month, year] = dateStr.split('/');
    return new Date(`${year}-${month}-${day}`);
}

const statusOrderMap = {
    facture: ['Payée', 'À payer'],
    site: ['Actif', 'Inactif']
};

export function sortStatusByValue(list, field, direction = 'asc', objType) {
    const order = statusOrderMap[objType] || [];
    const sorted = [...list];

    sorted.sort((a, b) => {
        let v1 = a[field] || '';
        let v2 = b[field] || '';
        console.log('AJR sort', field);
        console.log('AJR list', list);
        const index1 = order.indexOf(v1);
        const index2 = order.indexOf(v2);

        // Si les deux sont absents, tri alphabétique
        if (index1 === -1 && index2 === -1) {
            return direction === 'asc' ? v1.localeCompare(v2) : v2.localeCompare(v1);
        }

        // Si un seul est absent, il va à la fin
        if (index1 === -1) return 1;
        if (index2 === -1) return -1;

        // Sinon, tri par index
        return direction === 'asc' ? index1 - index2 : index2 - index1;
    });

    return sorted;
}
/**
 * Format personnalisé de date : retourne l'année
 */
export function formatCustomDate(dateStr) {
    if (!dateStr) return null;
    const datePart = dateStr.split(' ')[0];
    return datePart;
}

export function handleResize(context, event) {
    context.isResizing = true;
    context.currentTh = event.target.parentElement;
    document.addEventListener('mousemove', resizeColumn.bind(context));
    document.addEventListener('mouseup', stopResize.bind(context));
}

function resizeColumn(event) {
    if (this.isResizing && this.currentTh) {
        const newWidth = event.clientX - this.currentTh.getBoundingClientRect().left;
        const columnIndex = Array.from(this.currentTh.parentElement.children).indexOf(this.currentTh);

        this.currentTh.style.width = `${newWidth}px`;

        const rows = this.template.querySelectorAll('tbody tr');
        rows.forEach(row => {
            const cell = row.children[columnIndex];
            if (cell) {
                cell.style.width = `${newWidth}px`;
            }
        });
    }
}

function stopResize() {
    this.isResizing = false;
    document.removeEventListener('mousemove', resizeColumn.bind(this));
    document.removeEventListener('mouseup', stopResize.bind(this));
}

export async function loadPDS(assetId) {
    try {
        const data = await getPDSByAsset({ assetId });
        console.log('AJR data pds', data);
        if (!data || data.length === 0) {
            return { status: 'empty', data: null };
        } else if (data.length === 1) {
            console.log('AJR data pds', data[0].Id);
            return { status: 'single', data: data[0].Id};
        } else {
            return { status: 'multiple', data: data };
        }
    } catch (error) {
        console.error('AJR Erreur lors du chargement des PDS:', error);
        return { status: 'error', data: null };
    }
}

// pproUtility.js// pproUtility.js
import { NavigationMixin } from 'lightning/navigation';

/**
 * Navigation vers une page nommée dans Salesforce Community
 * @param {Object} context - Le contexte LWC (this)
 * @param {Object} params - Les paramètres de navigation
 * @param {string} params.targetPageName - Nom de la page cible
 * @param {string} params.recordId - Id de l'enregistrement
 * @param {string} [params.siteName] - Nom du site (optionnel)
 * @param {Object} [params.extraParams] - Paramètres supplémentaires (optionnel)
 */
export function navigateToCustomPage(context, { targetPageName, recordId, siteName, extraParams }) {
    if (!targetPageName || !recordId) {
        console.error('navigateToCustomPage: paramètres manquants', { targetPageName, recordId });
        return;
    }

    // Préparer les paramètres d'état
    const stateParams = { recordId };

    if (siteName) {
        stateParams.siteName = siteName;
    }

    if (extraParams && typeof extraParams === 'object') {
        Object.assign(stateParams, extraParams);
    }

    // Navigation
    contextNavigationMixin.Navigate;
    // Log pour debug
    console.log('AJR Navigation vers la page:', targetPageName, 'avec paramètres:', stateParams);
}

export function canShowExtraButtons() {
    if (permissionCache !== null) {
        return Promise.resolve(permissionCache);
    }
    return hasCustomPermission()
        .then(result => {
            console.log('AJR utility', result);
            permissionCache = result;
            return result;
        })
        .catch(error => {
            console.error('Erreur dans proUtility:', error);
            return false;
        });
}

/**
 * description return baseUrl
 * @returns 
 */
function computeBaseUrl(){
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
export  async function getMarqueConfig(){
    let baseUrl = computeBaseUrl();;
    let brandData = null;

   await getBrandConfig({domaine : 'https://entreprises-eau.suez.fr/'})
    .then(result => {
        brandData = result;
    })
    .catch(error =>{
        console.log('####### Recupération des infos de la marque KO');
    });

    return brandData;
}

export function updateTitlePage(marque, apiNamepage) {
    // Dictionnaire des titres par page
    marque = marque || 'SUEZ'; 
    const titlepages = {
        'Home': `${marque} | Entreprises & Administrations`,
        'ppro_profilePage__c': `Mon profil - ${marque} | Entreprises & Administrations`,
        'mentions_legales__c': `Mentions legales - ${marque} | Entreprises & Administrations`,
        'Politique_confidentialite__c': `Politique de confidentialité - ${marque} | Entreprises & Administrations`,
        'conditions_utilisation__c': `Conditions générales d'utilisation - ${marque} | Entreprises & Administrations`,
        'suezWaterDataTransfert__c': `SUEZ Water Data Transfer - ${marque} | Entreprises & Administrations`,
        'OnConnectSwith__c': `ON’Connect switch - ${marque} | Entreprises & Administrations`,
        'onConnectFluids__c': `ON’Connect fluids - ${marque} | Entreprises & Administrations`,
        'Accueil__c': `Espace Client - ${marque} | Entreprises & Administrations`,
        'Login': `Espace Client - ${marque} | Entreprises & Administrations`,
        'Forgot_Password': `Mot de passe oublié - Espace Client - ${marque} | Entreprises & Administrations`,
        'Factures__c': `Liste des sites - ${marque} | Entreprises & Administrations`,
        'ppro_invoiceList__c': `Liste des factures - ${marque} | Entreprises & Administrations`,
        'Consommations__c': `Liste des sites - ${marque} | Entreprises & Administrations`,
        'PDS__c': `Liste des compteurs - ${marque} | Entreprises & Administrations`,
        'PDS__c_detail': `Consommations - ${marque} | Entreprises & Administrations`,
        'Contrats__c': `Liste des contrats - ${marque} | Entreprises & Administrations`
    };
    
    // Résolution du titre cible (fallback générique si la page n'est pas mappée)
    const desiredTitle = titlepages[apiNamepage] || 'SUEZ | Entreprises & Administrations';
  console.log('####### desiredTitle '+desiredTitle);
    // Option A: forcer le titre après l'override LWR (post-render)
    // Stratégie mixte: 1) requestAnimationFrame 2) setTimeout 3) MutationObserver de courte durée
    const applyTitle = () => {
        try {
            const titleEl = document.querySelector('title');
            if (titleEl && titleEl.innerText !== desiredTitle) {
                titleEl.innerText = desiredTitle;
               console.log('####### desiredTitle  2'+desiredTitle);

            } else if (!titleEl && document) {
                // Si pas d'élément title (peu probable), on le crée
                const newTitle = document.createElement('title');
                newTitle.innerText = desiredTitle;
                document.head.appendChild(newTitle);
               console.log('####### desiredTitle  3'+desiredTitle);

            }
        } catch (e) {
            // no-op
        }
    };

    // 1) RAF pour passer après le cycle courant
    requestAnimationFrame(() => {
        applyTitle();

        // 2) Petit délai pour laisser LWR écrire son propre titre
         setTimeout(() => {
            applyTitle();

            // 3) Observer très court pour capter une dernière écriture de LWR
            let observer;
            try {
                observer = new MutationObserver(() => {
                    applyTitle();
                });
                const titleNode = document.querySelector('title');
                if (titleNode) {
                    observer.observe(titleNode, { childList: true, characterData: true, subtree: true });
                    // Stoppe l'observer après 500ms pour éviter toute perf issue
                    setTimeout(() => {
                        if (observer) {
                            observer.disconnect();
                            observer = null;
                        }
                    }, 100);
                } else {
                    // Si aucun title trouvé, on applique et sort
                    applyTitle();
                }
            } catch (e) {
                // En cas d'environnement qui ne supporte pas l'observer
                applyTitle();
            }
        }, 100); 
    });
}