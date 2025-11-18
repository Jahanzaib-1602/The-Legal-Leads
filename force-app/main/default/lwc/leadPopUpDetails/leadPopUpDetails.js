import { LightningElement, api, track } from 'lwc';
import checkLeadInfo from '@salesforce/apex/LeadPopupController.checkLeadInfo';

export default class LeadPopUpDetails extends LightningElement {
    @api recordId; // The Lead record ID
    @track showModal = false; // Controls modal visibility
    @track showCreationNotice = false; // Flag for 90-day notice
    @track isSalesAgent = false; // Flag to determine if the user is a sales agent
    orgUrl;
    connectedCallback() {
        this.orgUrl = window.location.origin;
        this.fetchLeadInfo();
    }

    fetchLeadInfo() {
        checkLeadInfo({ leadId: this.recordId })
            .then(result => {
                this.isSalesAgent = result.isSalesAgent;
                this.showCreationNotice = result.showCreationNotice;

                // Always show the modal, but display different messages based on user profile
                if(this.showCreationNotice){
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
        window.location.href = this.orgUrl;//'https://thelegalleads.lightning.force.com/lightning/page/home';
    }

    proceed() {
        this.showModal = false;
    }

    handleBackdropClick(event) {
        if (event.target === event.currentTarget) {
            this.closeModal();
        }
    }
}