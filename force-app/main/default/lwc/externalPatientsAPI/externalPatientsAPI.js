import { LightningElement, api, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord, updateRecord, getFieldValue } from 'lightning/uiRecordApi';
import { refreshApex } from '@salesforce/apex';

import createPatient from '@salesforce/apex/ExternalPatientAPIService.createPatient';
import updatePatient from '@salesforce/apex/ExternalPatientAPIService.updatePatient';
import getPatientById from '@salesforce/apex/ExternalPatientAPIService.getPatientById';

import EXTERNAL_ID_FIELD from '@salesforce/schema/Lead.External_Patient_ID__c';
import ID_FIELD from '@salesforce/schema/Lead.Id';

export default class ExternalApiTester extends LightningElement {
    @api recordId;

    @track response = '';
    @track error = '';
    externalPatientId;
    wiredLeadResult;

    @wire(getRecord, { recordId: '$recordId', fields: [EXTERNAL_ID_FIELD] })
    wiredLead(result) {
        this.wiredLeadResult = result; // Assign the result to the property
        if (result.data) {
            this.externalPatientId = getFieldValue(result.data, EXTERNAL_ID_FIELD);
        } else if (result.error) {
            this.handleError(result.error);
        }
    }

    handleCreatePatient() {
        this.clearResponse();

        createPatient({ leadId: this.recordId })
            .then(() => {
                this.showToast('Success', 'Patient creation process has started. The External ID will populate shortly.', 'success');
                this.response = 'Patient creation initiated in the background. Refresh the page in a few seconds to see the External ID.';
            })
            .catch(error => {
                this.handleError(error);
            });
    }

    async handleUpdatePatient() {
        this.clearResponse();
        if (!this.externalPatientId) {
            this.showToast('Error', 'Cannot update. External Patient ID is missing on this Lead.', 'error');
            return;
        }
        try {
            this.response = await updatePatient({ 
                leadId: this.recordId,
                externalPatientId: this.externalPatientId 
            });
            this.showToast('Success', 'Update Patient API call was successful.', 'success');
        } catch (error) {
            this.handleError(error);
        }
    }

    async handleGetPatient() {
    this.clearResponse();

    if (!this.externalPatientId) {
        await refreshApex(this.wiredLeadResult);
    }

    if (this.externalPatientId) {
        await this.getPatientDetails();
    } else {
        this.showToast('Error', 'Cannot get details. External Patient ID is missing on this Lead.', 'error');
    }
    }

    async getPatientDetails() {
         try {
            this.response = await getPatientById({ patientId: this.externalPatientId });
            this.showToast('Success', 'Patient details retrieved.', 'success');
        } catch (error) {
            this.handleError(error);
        }
    }
    
    saveExternalId(newId) {
        const fields = {};
        fields[ID_FIELD.fieldApiName] = this.recordId;
        fields[EXTERNAL_ID_FIELD.fieldApiName] = newId;
        const recordInput = { fields };
        updateRecord(recordInput)
            .then(() => {
                console.log('External ID saved successfully.');
            })
            .catch(error => {
                this.showToast('Save Error', 'Could not save External ID back to the Lead record.', 'error');
                this.handleError(error);
            });
    }

    clearResponse() {
        this.response = ''; this.error = '';
    }

    handleError(error) {
        let message = 'Unknown error';
        if (error.body) { message = error.body.message; }
        else if (error.message) { message = error.message; }
        this.error = message;
        this.showToast('Error', message, 'error');
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}