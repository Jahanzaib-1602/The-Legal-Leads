import { LightningElement, api, track, wire } from 'lwc';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { subscribe, unsubscribe, onError } from 'lightning/empApi';

import sendToPrimary from '@salesforce/apex/PandadocQuestionnaireSender.sendToPrimary';
import sendToSecondary from '@salesforce/apex/PandadocQuestionnaireSender.sendToSecondary';
import hasExistingDocument from '@salesforce/apex/PandadocQuestionnaireSender.hasExistingDocument';

export default class PandaDocSender extends LightningElement {
    @api recordId;

    @track isLoading = true;
    @track statusMessage = 'Checking document status...';
    @track statusType = 'default';
    @track documentExists = false;
    
    subscription = {};
    channelName = '/event/HIPAA_Document_Signed__e';

    @wire(hasExistingDocument, { leadId: '$recordId' })
    wiredDocStatus({ error, data }) {
        if (data === true) {
            this.documentExists = true;
            this.statusMessage = 'A document has already been sent for this lead.';
            this.statusType = 'default';
        } else if (data === false) {
            this.documentExists = false;
            this.statusMessage = 'Ready to send documents.';
        } else if (error) {
            this.statusMessage = 'Error checking document status. Please try again.';
            this.statusType = 'error';
        }
        this.isLoading = false; 
    }

    connectedCallback() {
        this.handleSubscribe();
    }

    disconnectedCallback() {
        this.handleUnsubscribe();
    }

    handleSubscribe() {
        const messageCallback = (response) => {
            console.log('Platform Event Received: ', JSON.stringify(response));
            
            const eventLeadId = response.data.payload.LeadId__c;

            if (eventLeadId === this.recordId) {
                this.showAttachmentToast();
            }
        };

        subscribe(this.channelName, -1, messageCallback).then(response => {
            console.log('Successfully subscribed to : ', JSON.stringify(response.channel));
            this.subscription = response;
        });

        onError(error => {
            console.error('EMP API Subscription Error: ', JSON.stringify(error));
        });
    }

    handleUnsubscribe() {
        // Unsubscribe from the channel
        unsubscribe(this.subscription, response => {
            console.log('Unsubscribed from: ', JSON.stringify(response.subscription));
        });
    }

    showAttachmentToast() {
        const evt = new ShowToastEvent({
            title: "Document Attached",
            message: "CMD HIPAA Document has been signed and attached to this lead.",
            variant: "success",
            //mode: "sticky"
        });
        this.dispatchEvent(evt);
    }


    handleSendToPrimary() {
        this.callApex(sendToPrimary, 'Primary Email & SMS', () => {
            this.documentExists = true; 
        });
    }

    handleSendToSecondary() {
        this.callApex(sendToSecondary, 'Secondary Email & SMS', () => {
            this.documentExists = true;
        });
    }

    
    callApex(apexMethod, targetDescription, successCallback) {
        this.isLoading = true;
        this.statusType = 'default';
        this.statusMessage = `Sending document to ${targetDescription}...`;

        apexMethod({ leadId: this.recordId })
            .then(result => {
                if (result.error) {
                    this.statusMessage = result.error;
                    this.statusType = 'error';
                } else {
                    this.statusMessage = result.status || 'Document sent successfully!';
                    this.statusType = 'success';
                    
                    if (successCallback) {
                        successCallback();
                    }
                }
            })
            .catch(error => {
                let errorMessage = 'An unexpected error occurred.';
                if (error.body && error.body.message) {
                    errorMessage = error.body.message;
                } else if (error.message) {
                    errorMessage = error.message;
                }
                this.statusMessage = errorMessage;
                this.statusType = 'error';
            })
            .finally(() => {
                this.isLoading = false;
            });
    }


    get areButtonsDisabled() {
        return this.isLoading || this.documentExists;
    }

    get statusContainerClass() {
        let baseClass = 'slds-p-around_medium slds-border_top slds-text-align_center';
        if (this.statusType === 'success') {
            return baseClass + ' slds-theme_success';
        }
        if (this.statusType === 'error') {
            return baseClass + ' slds-theme_error';
        }
        return baseClass;
    }

    get statusMessageClass() {
        if (this.statusType === 'success' || this.statusType === 'error') {
            return 'slds-text-heading_small';
        }
        return 'slds-text-color_weak';
    }
}