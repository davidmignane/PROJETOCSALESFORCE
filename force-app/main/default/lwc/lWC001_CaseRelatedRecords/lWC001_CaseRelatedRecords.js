/*@description       : 
  @author            : David Mignane DIOP
  @group             : 
  @last modified on  : 10-04-2025
  @last modified by  : David DIOP
  25/02/2025 - David Diop - 377338 - Gérer les petites boîtes dans le cas d'un site créé sans EF
*/
import { LightningElement,wire,api,track } from 'lwc';
import { getRecord,updateRecord,getFieldValue } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
//import { refreshApex } from '@salesforce/apex';
import MyModal from 'c/lWC001_CaseRelatedRecordsModal';
import MyConfirmModal from 'c/lWC001_CaseRelatedRecordsConfirmModal';
import GetEFs from '@salesforce/apex/AP13CaseLWCGetRecords.getEFList';
import GetAssets from '@salesforce/apex/AP13CaseLWCGetRecords.getAssetList';
import GetSites from '@salesforce/apex/AP13CaseLWCGetRecords.getSiteList';
import GetPDSs from '@salesforce/apex/AP13CaseLWCGetRecords.getPDSList';
import GetServiceSouscrit from '@salesforce/apex/AP13CaseLWCGetRecords.getServiceSouscrit';
import CASECOMPTE_FIELD from "@salesforce/schema/Case.AccountId";
import CASEID_FIELD from '@salesforce/schema/Case.Id';
import EFID_FIELD from '@salesforce/schema/Case.EntiteDeFacturationDemande__c';
import SITEID_FIELD from '@salesforce/schema/Case.Site__c';
import PDSID_FIELD from '@salesforce/schema/Case.PDSDemande__c';
import EFODYID_FIELD from '@salesforce/schema/Case.ODYActeurID__c';
import SITEODYID_FIELD from '@salesforce/schema/Case.ODYSiteID__c';
import COMPTEODYID_FIELD from '@salesforce/schema/Case.ODYCompteID__c';
import PDSODYID_FIELD from '@salesforce/schema/Case.OdyPDSId__c';
import FACTCONS_FIELD from '@salesforce/schema/Case.FactureSurconsommation__c';
//new fields 
import MARQUE_FIELD from '@salesforce/schema/Case.Marque__c'
import REGION_FIELD from '@salesforce/schema/Case.Region__c';
import SITEWEB_FIELD from '@salesforce/schema/Case.Site_Web_TSME__c';
import CODEBANCOPRIO_FIELD from '@salesforce/schema/Case.CodeBancoPrioritaire__c';
import PB_FIELD from '@salesforce/schema/Case.Pointbalance__c';

const CaseFields = [CASEID_FIELD,CASECOMPTE_FIELD,EFID_FIELD,SITEID_FIELD,PDSID_FIELD];
export default class LWC001_CaseRelatedRecords extends LightningElement {
    @api recordId;
    ModalResultVisible = false;
    showButtonVisible = true;
    showButtonSiteVisible = true;
    showButtonPDSVisible = true;
    SelectedRows;
    MyAccId;
    CurrentObject;
 
    MyCurEFId;
    MyCurSiteId;
    MyCurPDSId;
 
    EFIdsList;
   
    MyInitOriginalSiteList;
    MyOriginalSiteList;
    MySiteList;
    MySiteListLimit;
    MyEFList;
    MyEFListLimit ;
    MyPDSList;
    MyPDSListLimit;
 
    EFSelectedValue;
    SiteSelectedValue;
    PDSSelectedValue;
 
    EFODYValue;
    EFCOMPTEODYValue;
    SiteODYValue;
    PDSODYValue;

    MarqueValue ;
    RegionValue ;
    SiteWebValue ;
    CodeBancoPrioValue;
    pbValue;

    defaultSiteId;
 
    EFMap;
    SiteMap;
    EFMap;
 
   

    CurList;
    labelPDSListEmpty;
    labelSiteListEmpty;
    showListPDSorLabel;
    showListSiteOrLabel;
    @track EFIdsSelected ;
    @track SiteIdsSelected ;
    @track isLoading = false;
    @wire(getRecord, {recordId: '$recordId',fields: CaseFields})
    wiredCase( { error, data } ) {
        this.isLoading = true;
        if(data) {
            this.MyAccId = data.fields.AccountId.value;
            this.MyCurEFId = data.fields.EntiteDeFacturationDemande__c.value;
            this.MyCurSiteId = data.fields.Site__c.value;
            this.MyCurPDSId = data.fields.PDSDemande__c.value;
            this.SiteSelectedValue = data.fields.Site__c.value;
        } else if (error) {
            console.log(error);
        }
        this.isLoading = false;
    }
    

    @wire(GetEFs, { AccountId: '$MyAccId', EFId:'$MyCurEFId'})
    wiredEntiteFacturation( { error, data } ) {
        this.MarqueValue = '';
        this.RegionValue = '';
        this.SiteWebValue = '';
        this.CodeBancoPrioValue = '';
        this.pbValue= '';
        if(data) {
            var CurEFmap = new Map();
            var tempEFList = [];
            var tempEFLimitedList = [];
            var tempEFIdList = [];
            for(var i=0; i<data.length; i++){              
                tempEFIdList.push(data[i].Id);
                let EFTemp;
 
                if(data.length==1||this.MyCurEFId==data[i].Id){
                    EFTemp = {...data[i],checked: true};
                    this.EFSelectedValue = data[i].Id;
                    this.EFODYValue = data[i].ODYActeurID__c;
                    this.EFCOMPTEODYValue =  data[i].ODYCompteID__c;
                }
                else
                    EFTemp = {...data[i],checked: data[i].Id == this.MyCurEFId ? true : false};
                tempEFList.push(EFTemp);
                CurEFmap.set(data[i].Id,EFTemp);
                if(i<=3)tempEFLimitedList.push(EFTemp);
            }
            this.EFMap = CurEFmap;
            //this.EFIdsList = tempEFIdList;
            this.MyEFListLimit = tempEFLimitedList;
            this.MyEFList = tempEFList;
            console.log(this.MyEFList.length);
            this.EFIdsSelected = this.MyCurEFId;
            this.showButtonVisible = true;
            if(this.MyEFList.length > 4){
                this.showButtonVisible = false;
            }
            this.showListLimitEF();
        } else if (error) {
            console.log(error);
        }
 
    }
    showListLimitEF(){
        this.MyEFListLimit = [];
        let EFTemp = [];
        let EFTemptest = [];
        let EFSelectedId = '';
        if(this.MyEFList.length >4){
            for(var i=0; i<this.MyEFList.length; i++){
                if(this.MyEFList[i].checked == true){
                    this.MyEFListLimit.push(this.MyEFList[i]);
                    EFSelectedId = this.MyEFList[i].Id;
                } else {
                    EFTemp.push(this.MyEFList[i]);
                }
            }
            for(var i=0; i<this.MyEFList.length; i++){
                if(this.MyEFListLimit.length <4){
                    if(EFSelectedId != this.MyEFList[i].Id){
                        this.MyEFListLimit.push(this.MyEFList[i]);
                    }
                }
            }
            let diff1= this.MyEFList.filter(Val=> !this.MyEFListLimit.includes(Val));
            this.MyEFList = this.MyEFListLimit.concat(diff1)
        } else {
            for(var i=0; i<this.MyEFList.length; i++){
                if(this.MyEFList.length == 1){
                    this.EFIdsSelected = this.MyEFList[0].Id
                }
                 this.MyEFListLimit.push(this.MyEFList[i]);
            }
        }
       
        if(this.EFIdsSelected && this.EFIdsSelected.trim() !== ''){
            this.handleGetSite();
        }
    }
    handleGetSite(){
        GetSites({ EFIdsList: this.EFIdsSelected,AccountId: this.MyAccId})
        .then(data => {
            if(data){
                var siteIdByAsset = data?.siteIdByAsset?.[0];
            var CurSitemap = new Map();
            var tempSiteList = [];
            var tempSiteLimitedList = [];
            var tempSiteIds = [];
            for(var i=0; i<data.siteList.length; i++){
                let SiteTemp
                if((data.siteList.length==1||this.MyCurSiteId==data.siteList[i].Id) && siteIdByAsset == null ) {
                    this.SiteSelectedValue =data.siteList[i].Id;
                    this.SiteODYValue = data.siteList[i].ODYSiteID__c;
                    SiteTemp = {...data.siteList[i],checked: true};
                    this.SiteIdsSelected = data.siteList[i].Id;
                    tempSiteIds.push(data.siteList[i].Id);
                } else
                    if(data.siteList[i].Id == siteIdByAsset) {
                        SiteTemp = {...data.siteList[i],checked: true};
                        this.SiteSelectedValue =data.siteList[i].Id;
                        this.SiteODYValue = data.siteList[i].ODYSiteID__c;
                        this.SiteIdsSelected = data.siteList[i].Id;
                    }
                else{
                    //SiteTemp = {...data.siteList[i],checked: data.siteList[i].Id == this.MyCurSiteId ? true : false};
                    SiteTemp = {...data.siteList[i],checked: false};
                    /*if(data.siteList[i].Id == this.MyCurSiteId){
                        this.SiteIdsSelected = data.siteList[i].Id;
                    }*/
                }
                tempSiteIds.push(data.siteList[i].Id);
                tempSiteList.push(SiteTemp);
                CurSitemap.set(data.siteList[i].Id,SiteTemp);
                if(i<=3){
                    tempSiteLimitedList.push(SiteTemp);
                }
            }
           
            this.SiteMap = CurSitemap;
            this.MyInitOriginalSiteList = tempSiteIds;
            this.MyOriginalSiteList = tempSiteIds;
            this.MySiteListLimit = tempSiteLimitedList;
            this.MySiteList = tempSiteList;
            this.showButtonSiteVisible = true;
            if(this.MySiteList.length > 4){
                this.showButtonSiteVisible = false;
            }
            this.showListSiteOrLabel = false;
                if(this.MySiteList.length <1){
                    this.labelSiteListEmpty = 'Aucun site disponible : merci de sélectionner une autre EF';
                    this.showListSiteOrLabel = true;
                    this.SiteIdsSelected = '';
                }
            this.showListLimitSite();
            } else {
                this.MySiteList = [];
                this.labelSiteListEmpty = 'Aucun site disponible : merci de sélectionner une autre EF';
                this.showListSiteOrLabel = true;
                this.SiteIdsSelected = '';
                this.showListLimitSite();
            }

        })
        .catch(error => {

		})

    }
    /*GetServiceSouscrit({ EFId: this.EFSelectedValue,SiteId: this.SiteSelectedValue})*/
    /*@wire(GetSites, { EFIdsList: '$EFIdsSelected',AccountId: '$MyAccId'})
    wiredSite( { error, data } ) {
        console.log('##DataSite##'+this.EFIdsSelected);
        if(data) {
            var siteIdByAsset = data?.siteIdByAsset?.[0];
            var CurSitemap = new Map();
            var tempSiteList = [];
            var tempSiteLimitedList = [];
            var tempSiteIds = [];
            for(var i=0; i<data.siteList.length; i++){
                let SiteTemp
                if((data.siteList.length==1||this.MyCurSiteId==data.siteList[i].Id) && siteIdByAsset == null ) {
                    this.SiteSelectedValue =data.siteList[i].Id;
                    this.SiteODYValue = data.siteList[i].ODYSiteID__c;
                    SiteTemp = {...data.siteList[i],checked: true};
                    this.SiteIdsSelected = data.siteList[i].Id;
                    tempSiteIds.push(data.siteList[i].Id);
                } else
                    if(data.siteList[i].Id == siteIdByAsset) {
                        SiteTemp = {...data.siteList[i],checked: true};
                        this.SiteSelectedValue =data.siteList[i].Id;
                        this.SiteODYValue = data.siteList[i].ODYSiteID__c;
                        this.SiteIdsSelected = data.siteList[i].Id;
                    }
                else{
                    SiteTemp = {...data.siteList[i],checked: false};
                }
                tempSiteIds.push(data.siteList[i].Id);
                tempSiteList.push(SiteTemp);
                CurSitemap.set(data.siteList[i].Id,SiteTemp);
                if(i<=3){
                    tempSiteLimitedList.push(SiteTemp);
                }
            }
           
            this.SiteMap = CurSitemap;
            this.MyInitOriginalSiteList = tempSiteIds;
            this.MyOriginalSiteList = tempSiteIds;
            this.MySiteListLimit = tempSiteLimitedList;
            this.MySiteList = tempSiteList;
            this.showButtonSiteVisible = true;
            if(this.MySiteList.length > 4){
                this.showButtonSiteVisible = false;
            }
            this.showListSiteOrLabel = false;
                if(this.MySiteList.length <1){
                    this.labelSiteListEmpty = 'Aucun site disponible : merci de sélectionner une autre EF';
                    this.showListSiteOrLabel = true;
                    this.SiteIdsSelected = '';
                }
            this.showListLimitSite();
        } else {
            this.MySiteList = [];
            this.labelSiteListEmpty = 'Aucun site disponible : merci de sélectionner une autre EF';
            this.showListSiteOrLabel = true;
            this.SiteIdsSelected = '';
            this.showListLimitSite();
        }
    }*/
 
    showListLimitSite(){
        this.MySiteListLimit = [];
        let SiteTemp = [];
        let SiteSelectedId = '';
        if(this.MySiteList.length >4){
           
            for(var i=0; i<this.MySiteList.length; i++){
                const site = this.MySiteList[i];
                site.TypePDS = (site.TypePDS__c === 'compteur général')? true:false;
                if(site.checked == true){
                    this.MySiteListLimit.push(site);
                    SiteSelectedId = site.Id;
                } else {
                    SiteTemp.push(site);
                }
            }
            for(var i=0; i<this.MySiteList.length; i++){
                if(this.MySiteListLimit.length <4 ){
                        if(SiteSelectedId != this.MySiteList[i].Id){
                            this.MySiteListLimit.push(this.MySiteList[i]);
                        }
                }
            }
            let diff1= this.MySiteList.filter(Val=> !this.MySiteListLimit.includes(Val));
            this.MySiteList = this.MySiteListLimit.concat(diff1)
 
        } else {
            for(var i=0; i<this.MySiteList.length; i++){
                    const site = this.MySiteList[i];
                    site.TypePDS = (site.TypePDS__c === 'compteur général')? true:false;
                    //this.MySiteListLimit.push(this.MySiteList[i]);
                    this.MySiteListLimit.push(site);
                }
        }
       
    }
    @wire(GetPDSs, { SiteId: '$SiteIdsSelected' })
    wiredPDS( { error, data } ) {
        if(data) {
            var CurPDSmap = new Map();
            console.log('##DataPDS##'+data);
            var tempPDSList = [];
            var tempPDSLimitedList = [];
            for(var i=0; i<data.length; i++){
               
                let PDSTemp;
                if(data.length==1||this.MyCurEFId==data[i].Id){
                    PDSTemp = {...data[i],checked: true};
                    this.PDSSelectedValue = data[i].Id;
                    this.PDSODYValue = data[i].ODYPDSID__c;
                }else {
                    PDSTemp = {...data[i],checked: data[i].Id == this.MyCurPDSId ? true : false};
                }
                tempPDSList.push(PDSTemp);
 
                CurPDSmap.set(data[i].Id,PDSTemp);
               
                if(i<=3)tempPDSLimitedList.push(PDSTemp);
            }
            this.PDSMap = CurPDSmap;
            this.MyPDSListLimit = tempPDSLimitedList;
            this.MyPDSList = tempPDSList;
 
                this.showButtonPDSVisible = true;
                if(this.MyPDSList.length > 4){
                    this.showButtonPDSVisible = false;
                }
                this.showListPDSorLabel = false;
                if(this.MyPDSList.length <1){
                    this.labelPDSListEmpty = 'Aucun PDS disponible : merci de sélectionner un autre site';
                    this.showListPDSorLabel = true;
                    this.PDSSelectedValue = '';
                    this.PDSODYValue = '';
                }
               
                this.showListLimitPDS();
        } else{
            this.labelPDSListEmpty = 'Aucun PDS disponible : merci de sélectionner un autre site';
            this.showListPDSorLabel = true;
            this.PDSSelectedValue = '';
            this.PDSODYValue = '';
        }
    }
 
    showListLimitPDS(){
        this.MyPDSListLimit = [];
        let SiteTemp = [];
        if(this.MyPDSList.length >4){
           
            for(var i=0; i<this.MyPDSList.length; i++){
                const pds = this.MyPDSList[i];
                pds.EtatPDS = (pds.EtatPDS__c === 'I')? 'slds-truncate slds-text-color_error slds-text-title_bold':'slds-truncate';
                pds.EtatPDSValue = (pds.EtatPDS__c === 'I')? 'Supprimé': (pds.EtatPDS__c === 'R')? 'En service':'';
                pds.EtatSourcePDS = (pds.EtatSourcePDS__c === 'D')? 'slds-truncate slds-text-color_error slds-text-title_bold':'slds-truncate';
                pds.EtatSourcePDSValue = (pds.EtatSourcePDS__c === 'D')? 'Déconnecté':(pds.EtatSourcePDS__c === 'C')?'Connecté':'';

                if(pds.checked == true){
                    this.MyPDSListLimit.push(pds);
                    this.PDSSelectedValue = pds.Id;
                    this.PDSODYValue = pds.ODYPDSID__c;
                } else {
                    SiteTemp.push(pds);
                }
            }
            for(var i=0; i<this.MyPDSList.length; i++){
                if(this.MyPDSListLimit.length <4 ){
                        if(this.PDSSelectedValue != this.MyPDSList[i].Id){
                            this.MyPDSListLimit.push(this.MyPDSList[i]);
                        }
                }
            }
            let diff1= this.MyPDSList.filter(Val=> !this.MyPDSListLimit.includes(Val));
            this.MyPDSList = this.MyPDSListLimit.concat(diff1)
 
        } else {
            for(var i=0; i<this.MyPDSList.length; i++){
                    const pds = this.MyPDSList[i];
                    pds.EtatPDS = (pds.EtatPDS__c === 'I')? 'slds-truncate slds-text-color_error slds-text-title_bold':'slds-truncate';
                    pds.EtatPDSValue = (pds.EtatPDS__c === 'I')? 'Supprimé': (pds.EtatPDS__c === 'R')? 'En service':'';    
                    pds.EtatSourcePDS = (pds.EtatSourcePDS__c === 'D')? 'slds-truncate slds-text-color_error slds-text-title_bold':'slds-truncate';
                    pds.EtatSourcePDSValue = (pds.EtatSourcePDS__c === 'D')? 'Déconnecté':(pds.EtatSourcePDS__c === 'C')?'Connecté':'';
                    this.MyPDSListLimit.push(pds);
                }
        }
       
    }
    handleEFSelection(e){
        this.EFIdsSelected = [];
        this.template.querySelectorAll('[name="EFItem"]').forEach(c => {
            if(c.checked) c.checked = false;
        });
        for(var i=0; i<this.MyEFList.length; i++){
            this.MyEFList[i].checked=false;
            this.SiteIdsSelected = '';
        }
        if(this.MySiteList != null){
        for(var i=0; i<this.MySiteList.length; i++){
            this.MySiteList[i].checked=false;
            this.SiteIdsSelected = '';
            this.SiteSelectedValue = '';
        }
    }
        this.MySiteList = [];
         if(this.MyPDSList != null){
            for(var i=0; i<this.MyPDSList.length; i++){
            this.MyPDSList[i].checked=false;
            }
            this.MyPDSList = [];
            this.MyPDSListLimit = [];
        }
       
        if(e.target.value==this.EFSelectedValue){
            e.target.checked = false;
            this.EFSelectedValue = null;
            this.EFODYValue = null;
            this.EFCOMPTEODYValue = null;
            this.EFIdsSelected= '';
        }else{
            e.target.checked = true;
            this.EFSelectedValue = e.target.value;
            for(var i=0; i<this.MyEFList.length; i++){
                if(this.MyEFList[i].Id == this.EFSelectedValue){
                    this.EFODYValue = this.MyEFList[i].ODYActeurID__c;
                    this.EFCOMPTEODYValue = this.MyEFList[i].ODYCompteID__c;
                }
            }
            this.MyEFList[e.target.dataset.index].checked=true;
            this.EFIdsSelected=this.EFSelectedValue;
        }
        var tempEFIdList = [];
        tempEFIdList.push(this.EFSelectedValue);
        //this.EFIdsList = tempEFIdList;
        //this.EFIdsSelected.push(this.EFSelectedValue);
        this.isLoading = false;
        this.handleGetSite();
    }
    handleSiteSelection(e){
        var SiteListUpdated = [];
        this.template.querySelectorAll('[name="SiteItem"]').forEach(c => {
        if(c.checked) c.checked = false;
        });
        /*this.template.querySelectorAll('[name="EFItem"]').forEach(a => {
            if(a.checked) a.checked = false;
        });*/
        this.template.querySelectorAll('[name="PDSItem"]').forEach(b => {
            if(b.checked) b.checked = false;
        });
       
       /* for(var i=0; i<this.MyEFList.length; i++){
            this.MyEFList[i].checked=false;
        }*/
        for(var i=0; i<this.MySiteList.length; i++){
            this.MySiteList[i].checked=false;
        }
        if(this.MyPDSList != null){
        for(var i=0; i<this.MyPDSList.length; i++){
            this.MyPDSList[i].checked=false;
        }}
 
        if(e.target.value==this.SiteSelectedValue){
            e.target.checked = false;
            this.SiteSelectedValue = null;
            this.SiteODYValue = null;
            //this.MyOriginalSiteList = this.MyInitOriginalSiteList;
            this.MyOriginalSiteList = null;
            this.SiteIdsSelected = '';
        }else{
            e.target.checked = true;
            this.SiteSelectedValue = e.target.value;
            for(var i=0; i<this.MySiteList.length; i++){
                if(this.MySiteList[i].Id == this.SiteSelectedValue){
                    this.SiteODYValue = this.MySiteList[i].ODYSiteID__c;
                }
            }
            this.MyOriginalSiteList = null;
            SiteListUpdated.push(this.SiteSelectedValue);
            this.MyOriginalSiteList = SiteListUpdated;
            this.SiteIdsSelected = this.SiteSelectedValue;
            for(var i=0; i<this.MySiteList.length; i++){
                if(this.MySiteList[i].Id == e.target.value){
                    this.MySiteList[i].checked=true;
                }
            }
        }
    }
    handlePDSSelection(e){
        this.template.querySelectorAll('[name="PDSItem"]').forEach(c => {
            if(c.checked) c.checked = false;
        });
        for(var i=0; i<this.MyPDSList.length; i++){
            this.MyPDSList[i].checked=false;
        }
        if(e.target.value==this.PDSSelectedValue){
            e.target.checked = false;
            this.PDSSelectedValue = null;
            this.PDSODYValue = null
        }else{
            e.target.checked = true;
            this.PDSSelectedValue = e.target.value;
            for(var i=0; i<this.MyPDSList.length; i++){
                if(this.MyPDSList[i].Id == this.PDSSelectedValue){
                    this.PDSODYValue = this.MyPDSList[i].ODYPDSID__c;
                }
            }
 
            //this.MyPDSList[e.target.dataset.index].checked=true;
        }
        for(var i=0; i<this.MyPDSList.length; i++){
            if(this.MyPDSList[i].Id == e.target.value){
                this.MyPDSList[i].checked=true;
            }
        }
 
    }
 
    async openConfirmModal(e) {
        const result = await MyConfirmModal.open({
            size: 'small',
            description: 'Accessible description of modal\'s purpose'
        });
        if(result === 'close'){
            this.dispatchEvent(
                new ShowToastEvent({
                  title: "Record update cancel",
                  message: 'Record update cancel',
                  variant: "info",
                }),
              );
        } else if(result === 'undefined'){
            this.dispatchEvent(
                new ShowToastEvent({
                  title: "Record update cancel",
                  message: 'Record update cancel',
                  variant: "info",
                }),
              );
        } else {
            //this.saveRecord();
            this.handleGetAsset();
        }
    }

    handleGetAsset(){
		GetServiceSouscrit({ EFId: this.EFSelectedValue,SiteId: this.SiteSelectedValue})
		.then(data => {
            this.MarqueValue = data[0].Marque__c;
            this.RegionValue = data[0].Region__c;
            this.SiteWebValue = data[0].Site_web__c;
            this.CodeBancoPrioValue = data[0].CodeBancoPrioritaire__c;
            this.pbValue = data[0].PointBalance__c;
            this.saveRecord();
		})
		.catch(error => {
            this.saveRecord();
		})
        
	} 
 
    saveRecord() {
      this.isLoading = true;
      const fields = {};
      fields[CASEID_FIELD.fieldApiName] = this.recordId;
      if(this.EFSelectedValue !== null && this.EFSelectedValue !== '') {
        fields[EFID_FIELD.fieldApiName] = this.EFSelectedValue;
      }
      if(this.SiteSelectedValue !== null && this.SiteSelectedValue !== '') {
        fields[SITEID_FIELD.fieldApiName] = this.SiteSelectedValue;
      }
      if(this.PDSSelectedValue !== null && this.PDSSelectedValue !== '') {
        fields[PDSID_FIELD.fieldApiName] = this.PDSSelectedValue;
      }
      if(this.EFODYValue !== null && this.EFODYValue !== '') {
        fields[EFODYID_FIELD.fieldApiName] = this.EFODYValue;
      }
      if(this.SiteODYValue !== null && this.SiteODYValue !== '') {
        fields[SITEODYID_FIELD.fieldApiName] = this.SiteODYValue;
      }
      if(this.PDSODYValue !== null && this.PDSODYValue !== '') {
        fields[PDSODYID_FIELD.fieldApiName] = this.PDSODYValue;
      }
      if(this.EFCOMPTEODYValue !== null && this.EFCOMPTEODYValue !== '') {
        fields[COMPTEODYID_FIELD.fieldApiName] = this.EFCOMPTEODYValue;
      }
      if(this.MarqueValue !== null && this.MarqueValue !== '') {
        fields[MARQUE_FIELD.fieldApiName] = this.MarqueValue;
      }
      if(this.RegionValue !== null && this.RegionValue !== '') {
        fields[REGION_FIELD.fieldApiName] = this.RegionValue;
      }
      if(this.SiteWebValue !== null && this.SiteWebValue !== '') {
        fields[SITEWEB_FIELD.fieldApiName] = this.SiteWebValue;
      }
      if(this.pbValue !== null && this.pbValue !== '') {
        fields[PB_FIELD.fieldApiName] = this.pbValue;
      }
      if(this.CodeBancoPrioValue !== null && this.CodeBancoPrioValue !== '') {
        fields[CODEBANCOPRIO_FIELD.fieldApiName] = this.CodeBancoPrioValue;
      }
      if(this.MyCurEFId != this.EFSelectedValue ){
        fields[FACTCONS_FIELD.fieldApiName] = ''; 
      }

      //this.MarqueValue
      const recordInput = { fields };
      updateRecord(recordInput)
        .then(() => {
          this.dispatchEvent(
            new ShowToastEvent({
              title: "Success",
              message: "Case updated",
              variant: "success",
            }),
          );
 
        })
        .catch((error) => {
          this.dispatchEvent(
            new ShowToastEvent({
              title: "Error creating record",
              message: error.body.message,
              variant: "error",
            }),
          );
        });
        this.isLoading = false;
  }
  async openModal(e) {
    this.ModalResultVisible=false;
    console.log('##this.MySiteList##'+JSON.stringify(this.MySiteList));
    console.log('##e.currentTarget.id##'+e.currentTarget.id);
    this.CurrentObject = e.currentTarget.id;
    let selectedList = '';
    if(e.currentTarget.id.includes('EF')){
        this.CurList = this.MyEFList;
        selectedList = 'EF';
    }
    if(e.currentTarget.id.includes('Site')){
        this.CurList = this.MySiteList;
        selectedList = 'Site';
    }
    if(e.currentTarget.id.includes('PDS')){
        this.CurList = this.MyPDSList;
        selectedList = 'PDS';
    }
    const result = await MyModal.open({
        size: 'large',
        description: 'Accessible description of modal\'s purpose',
        content: this.CurList,
        CurrentObject: this.CurrentObject
    });
    if(result === 'close'){
        this.showListLimitEF();
    }  else {
        if(selectedList == 'EF'){
            this.EFIdsSelected = result;
            this.EFSelectedValue = result;
           
            for(var i=0; i<this.MyEFList.length; i++){
                if(this.EFIdsSelected==this.MyEFList[i].Id){
                    this.MyEFList[i].checked =true ;
                    this.EFODYValue = this.MyEFList[i].ODYActeurID__c;
                    this.EFCOMPTEODYValue = this.MyEFList[i].ODYCompteID__c;
                } else {
                    this.MyEFList[i].checked =false ;
                }
            }
            this.showListLimitEF();
        }
        if(selectedList == 'Site'){
            this.SiteIdsSelected = result;
            this.SiteSelectedValue = result;
           
            for(var i=0; i<this.MySiteList.length; i++){
                if(this.SiteIdsSelected==this.MySiteList[i].Id){
                    this.MySiteList[i].checked =true ;
                    this.SiteODYValue = this.MySiteList[i].ODYSiteID__c;
                } else {
                    this.MySiteList[i].checked =false ;
                }
            }
            this.showListLimitSite();
        }
        if(selectedList == 'PDS'){
            this.PDSSelectedValue = result;
           
            for(var i=0; i<this.MyPDSList.length; i++){
                if(this.PDSSelectedValue==this.MyPDSList[i].Id){
                    this.MyPDSList[i].checked =true ;
                    this.PDSODYValue = this.MyPDSList[i].ODYPDSID__c;
                } else {
                    this.MyPDSList[i].checked =false ;
                }
            }
            this.showListLimitPDS();
        }
    }
   
}
    hanldeProgressValueChange(event) {
    this.SelectedRows = event.detail;
    this.ModalResultVisible=true;
    }
 
    handleMouseout(event) {
        let datasetId = event.target.dataset.id;
        const toolTipDiv = this.template.querySelector("div.ModelTooltip[data-id=" +datasetId+"]");
            toolTipDiv.style.opacity = 0;
            toolTipDiv.style.display = "none";
    }
 
    handleMouseover(event) {
        let datasetId = event.target.dataset.id;
        const toolTipDiv = this.template.querySelector("div.ModelTooltip[data-id=" +datasetId+"]");
            toolTipDiv.style.opacity = 1;
            toolTipDiv.style.display = "block";
            window.clearTimeout(this.delayTimeout);
            this.delayTimeout = setTimeout(() => {
                this.objRecordId = this.recordId;
            }, 50);
        
    }
}