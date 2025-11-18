import { LightningElement, api, wire, track } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { RefreshEvent } from 'lightning/refresh'; 
import uploadPhotoIdFile from '@salesforce/apex/LeadPhotoIDFileUploader.downloadAndUploadPhotoIdFile';
import getLatestPhotoIdFile from '@salesforce/apex/GoogleDriveFileService.getLatestPhotoIdFile';

import PHOTO_ID_URL_FIELD from '@salesforce/schema/Lead.Photo_ID_URL__c';

const IMAGE_DISPLAY_DELAY_MS = 3000;

export default class LeadPhotoIdDisplay extends LightningElement {
    @api recordId;

    @track isProcessing = false;
    @track error;
    @track directImageUrl = '';
    @track alreadyHasPhotoIdFile = false;


    @wire(getRecord, { recordId: '$recordId', fields: [PHOTO_ID_URL_FIELD] })
    leadRecord;

    @wire(getLatestPhotoIdFile, { leadId: '$recordId' })
        wiredLatestPhotoIdFile({ error, data }) {
    if (data) {
        this.directImageUrl = data;
        this.alreadyHasPhotoIdFile = true;
        this.error = undefined;
        console.log('Existing photo URL loaded:', data);
    } else if (error) {
        this.directImageUrl = '';
        this.alreadyHasPhotoIdFile = false;
        this.error = 'Error retrieving existing photo: ' + (error.body ? error.body.message : error.message);
        console.error('Error wiredLatestPhotoIdFile:', JSON.stringify(error));
    }
}


    // Getter to check if the Photo_ID_URL__c field has a value
    get hasPhotoIdUrl() {
        return getFieldValue(this.leadRecord.data, PHOTO_ID_URL_FIELD);
    }

    get uploadButtonLabel() {
        if (this.isProcessing) {
            return 'Processing...';
        }
        return this.hasPhotoIdUrl ? 'View & Upload Photo ID' : 'No Drive URL to Upload';
    }

 // GETTER FOR DISABLED LOGIC INSIDE HTML
    get isButtonDisabled() {
        return this.isProcessing || !this.hasPhotoIdUrl || this.alreadyHasPhotoIdFile;  
    }



    async handleUploadClick() {
        if (!this.recordId) {
            this.showToast('Error', 'Lead Id is missing.', 'error');
            return;
        }

        if (!this.hasPhotoIdUrl) {
            this.showToast('Warning', 'No Google Drive Photo ID URL found on this Lead record.', 'warning');
            return;
        }

        this.isProcessing = true;
        this.error = null; // Clearing previous errors
        this.directImageUrl = ''; // Clearing current image display while processing

        try {
            const contentVersionId = await uploadPhotoIdFile({ leadId: this.recordId });

            if (contentVersionId) {
                
                // V2 - Delaying before setting the image URL, since a broken image can be generated if the wait time is too short
                this.showToast('Success', 'Photo ID uploaded. Image loading shortly...', 'info');
                console.log('Upload success, ContentVersionId:', contentVersionId, ' - waiting to display image.');

                await new Promise(resolve => setTimeout(resolve, IMAGE_DISPLAY_DELAY_MS)); // Delay of 3 seconds

                this.directImageUrl = `/sfc/servlet.shepherd/version/renditionDownload?rendition=THUMB720BY480&versionId=${contentVersionId}`;
                //this.directImageUrl = `/sfc/servlet.shepherd/version/download/${contentVersionId}`;
                //this.directImageUrl = `/sfc/servlet.shepherd/version/renditionDownload?rendition=PDF&versionId=${contentVersionId}`;
                

                this.alreadyHasPhotoIdFile = true; //To prevent re uploads
                console.log('Image URL set:', this.directImageUrl);

                this.dispatchEvent(new RefreshEvent());
                console.log('RefreshEvent dispatched.');


            } else {
                this.showToast('Error', 'Upload failed: No ContentVersion ID returned by Apex.', 'error');
            }

        } catch (err) {
            this.error = err.body ? err.body.message : err.message;
            this.showToast('Error', 'Error during upload: ' + this.error, 'error');
            console.error('Upload Error:', JSON.stringify(err));
        } finally {
            this.isProcessing = false; // Always re-enabling the button in this case
        }
    }

    /**
     * Helper method to dispatch a toast event.
     * @param {string} title - The title of the toast message.
     * @param {string} message - The body message of the toast.
     * @param {string} variant - The type of toast (success, error, warning, info).
     */
    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
            mode: 'dismissable' // Allows users to close the toast manually
        });
        this.dispatchEvent(event);
    }
}