/**
 * @description       : 
 * @author            : Khalidou I. Sow BA
 * @group             : 
 * @last modified on  : 02-08-2023
 * @last modified by  : Khalidou I. Sow BA
 * Modifications Log
 * Ver   Date         Author               Modification
 * 1.0   02-08-2023   Khalidou I. Sow BA   Initial Version
**/
import { api, LightningElement } from 'lwc';

export default class RapAdressItem extends LightningElement {

    @api item = {};
    @api prop;

    get displayedData() { 
        if(this.item){
            return this.item[`${this.prop}`]
        }
    }
    setSelected(event) {
        const eventCustom = new CustomEvent('selected', {
            detail: {
                "data": this.item,
            }
        });
        this.dispatchEvent(eventCustom);
    }
}