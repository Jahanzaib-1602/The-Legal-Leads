import { LightningElement, api, track } from 'lwc';
import getClientsAndLeads from '@salesforce/apex/RelatedIPLeadsAndClientsHandler.getClientsAndLeads';

const COLUMNS = [
    //{ label: 'Name', fieldName: 'link', type: 'url', typeAttributes: { label: { fieldName: 'name' }, tooltip: 'Go to detail page', target: '_blank' } },
    { label: 'Prospect', fieldName: 'link', type: 'url', typeAttributes: { label: { fieldName: 'name' },tooltip: 'Go to detail page', target: '_blank' } },
    { label: 'Campaign Type', fieldName: 'campaignType', type: 'text' },
    { label: 'Vendor', fieldName: 'vendor', type: 'text' }
];

export default class RelatedIPClientsAndLeads extends LightningElement {
    @api recordId;
    @api objectApiName;
    @track responseList = [];
    @track clientsAndLeads = [];
    @track columns = COLUMNS;
    @track error;
    @track show = false;
    @track hide = false;

    handleRowAction(event) {
        const recordId = event.detail.row.id;
        const navEvt = new CustomEvent('navigate', { detail: { recordId } });
        this.dispatchEvent(navEvt);
    }

    showMore() {
        this.clientsAndLeads = [...this.responseList];
        this.show = false;
        this.hide = true;
    }

    showLess() {
        this.clientsAndLeads = (this.clientsAndLeads.length <= 3) ? [...this.responseList] : [...this.responseList].splice(0, 3);
        this.show = true;
        this.hide = false;
    }

    connectedCallback() {
        console.log(this.recordId);

        getClientsAndLeads({ recordId: this.recordId, objectType: this.objectApiName }).then(response => {
            if (response) {
                console.log(response);
                this.responseList = response;
                if (this.responseList.length > 3) this.show = true;
                this.clientsAndLeads = [...this.responseList].splice(0, 3);
                //this.clientsAndLeads = response;
            }
        })
            .catch(error => {
                console.log('error');
                // this.showErrorToast();
            })
    }
}