/**
 * @description       : 
 * @author            : Khalidou Sow BA
 * @group             : 
 * @last modified on  : 27-01-2023
 * @last modified by  : Khalidou Sow BA
**/
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export const showToast = function (componentContext, title, variant, message) {

    const toastEvent = new ShowToastEvent(
        {
            title,
            message,
            variant
        }

    );
    componentContext.dispatchEvent(toastEvent);

}

export const capitalizeString = function (str) {
    if (!str) {
        return str;
    }
    str = str.toLowerCase();
    return str[0].toUpperCase() + str.slice(1);
}

export const normalizeString = function (str) {

        str= str.toUpperCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/\s+/g, '-').replace('-', ' ');
       
        return str;
}