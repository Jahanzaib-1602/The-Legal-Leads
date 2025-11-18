import { LightningElement, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import getListViews from '@salesforce/apex/DownloadListDataController.getListViews';
import getRecords from '@salesforce/apex/DownloadListDataController.getRecords';
import getListViewFields from '@salesforce/apex/DownloadListDataController.getListViewFields';
// import { executeQuery } from 'lightning/analyticsWaveApi';
import getSessionId from '@salesforce/apex/DownloadListDataController.getSessionId';

export default class Download_list_lwc extends LightningElement {
    @track listViewOptions = [];
    @track selectedListView = '';
    @track isLoading = false;
    @track isDownloadDisabled = true;
    allRecords = [];
    limitSize = 50;
    offset = 0;
    objectName = '';
    @wire(CurrentPageReference)
    currentPageReference;

    sessionId;

    @wire(getSessionId)
    wiredSessionId({ error, data }) {
        if (data) {
            this.sessionId = data;
        } else if (error) {
            console.error('Error fetching session ID:', error);
        }
    }

    get baseUrl() {
        // Extract the base URL from the current page reference
        const url = new URL(window.location.href);
        return `${url.protocol}//${url.hostname}`;
    }

    @wire(getListViews)
    wiredListViews({ error, data }) {
        if (data) {
            this.listViewOptions = data.map(lv => ({
                label: `${lv.name} (${lv.sObjectType})`,
                value: `${lv.id}|${lv.sObjectType}`
            }));
        } else if (error) {
            console.error('Error fetching list views: ', error);
        }
    }

    handleListViewChange(event) {
        // const [listViewId, objectName] = event.detail.value.split('|');
        const [listViewId, objectName] = event.target.value.split('|');
        this.selectedListView = listViewId;
        this.objectName = objectName;
        this.isDownloadDisabled = false;

    }

    downloadRecords() {
        this.isLoading = true;
        this.allRecords = [];
        this.offset = 0;
        this.fetchRecords();
    }

    fetchRecords() {
        // getRecords({
        //     objectName: this.objectName,
        //     listViewId: this.selectedListView,
        //     limitSize: this.limitSize,
        //     offset: this.offset
        // })
        //     .then(result => {
        //         this.allRecords = this.allRecords.concat(result);
        //         if (result.length === this.limitSize) {
        //             this.offset += this.limitSize;
        //             this.fetchRecords(); // Fetch next batch
        //         } else {
        //             this.isLoading = false;
        //             this.exportToCSV();
        //         }
        //     })
        //     .catch(error => {
        //         this.isLoading = false;
        //         console.error('Error fetching records: ', error);
        //     });

        getListViewFields({
            id: this.selectedListView,
            objectName: this.objectName
            })
            .then(result => {
                console.log('Fields: ', result);
                setTimeout(() => {
                    // this.isLoading = false;
                    // this.exportToCSV();
                    console.log('Timeout');
                    console.log('Session ID: ', this.sessionId);
                    getRecords({
                        id: result
                    })
                    .then(result1 => {
                        console.log('Records: ', result1);
                        this.allRecords = this.allRecords.concat(result1);
                        this.isLoading = false;
                        this.exportToCSV();
                    })
                    .catch(error => {
                        this.isLoading = false;
                        console.error('Error fetching records: ', error);
                    });
                }, 10000);
            })
            .catch(error => {
                this.isLoading = false;
                console.error('Error fetching fields: ', error);
            });

        // setTimeout(() => {
        //     // this.isLoading = false;
        //     // this.exportToCSV();
        //     console.log('Timeout');
        //     getRecords({
        //         query: 'test'
        //     })
        //     .then(result => {
        //         console.log('Records: ', result);
        //         this.allRecords = this.allRecords.concat(result);
        //         this.isLoading = false;
        //         this.exportToCSV();
        //     })
        //     .catch(error => {
        //         this.isLoading = false;
        //         console.error('Error fetching records: ', error);
        //     });
        // }, 6000);

        // getRecords({
        //     query: 'test'
        // })
        // .then(result => {
        //     console.log('Records: ', result);
        //     this.allRecords = this.allRecords.concat(result);
        //     this.isLoading = false;
        //     this.exportToCSV();
        // })
        // .catch(error => {
        //     this.isLoading = false;
        //     console.error('Error fetching records: ', error);
        // });

    }

    exportToCSV() {
        const rows = this.allRecords;
        if (rows.length === 0) {
            return;
        }
        const csvContent = this.convertToCSV(rows);
        const link = document.createElement('a');
        link.href = 'data:text/csv;charset=utf-8,' + encodeURI(csvContent);
        link.target = '_blank';
        link.download = 'records.csv';
        link.click();
    }

    convertToCSV(records) {
        const headers = Object.keys(records[0]);
        const csvRows = records.map(record => {
            return headers.map(header => {
                const val = record[header] === undefined ? '' : record[header];
                return `"${val}"`;
            }).join(',');
        });
        csvRows.unshift(headers.join(','));
        return csvRows.join('\n');
    }
}