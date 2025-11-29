import { LightningElement, track, api,wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import uploadFile from '@salesforce/apex/MC_FileUploadController.uploadFile';
import deleteFile from '@salesforce/apex/MC_FileUploadController.deleteFile';
import getTokenMC from '@salesforce/apex/MC_FileUploadController.getTokenMC';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { FlowNavigationFinishEvent, FlowNavigationNextEvent } from 'lightning/flowSupport';
import { CloseActionScreenEvent } from 'lightning/actions';
import { loadStyle } from 'lightning/platformResourceLoader';
import customModalCSS from '@salesforce/resourceUrl/customModalmdCSS';

export default class McTelechargerPieceJointe extends LightningElement {
    @api recordId = "";
    currectRecordId;
    @track record = "";
    @track files = [];
    @track buttonVariant = 'container';
    @track hasDeleteFile = false;
    @track isLoading = false;
    _fileIdPendingDelete = null;
    _fileIndexPendingDelete = null;
    _firstEmptySlotIndex = 0;
    
    @track tokenMC = '';
    @track style;

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            console.log('currentPageReference ', currentPageReference);
            //it gets executed before the connected callback and avilable to use
            this.currectRecordId = currentPageReference.state.recordId;
            console.log('currentPageReference.state.recordId ', currentPageReference.state.recordId);
        }
    }
    connectedCallback() {
        /*loadStyle(this, customModalCSS)
        .then(() => {
        })
        .catch(error => {
        })*/
        // Appel de la méthode getTokenMC dans connectedCallback

    this.style = document.createElement('style');
    this.style.innerText = `
        .slds-modal__container {
            border-radius: 8px !important;
            max-width: 600px !important;
            padding: 5px !important;
        }
        .slds-modal__header .slds-modal__close{
            display: none !important;
        }
            /*Mobile */
        @media (max-width: 768px) {
            .slds-modal__container{
                border-radius: 4px !important;
                padding: 3px !important;
                min-width: 300px !important;
            }
        }
    `;
    document.head.appendChild(this.style);

        this.recordId = this.currectRecordId;
        this.fetchTokenMC();
    }
    async fetchTokenMC() {
        this.isLoading = true;
        try {
            let result = undefined
            // Appel Apex pour récupérer le token Marketing Cloud
            result = await getTokenMC({ RecordId: this.recordId });
            this.tokenMC = result.token;
            this.record = result.record;
            console.log('Token MC this.record : ', JSON.stringify(this.record));
            console.log('Token MC this.record result.contentVersions: ', JSON.stringify(result.contentVersions));
            // Vous pouvez maintenant utiliser ce token pour d'autres opérations
            this.handleTokenRetrieved(this.tokenMC,result.contentVersions);
        } catch (error) {
            console.error('Erreur lors de la récupération du token MC : ', error);
            this.showToast('Erreur', 'Impossible de récupérer le token Marketing Cloud', 'error');
            this.isLoading = false;
        }
    }

    handleTokenRetrieved(token,contentVersions) {
        // Méthode appelée une fois le token récupéré
        console.log('Token disponible pour utilisation : ', token);
        
        if (this.record && Array.isArray(contentVersions)) {
            // 1) Ordre cible des 5 emplacements
            const mdFields = [
                'MD_EnclosedFile_Id1__c',
                'MD_EnclosedFile_Id2__c',
                'MD_EnclosedFile_Id3__c',
                'MD_EnclosedFile_Id4__c',
                'MD_EnclosedFile_Id5__c'
            ];

            // 2) Indexer les ContentVersion par MD_EnclosedFile_Id__c
            const byMdId = new Map();
            contentVersions.forEach(cv => {
                byMdId.set(cv.MD_EnclosedFile_Id__c, cv);
            });

            // 3) Construire strictement 5 slots. Si aucune correspondance: slot "vide"
            const ordered = new Array(5);
            const usedIds = new Set();

            // Remplacer la boucle indexée par un for...of avec un compteur explicite
            let slotIndex = 0;
            for (const fieldApiName of mdFields) {
                const mdValue = this.record ? this.record[fieldApiName] : undefined;
                const match = mdValue ? byMdId.get(mdValue) : undefined;

                // Déterminer le champ URL correspondant (MD_EnclosedFile_UrlN__c)
                const urlFieldApiName = 'MD_EnclosedFile_Url' + (slotIndex + 1) + '__c';

                if (match) {
                    ordered[slotIndex] = {
                        id: match.Id,
                        mdFileId: match.MD_EnclosedFile_Id__c,
                        mdFileUrl : this.record[urlFieldApiName] || '',
                        name: match.Title,
                        extension : match.FileExtension,
                        ContentVersionId: match.Id,
                        index: slotIndex,
                        isEmpty: false,
                    };
                    usedIds.add(match.Id);
                } else {
                    // Exigence: si aucun ne correspond, on met un file vide et on garde la position
                    ordered[slotIndex] = {
                        id: '',
                        mdFileId: '',
                        mdFileUrl : '',
                        name: '',
                        ContentVersionId: '',
                        index: slotIndex,
                        isEmpty: true,
                    };
                }
                slotIndex++;
            }

            // 4) Affecter seulement ces 5 emplacements (aucune position après 5)
            this.files = ordered;
        } else {
            this.files = [];
        }
        this.isLoading = false;
        console.log('rest' + JSON.stringify(this.files));
    }

    get emptySlots() {
        const maxSlots = 5;
        return Array.from({ length: maxSlots - this.files.length }, (_, i) => i);
    }

    get hasEmptySlots() {
        return this.emptySlots.length > 0;
    }

    handleMouseOver(event){
        /*console.log(event.target.dataset.variant);
        event.target.style.setProperty('--lwc-colorTextIconDefault','yellow');
        this.buttonVariant = 'error';
        this.color = 'red';*/
    }

    handleMouseOut(event){
        this.buttonVariant = 'container';
        this.color = 'gray'
    }
    handleMouseOverButton(event){
        const filledSlots = this.files.filter(file => !file.isEmpty).length;
        
        // Si nous avons moins de 5 fichiers remplis, changer la couleur du bouton
        if (filledSlots < 5) {
            const button = this.template.querySelector('.btn-hover1');
            if (button) {
                button.style.backgroundColor = '#2376cc'; // Couleur bleue
            }
        }
    }

    handleFileSelected(event) {
        const file = event.target.files[0];
        if (file) {
            console.log('Fichier sélectionné : ', file.name);
            const extension = file.name.split('.').pop().toLowerCase();
            console.log('Extension du fichier : ', extension);
            
            // Extraire le nom du fichier sans l'extension
            const fileNameWithoutExtension = file.name.split('.').slice(0, -1).join('.');

            // Activer le spinner
            this.isLoading = true;
            
            const reader = new FileReader();
            reader.onload = () => {
                const base64Data = reader.result.split(',')[1];
            uploadFile({ base64Data, fileName: fileNameWithoutExtension,extension: extension, RecordId: this.recordId, token: this.tokenMC ,n:this._firstEmptySlotIndex})
                .then(result =>{
                    if(result.statut == 'OK'){
                        console.log('this.files add1',JSON.stringify(this.files));
                        // Utiliser directement l'index de la première position vide (-1 car c'est 0-based)
                        const targetIndex = this._firstEmptySlotIndex - 1;
                        // Créer le nouveau fichier avec l'index spécifié
                        const newFile = { 
                            id: result.ContentVersion, 
                            mdFileId: result.mdFileId,
                            mdFileUrl : result.mdFieldUrl,
                            name:  result.mdFieldName, 
                            extension : extension,
                            ContentVersionId: result.ContentVersion,
                            index: targetIndex,
                            isEmpty: false
                        };
                        
                        // Remplacer la position spécifique par le nouveau fichier
                        const newFiles = [...this.files];
                        newFiles[targetIndex] = newFile;
                        
                        this.files = newFiles;
                        this.dispatchEvent(new ShowToastEvent({
                            title: 'Information',
                            message: 'Le fichier ' + fileNameWithoutExtension + ' a été créé sur le serveur avec succès.',
                            variant: 'success'
                        }));
                        console.log('this.files add2',JSON.stringify(this.files));
                    } else if (result.statut == 'KO'){
                        this.dispatchEvent(new ShowToastEvent({
                        title: 'Information',
                        message: 'Le fichier sélectionné n’est pas compatible.',
                        variant: 'Error'
                    }));
                    }
                    else {
                        this.dispatchEvent(new ShowToastEvent({
                        title: 'Information',
                        message: 'Échec de la creation du fichier.',
                        variant: 'Error'
                    }));
                    }
                    
                    // Désactiver le spinner une fois le traitement terminé
                    this.isLoading = false;
                })
                .catch(error => {
                    // En cas d'erreur, désactiver le spinner
                    this.isLoading = false;
                    this.dispatchEvent(new ShowToastEvent({
                        title: 'Information',
                        message: 'Échec de la creation du fichier.',
                        variant: 'Error'
                    }));
                })
            };
            reader.readAsDataURL(file);
        }
    }

    handleOpen(event){
        /*const contentVersionId = event.currentTarget.dataset.versionid;
        const contentDocumentId = event.currentTarget.dataset.documentid;*/
        const mdFileUrl = event.currentTarget.dataset.url;

        let url;
        if (mdFileUrl && mdFileUrl !== '') {
            url = mdFileUrl;
        }/* else if (contentVersionId) {
            url = `/lightning/r/ContentVersion/${contentVersionId}/view`;
        } else if (contentDocumentId) {
            url = `/sfc/servlet.shepherd/document/download/${contentDocumentId}`;
        }*/

        if (url) {
            window.open(url, '_blank', 'noopener,noreferrer');
        } else {
            alert('Aucun ContentVersionId/ContentDocumentId ou URL fourni dans data-*');
        }
    }

    get isUploadDisabled(){
        // Vérifie si tous les fichiers ont un ID renseigné
        //return this.files.length >= 5;
        const allFilesHaveId = this.files.every(file => file.id);
        return allFilesHaveId;
    }

    openFileDialog() {
        // Trouver le premier emplacement vide disponible (de 0 à 4)
        let firstEmptySlotIndex = 0;
        for (let i = 0; i < 5; i++) {
            // Vérifier si l'emplacement i est vide (id vide ou inexistant)
            const isSlotEmpty = (this.files[i] && this.files[i].id === '') || !this.files[i];
            if (isSlotEmpty) {
                firstEmptySlotIndex = i;
                this._firstEmptySlotIndex = i+1;
                break;
            }
        }
        console.log('Index du premier emplacement vide disponible :', this._firstEmptySlotIndex);
        console.log('Index du premier emplacement vide disponible pour JS :', firstEmptySlotIndex);
        this.template.querySelector('.hidden-file-input').click();
    }

    async handleDelete(event) {
        this._fileIdPendingDelete = event.currentTarget.dataset.id;
        this._fileIndexPendingDelete = event.currentTarget.dataset.index;
        this.hasDeleteFile = true;
    }

    handleCancelDelete() {
        this.hasDeleteFile = false;
        this._fileIdPendingDelete = null;
    }

    async handleConfirmDelete() {
        this.isLoading = true;
        if (this._fileIdPendingDelete) {
            try {
                const idToRemove = this._fileIdPendingDelete;
                const fileEntry = this.files.find(f => String(f.id) === String(idToRemove));

                let deleteResult = false ; // valeur par défaut
                if (fileEntry && fileEntry.ContentVersionId) {
                    deleteResult = await deleteFile({ contentVersionId: fileEntry.ContentVersionId,token: this.tokenMC,recordId: this.recordId,n: this._fileIndexPendingDelete });
                } else {
                    this.dispatchEvent(new ShowToastEvent({
                        title: 'Information',
                        message: 'Impossible de trouver le ContentVersionId. Suppression locale uniquement.',
                        variant: 'warning'
                    }));
                }

                // Vérification du résultat de la suppression
                if (deleteResult === true) {
                    // Suppression réussie côté serveur, on remplace le fichier par une entrée vide
                    const updatedFiles = this.files.map(file => {
                        if (String(file.id) === String(idToRemove)) {
                            // Remplacer par une entrée vide
                            return {
                                id: '',
                                mdFileId: '',
                                mdFileUrl: '',
                                name: '',
                                ContentVersionId: '',
                                index: file.index,
                                isEmpty: true
                            };
                        }
                        return file;
                    });
                    this.files = updatedFiles;

                    this.dispatchEvent(new ShowToastEvent({
                        title: 'Succès',
                        message: 'Pièce jointe supprimée.',
                        variant: 'success'
                    }));
                } else {
                    // Suppression échouée côté serveur, on affiche un message d'erreur
                    this.dispatchEvent(new ShowToastEvent({
                        title: 'Erreur',
                        message: 'Échec de la suppression du fichier sur le serveur.',
                        variant: 'error'
                    }));
                }
            } catch (e) {
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Erreur',
                    message: e?.body?.message || e.message || 'Erreur lors de la suppression du fichier.',
                    variant: 'error'
                }));
            }
        this.isLoading = false;
        }
        this.hasDeleteFile = false;
        this._fileIdPendingDelete = null;
    }

    handleClose() {
        
        if (this.style && document.head.contains(this.style)) {
                document.head.removeChild(this.style);
                this.style = null; // libérer la référence
            }
        this.dispatchEvent(new FlowNavigationFinishEvent());
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(event);
    }
}