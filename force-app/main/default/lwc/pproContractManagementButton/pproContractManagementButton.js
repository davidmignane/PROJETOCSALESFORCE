import { LightningElement } from 'lwc';
import { loadStyle } from 'lightning/platformResourceLoader';
import pproContractManagementModal from 'c/pproContractManagementModal';

export default class pproContractManagementButton extends LightningElement {
    async handleOpenModal() {
        await pproContractManagementModal.open({
            size: 'large'
        });
    }
}