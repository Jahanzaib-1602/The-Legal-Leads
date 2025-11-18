import { LightningElement, api, track, wire } from 'lwc';
import { subscribe, unsubscribe} from 'lightning/empApi';
import getListOfTrackingChanges from '@salesforce/apex/RelatedChangesTrackerController.getListOfTrackingChanges';

const COLUMNS = [

    { label: 'Client', fieldName: 'link', type: 'url', typeAttributes: { label: { fieldName: 'clientName' },tooltip: 'Go to detail page', target: '_blank' } },
    { label: 'Campaign Type', fieldName: 'campaignType', type: 'text' },
    { label: 'Firm', fieldName: 'firm', type: 'text' },
    { label: 'Retain Date', fieldName: 'retainDate', type: 'text' }
];

export default class RelatedTableClientWidget extends LightningElement {
    @api recordId;
    @track copyRecordId;
    @track responseList = [];
    @track clientsHistoricalTrack = [];
    @track columns = COLUMNS;
    @track error;
    @track show = false;
    @track hide = false;

    subscription = {};
    @api channelName = '/event/Client_Historical_Tracker__e';


    handleRowAction(event) {
        const recordId = event.detail.row.id;
        const navEvt = new CustomEvent('navigate', { detail: { recordId } });
        this.dispatchEvent(navEvt);
    }

    showMore() {
        this.clientsHistoricalTrack = [...this.responseList];
        this.show = false;
        this.hide = true;
    }

    showLess()
    {
        this.clientsHistoricalTrack = (this.clientsHistoricalTrack.length <= 4) ? [...this.responseList] : [...this.responseList].splice(0,4);
        this.show = true;
        this.hide = false;
    }

    connectedCallback()
    {
        
        this.copyRecordId = this.recordId;
        
        this.handlePlatformEvent();
        
        this.subscribeToPlatformEvent();

    }

    disconnectedCallback() {
        this.unsubscribeFromPlatformEvent();
    }
    

    subscribeToPlatformEvent() {
        subscribe(this.channelName, -1, this.handlePlatformEvent.bind(this)).then(response => {
            this.subscription = response;
        });
    }

    handlePlatformEvent() {


        this.responseList = [];
        this.clientsHistoricalTrack = [];
        getListOfTrackingChanges({recordId: this.recordId}).then(response => {
            if(response)
            {
                this.responseList = response;
                if(this.responseList.length>4){
                    this.show = true;
                    this.hide = false;
                    this.clientsHistoricalTrack = [...this.responseList].splice(0,4);

                }else{

                    this.clientsHistoricalTrack = this.responseList;
                }
            }
        })
        .catch(error => {  
            console.log('error');
        })

    }
    
    unsubscribeFromPlatformEvent() {
        unsubscribe(this.subscription);
        this.subscription = null;
    }
    
}