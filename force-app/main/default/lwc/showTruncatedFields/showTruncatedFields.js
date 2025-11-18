import { LightningElement, api, wire, track } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';

// Hardcoded field
const FIELDS = ['Prospect__c.Medical_Records_Description__c'];

export default class ShowTruncatedMedicalDescription extends LightningElement {
    @api recordId;
    @track isExpanded = false;
    fieldValue;

   @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
wiredRecord({ data, error }) {
    console.log('📥 Record fetched', data);
    if (data) {
        this.fieldValue = data.fields.Medical_Records_Description__c.value;
        console.log('🧪 Field value:', this.fieldValue);
    } else if (error) {
        console.error('❌ Error fetching record', error);
    }
}


    get descriptionClass() {
        return this.isExpanded ? 'full' : 'truncated';
    }

    get toggleLabel() {
        return this.isExpanded ? 'Show Less' : 'Show More';
    }

    toggleView() {
        this.isExpanded = !this.isExpanded;
    }
}