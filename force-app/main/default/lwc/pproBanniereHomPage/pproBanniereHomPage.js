import { LightningElement } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import SUEZ_RESSOURCE_ASSET from '@salesforce/resourceUrl/PPRO_Suez_Assets_v2';
import userId from '@salesforce/user/Id';

/**
 * Banner component for Home Page.
 * - Shows arrow icon from a static resource
 * - Handles navigation to login page for guest users, or to a client space for authenticated users
 */
export default class PproBanniereHomPage extends NavigationMixin(LightningElement) {
    // Prefer template literals over string concatenation
    icon_fleche = `${SUEZ_RESSOURCE_ASSET}/icon-arrow.png`;

    /**
     * Click handler for "Espace Client".
     * If user is authenticated, navigate to the desired target (update pageReference as needed).
     * If user is a guest, navigate to the standard login page.
     */
    handleEspaceClient() {
        const isGuest = !userId;

        if (isGuest) {
            // Use Lightning Navigation instead of window.location for SPA-friendly navigation
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: '/login'
                }
            });
            return;
        }
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: 'espace-client'
            }
        });
    }
}