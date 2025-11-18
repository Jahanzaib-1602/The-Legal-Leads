import { LightningElement, api, track } from 'lwc';
import checkLeadStatus from '@salesforce/apex/LeadPendingIDVerification.checkLeadStatus';

export default class LeadPendingIdVerificationPopUp extends LightningElement {
    @api recordId; // The Lead record ID
    @track showModal = false; // Controls modal visibility
    @track isSalesAgent = false; // Flag to determine if the user is a sales agent
    @track showPendingVerificaitonNotice = false; // Flag to determine if the creation notice should be shown
    orgUrl;
    connectedCallback() {
        this.orgUrl = window.location.origin;
        this.fetchLeadInfo();
    }

    fetchLeadInfo() {
        checkLeadStatus({ leadId: this.recordId })
            .then(result => {
                this.isSalesAgent = result.isSalesAgent;
                this.showPendingVerificaitonNotice = result.showNotice;

                // Always show the modal, but display different messages based on user profile
                if(this.showPendingVerificaitonNotice){
                    this.showModal = true;
                }
            })
            .catch(error => {
                console.error('Error retrieving lead information: ', error);
            });
    }

    // Close the modal
    closeModal() {
        console.log('here location: ', this.orgUrl);
        window.location.href = this.orgUrl; //'https://thelegalleads.lightning.force.com/lightning/page/home';
    }

    proceed() {
        this.showModal = false;
    }

    handleBackdropClick(event) {
        // check if is Agent
        if (this.isSalesAgent == true) {
            if (event.target === event.currentTarget) {
                this.closeModal();
            }
        } else {
            this.proceed();
        }
    }
}