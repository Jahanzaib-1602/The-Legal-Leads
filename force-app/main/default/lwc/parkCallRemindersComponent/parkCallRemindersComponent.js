import { LightningElement, api, track } from 'lwc';
import isVendorSet from '@salesforce/apex/ParkCallReminder.isVendorSet';

export default class ParkCallRemindersComponent extends LightningElement {
    @api recordId; // The Lead record ID
    @track showModal = false; // Controls modal visibility

    connectedCallback() {
        this.checkVendorField();
    }

    checkVendorField() {
        isVendorSet({ leadId: this.recordId })
            .then(result => {
                // Show the modal if Vendor__c is set
                this.showModal = result;
            })
            .catch(error => {
                console.error('Error retrieving lead information: ', error);
            });
    }

    // Close the modal
    closeModal() {
        this.showModal = false;
    }

    handleBackdropClick(event) {
        if (event.target === event.currentTarget) {
            this.closeModal();
        }
    }
}