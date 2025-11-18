// import { LightningElement, track, api } from 'lwc';
// import getObjectFields from '@salesforce/apex/DeletedRecordsController.getObjectFields';
// import getDeletedRecords from '@salesforce/apex/DeletedRecordsController.getDeletedRecords';
// import { ShowToastEvent } from 'lightning/platformShowToastEvent';

// const PAGE_SIZE = 10;  // Number of records per page

// export default class DeletedRecords extends LightningElement {
//     @track selectedObject = 'Lead';
//     @track selectedFields = [];
//     @track searchTerm = '';
//     @track fieldOptions = [];
//     @track records = [];
//     @track paginatedRecords = [];
//     @track error;
//     @track currentPage = 1;
//     @track totalPages = 0;

//     columnWidths = {};  // Track custom column widths

//     objectOptions = [
//         { label: 'Lead', value: 'Lead' },
//         { label: 'Client', value: 'Client__c' },
//         // Add more objects if needed
//     ];

//     handleObjectChange(event) {
//         this.selectedObject = event.detail.value;
//         this.fetchFields();
//     }

//     fetchFields() {
//         getObjectFields({ objectType: this.selectedObject })
//             .then(result => {
//                 this.fieldOptions = result.map(field => {
//                     return { label: field, value: field };
//                 });
//             })
//             .catch(error => {
//                 this.showToast('Error', error.body.message, 'error');
//             });
//     }

//     handleFieldChange(event) {
//         this.selectedFields = event.detail.value;
//     }

//     handleSearchChange(event) {
//         this.searchTerm = event.target.value;
//     }

//     handleSearch() {
//         if (this.selectedFields.length === 0) {
//             this.showToast('Error', 'Please select at least one field', 'error');
//             return;
//         }

//         getDeletedRecords({
//             objectType: this.selectedObject,
//             selectedFields: this.selectedFields,
//             searchTerm: this.searchTerm
//         })
//         .then(result => {
//             this.records = result;
//             this.totalPages = Math.ceil(this.records.length / PAGE_SIZE);
//             this.paginateRecords();
//             this.error = undefined;
//         })
//         .catch(error => {
//             this.error = error;
//             this.records = [];
//         });
//     }

//     paginateRecords() {
//         const startIndex = (this.currentPage - 1) * PAGE_SIZE;
//         const endIndex = startIndex + PAGE_SIZE;
//         this.paginatedRecords = this.records.slice(startIndex, endIndex);
//     }

//     handleNextPage() {
//         if (this.currentPage < this.totalPages) {
//             this.currentPage += 1;
//             this.paginateRecords();
//         }
//     }

//     handlePreviousPage() {
//         if (this.currentPage > 1) {
//             this.currentPage -= 1;
//             this.paginateRecords();
//         }
//     }

//     get columns() {
//         return this.selectedFields.map(field => ({
//             label: field.charAt(0).toUpperCase() + field.slice(1),
//             fieldName: field,
//             cellAttributes: {
//                 alignment: 'left',
//                 class: 'custom-column',
//                 style: `width: ${this.columnWidths[field] || '200px'};`
//             }
//         }));
//     }

//     get isFieldSelectionDisabled() {
//         return this.fieldOptions.length === 0;
//     }

//     get isPreviousDisabled() {
//         return this.currentPage <= 1;
//     }

//     get isNextDisabled() {
//         return this.currentPage >= this.totalPages;
//     }

//     handleColumnResize(event) {
//         const { fieldName, newWidth } = event.detail;
//         this.columnWidths[fieldName] = newWidth;
//     }

//     handleRowAction(event) {
//         const actionName = event.detail.action.name;
//         const row = event.detail.row;

//         if (actionName === 'restore') {
//             this.handleRestoreRecord({ detail: { recordId: row.Id } });
//         }
//     }

//     showToast(title, message, variant) {
//         const event = new ShowToastEvent({
//             title: title,
//             message: message,
//             variant: variant,
//         });
//         this.dispatchEvent(event);
//     }
// }


import { LightningElement, track } from 'lwc';
import getObjectFields from '@salesforce/apex/DeletedRecordsController.getObjectFields';
import getDeletedRecords from '@salesforce/apex/DeletedRecordsController.getDeletedRecords';
import restoreRecord from '@salesforce/apex/DeletedRecordsController.restoreRecord';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const PAGE_SIZE = 20;  // Number of records per page

export default class DeletedRecords extends LightningElement {
    @track selectedObject = 'Lead';
    @track selectedFields = ['id'];
    @track searchTerm = '';
    @track fieldOptions = [];
    @track records = [];
    @track paginatedRecords = [];
    @track error;
    @track currentPage = 1;
    @track totalPages = 0;

    // constructor() {
    //     super();
    //     this.selectedFields = ['Id'];  // Always include 'Id' by default
    // }

    columnWidths = {};  // Track custom column widths

    objectOptions = [
        { label: 'Lead', value: 'Lead' },
        { label: 'Client', value: 'Client__c' },
        {
            label: 'Case',
            value: 'Case'
        }
        // Add more objects if needed
    ];

    handleObjectChange(event) {
        this.selectedObject = event.detail.value;
        this.fetchFields();
    }

    fetchFields() {
        getObjectFields({ objectType: this.selectedObject })
            .then(result => {
                this.fieldOptions = result.map(field => {
                    return { label: field, value: field };
                });
            })
            .catch(error => {
                this.showToast('Error', error.body.message, 'error');
            });
    }

    handleFieldChange(event) {
        const selected = event.detail.value;

        // Ensure 'Id' is always included
        if (!selected.includes('id')) {
            selected.push('id');
        }
        this.selectedFields = event.detail.value;
    }

    handleSearchChange(event) {
        this.searchTerm = event.target.value;
    }

    handleSearch() {
        if (this.selectedFields.length === 0) {
            this.showToast('Error', 'Please select at least one field', 'error');
            return;
        }

        getDeletedRecords({
            objectType: this.selectedObject,
            selectedFields: this.selectedFields,
            searchTerm: this.searchTerm
        })
        .then(result => {
            this.records = result;
            this.totalPages = Math.ceil(this.records.length / PAGE_SIZE);
            this.paginateRecords();
            this.error = undefined;
        })
        .catch(error => {
            this.error = error;
            this.records = [];
        });
    }

    paginateRecords() {
        const startIndex = (this.currentPage - 1) * PAGE_SIZE;
        const endIndex = startIndex + PAGE_SIZE;
        this.paginatedRecords = this.records.slice(startIndex, endIndex);
    }

    handleNextPage() {
        if (this.currentPage < this.totalPages) {
            this.currentPage += 1;
            this.paginateRecords();
        }
    }

    handlePreviousPage() {
        if (this.currentPage > 1) {
            this.currentPage -= 1;
            this.paginateRecords();
        }
    }

    handleRestoreRecord(event) {
        const recordId = event.recordId  // Assuming you pass recordId in the event
        console.log('recordId: ', recordId);
        restoreRecord({ recordId: recordId, objectType: this.selectedObject })
            .then(() => {
                this.showToast('Success', 'Record restored successfully', 'success');
                this.handleSearch();  // Refresh the records list
            })
            .catch(error => {
                this.showToast('Error', 'Error restoring record: ' + error.body.message, 'error');
            });
    }

    get columns() {
        return this.selectedFields.map(field => ({
            label: field.charAt(0).toUpperCase() + field.slice(1),
            fieldName: field,
            sortable: true,
            cellAttributes: {
                alignment: 'left',
                class: 'custom-column',
                style: `width: ${this.columnWidths[field] || '200px'};`
            }
        })).concat([
            {
                type: 'button',
                typeAttributes: {
                    label: 'Restore',
                    name: 'restore',
                    variant: 'neutral',
                    iconName: 'utility:refresh'
                }
            }
        ]);
    }

    get isFieldSelectionDisabled() {
        return this.fieldOptions.length === 0;
    }

    get isPreviousDisabled() {
        return this.currentPage <= 1;
    }

    get isNextDisabled() {
        return this.currentPage >= this.totalPages;
    }

    handleColumnResize(event) {
        const { fieldName, newWidth } = event.detail;
        this.columnWidths[fieldName] = newWidth;
    }

    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;
        console.log('actionName: ', actionName);
        console.log('row: ', row.id);
        if (actionName === 'restore') {
            this.handleRestoreRecord({recordId: row.id });
        }
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(event);
    }
}