import { LightningElement, api, wire, track } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { RefreshEvent } from 'lightning/refresh'; 
import uploadPhotoIdFile from '@salesforce/apex/LeadPhotoIDFileUploader.downloadAndUploadPhotoIdFile';
import uploadCompressedPhoto from '@salesforce/apex/GoogleDriveFileService.uploadCompressedPhoto';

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
    // get isButtonDisabled() {
    //     return this.isProcessing || !this.hasPhotoIdUrl || this.alreadyHasPhotoIdFile;  
    // }
    
  

    async compressAndUpload(url) {
    try {
        // 1. Download the image as Blob
        const response = await fetch(url);
        const originalBlob = await response.blob();

        // 2. Load it into <img>
        const img = document.createElement('img');
        img.src = URL.createObjectURL(originalBlob);

        await new Promise(resolve => {
            img.onload = () => resolve();
        });

        // 3. Draw on canvas to compress
        const canvas = document.createElement('canvas');

        // Resize to 50% (you can change this)
        canvas.width = img.width * 0.6;
        canvas.height = img.height * 0.6;

        const ctx = canvas.getContext('2d');
        ctx.drawImage(img, 0, 0, canvas.width, canvas.height);

        // 4. Convert canvas to compressed JPEG blob (quality 0.7)
        const compressedBlob = await new Promise(resolve =>
            canvas.toBlob(resolve, 'image/jpeg', 0.7)
        );

        // 5. Convert compressed blob to Base64
        const base64Data = await new Promise(resolve => {
            const reader = new FileReader();
            reader.onloadend = () => resolve(reader.result.split(',')[1]);
            reader.readAsDataURL(compressedBlob);
        });

        // 6. Call Apex to upload
        const contentVersionId = await uploadCompressedPhoto({
            leadId: this.recordId,
            base64Image: base64Data
        });

        return contentVersionId;

    } catch (e) {
        console.error('Compression/Upload Error:', e);
        throw e;
    }
}


    // async handleUploadClick() {
    //     if (!this.recordId) {
    //         this.showToast('Error', 'Lead Id is missing.', 'error');
    //         return;
    //     }

    //     if (!this.hasPhotoIdUrl) {
    //         this.showToast('Warning', 'No Google Drive Photo ID URL found on this Lead record.', 'warning');
    //         return;
    //     }

    //     this.isProcessing = true;
    //     this.error = null; // Clearing previous errors
    //     this.directImageUrl = ''; // Clearing current image display while processing

    //     try {
    //         const contentVersionId = await uploadPhotoIdFile({ leadId: this.recordId });

    //         if (contentVersionId) {
                
    //             // V2 - Delaying before setting the image URL, since a broken image can be generated if the wait time is too short
    //             this.showToast('Success', 'Photo ID uploaded. Image loading shortly...', 'info');
    //             console.log('Upload success, ContentVersionId:', contentVersionId, ' - waiting to display image.');

    //             await new Promise(resolve => setTimeout(resolve, IMAGE_DISPLAY_DELAY_MS)); // Delay of 3 seconds

    //             this.directImageUrl = `/sfc/servlet.shepherd/version/renditionDownload?rendition=THUMB720BY480&versionId=${contentVersionId}`;
    //             //this.directImageUrl = `/sfc/servlet.shepherd/version/download/${contentVersionId}`;
    //             //this.directImageUrl = `/sfc/servlet.shepherd/version/renditionDownload?rendition=PDF&versionId=${contentVersionId}`;
                

    //             this.alreadyHasPhotoIdFile = true; //To prevent re uploads
    //             console.log('Image URL set:', this.directImageUrl);

    //             this.dispatchEvent(new RefreshEvent());
    //             console.log('RefreshEvent dispatched.');


    //         } else {
    //             this.showToast('Error', 'Upload failed: No ContentVersion ID returned by Apex.', 'error');
    //         }

    //     } catch (err) {
    //         this.error = err.body ? err.body.message : err.message;
    //         this.showToast('Error', 'Error during upload: ' + this.error, 'error');
    //         console.error('Upload Error:', JSON.stringify(err));
    //     } finally {
    //         this.isProcessing = false; // Always re-enabling the button in this case
    //     }
    // }
    async handleUploadClick() {
    if (!this.hasPhotoIdUrl) {
        this.showToast('Warning', 'No Photo ID URL found.', 'warning');
        return;
    }

    this.isProcessing = true;

    try {
        const imageUrl = getFieldValue(this.leadRecord.data, PHOTO_ID_URL_FIELD);

        this.showToast('Info', 'Downloading & compressing image...', 'info');

        // NEW – compress image in LWC
        const contentVersionId = await this.compressAndUpload(imageUrl);

        this.showToast('Success', 'Compressed Photo uploaded!', 'success');

        // Display image after upload
        await new Promise(resolve => setTimeout(resolve, 1500));
        this.directImageUrl =
            `/sfc/servlet.shepherd/version/renditionDownload?rendition=THUMB720BY480&versionId=${contentVersionId}`;
        
        this.alreadyHasPhotoIdFile = true;
        this.dispatchEvent(new RefreshEvent());

    } catch (err) {
        this.error = err.body?.message || err.message;
        this.showToast('Error', this.error, 'error');
    } finally {
        this.isProcessing = false;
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