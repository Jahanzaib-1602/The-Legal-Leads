import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecordNotifyChange } from 'lightning/uiRecordApi';
import sendProofRequest from '@salesforce/apex/MedicalProofRequestService.sendProofRequest';
import sendSmsRequest from '@salesforce/apex/MedicalProofRequestServiceViaSMS.sendSmsRequest';

export default class RequestMedicalProofButton extends LightningElement {
    @api recordId;

    @track isLoading = false;
    @track message;
    @track isSuccess = false;
    @track isError = false;
    disableButton = false;

    get isButtonDisabled() {
        return this.isLoading || this.disableButton;
    }

    async handleCombinedRequest() {
        this.isLoading = true;
        this.message = null;

        let emailSuccess = false;
        let smsSuccess = false;
        let errorMessages = [];

        try {
            // CRITICAL: Email MUST be called first (it checks and updates status)
            try {
                await sendProofRequest({ leadId: this.recordId });
                emailSuccess = true;
                console.log('Email sent successfully');
            } catch (emailError) {
                errorMessages.push('Email: ' + (emailError.body?.message || emailError.message));
                console.error('Email error:', emailError);
            }

            // Send SMS only if email succeeded (otherwise status wasn't updated)
            if (emailSuccess) {
                try {
                    const smsResult = await sendSmsRequest({ recordId: this.recordId });
                    smsSuccess = true;
                    console.log('SMS sent successfully:', smsResult);
                } catch (smsError) {
                    errorMessages.push('SMS: ' + (smsError.body?.message || smsError.message));
                    console.error('SMS error:', smsError);
                }
            }

            // Determine overall result
            if (emailSuccess && smsSuccess) {
                // Both succeeded
                this.isSuccess = true;
                this.isError = false;
                this.message = 'Email and SMS requests sent successfully.';
                
                getRecordNotifyChange([{ recordId: this.recordId }]);
                
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'Medical proof requests sent via Email and SMS.',
                        variant: 'success'
                    })
                );
            } else if (emailSuccess || smsSuccess) {
                // Partial success
                this.isSuccess = false;
                this.isError = true;
                const successMethods = [];
                if (emailSuccess) successMethods.push('Email');
                if (smsSuccess) successMethods.push('SMS');
                
                this.message = `${successMethods.join(' and ')} sent successfully. Failed: ${errorMessages.join('; ')}`;
                
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Partial Success',
                        message: this.message,
                        variant: 'warning'
                    })
                );
            } else {
                // Both failed
                this.isError = true;
                this.isSuccess = false;
                this.message = 'Failed to send requests. ' + errorMessages.join('; ');
                
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: this.message,
                        variant: 'error'
                    })
                );
            }

        } finally {
            this.isLoading = false;
        }
    }
}