// import { LightningElement, track, wire, api  } from 'lwc';
// import report from '@salesforce/apex/Add_Remove_in_Five9List.report';
// import getListNames from '@salesforce/apex/Add_Remove_in_Five9List.getListNames';
// import getFive9ListName from '@salesforce/apex/Add_Remove_in_Five9List.getFive9ListName';
// import removeFive9Leads from '@salesforce/apex/Add_Remove_in_Five9List.removeFive9Leads';
// export default class Five9_test_lwc extends LightningElement {
//     @track value = '';
//     @track removeValue = '';
//     @track label = '';
//     @track removeLabel = '';
//     @track optionsList = [];
//     @track removeOptionsList = [];
//     @track selectedRadio = '';
//     @track showModal = false;

//     get options() {
//         return this.optionsList;
//     }

//     get removeOptions() {
//         return this.removeOptionsList;
//     }

//     handleChange1(event) {
//         this.value = event.detail.value;
//         this.value = event.target.value;
//         const selectedOption = this.options.find(option => option.value === this.value);
//         // alert('Value: ' + this.value);
//         if (selectedOption) {
//             this.label = selectedOption.label; 
//         }
//     }

//     handleRemoveChange(event) {
//         this.removeValue = event.detail.value;
//         this.removeValue = event.target.value;
//         const selectedOption = this.removeOptions.find(option => option.value === this.removeValue);
//         // alert('Remove Value: ' + this.removeValue);
//         if (selectedOption) {
//             this.removeLabel = selectedOption.label; 
//         }
//     }

//     closeModal() {
//         // Close the modal
//         this.showModal = false;
//     }

//     @api recordId;
//     @api invoke(){
//         console.log('invoke', this.recordId, window.location.href);
//     }
    
//     @track url = '';
//     handleUrlChange(event) {
//         this.url = event.target.value;
//         this.value = event.target.value;
//         const selectedOption = this.options.find(option => option.value === this.value);
//         if (selectedOption) {
//             this.label = selectedOption.label; // Set selected option label
//         }
//     }

//     handleSubmit() {
//         // Call the Apex class method with the URL parameter
//         report({ urlp: this.value, listName: this.label})
//             .then(result => {
//                 // Optionally, handle successful response
//                 console.log('URL submitted successfully');
//             })
//             .catch(error => {
//                 // Optionally, handle errors
//                 console.error(error);
//             });
        
//         this.showModal = true;

//     }

//     handleSubmit1() {
//         // Call the Apex class method with the URL parameter
//         // alert('Remove Value: ' + this.removeValue);
//         removeFive9Leads({ five9ListId: this.removeValue })
//             .then(result => {
//                 // Optionally, handle successful response
//                 console.log('URL submitted successfully');
//             })
//             .catch(error => {
//                 // Optionally, handle errors
//                 console.error(error);
//             });
        
//         this.showModal = true;
//     }

//     async connectedCallback() {
//         getListNames()
//             .then(result => {
//                 let arr = [];
//                 result.forEach(element => {
//                     arr.push({label: element.Name, value: element.Id});
//                 });
//                 this.optionsList = arr;
//             })
//             .catch(error => {
//                 console.error(error);
//             });
        
//             getFive9ListName()
//             .then(result => {
//                 let arr = [];
//                 result.forEach(element => {
//                     arr.push({label: element.Name, value: element.Id});
//                 });
//                 this.removeOptionsList = arr;
//             })
//             .catch(error => {
//                 console.error(error);
//             });
//         var result = report('test');
//         //this.Travel();
//     }
// }



import { LightningElement, track, wire, api } from 'lwc';
import report from '@salesforce/apex/Add_Remove_in_Five9List.report';
import getListNames from '@salesforce/apex/Add_Remove_in_Five9List.getListNames';
import getFive9ListName from '@salesforce/apex/Add_Remove_in_Five9List.getFive9ListName';
import removeFive9Leads from '@salesforce/apex/Add_Remove_in_Five9List.removeFive9Leads';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class Five9_test_lwc extends LightningElement {
    @track value = '';
    @track five9Value = '';
    @track five9Label = '';
    @track removeValue = '';
    @track optionsList = [];
    @track five9OptionsList = [];
    @track removeOptionsList = [];
    @track showModal = false;

    get options() {
        return this.optionsList;
    }

    get five9Options() {
        return this.five9OptionsList;
    }

    get removeOptions() {
        return this.removeOptionsList;
    }

    handleChange1(event) {
        this.value = event.detail.value;
        const selectedOption = this.options.find(option => option.value === this.value);
        if (selectedOption) {
            // Set the label if needed
        }
    }

    handleFive9Change(event) {
        this.five9Value = event.detail.value;
        const selectedOption = this.five9Options.find(option => option.value === this.five9Value);
        if (selectedOption) {
            this.five9Label = selectedOption.label;
        }
    }

    handleRemoveChange(event) {
        this.removeValue = event.detail.value;
        const selectedOption = this.removeOptions.find(option => option.value === this.removeValue);
        if (selectedOption) {
            // Set the label if needed
        }
    }

    closeModal() {
        this.showModal = false;
    }

    @api recordId;
    @api invoke() {
        console.log('invoke', this.recordId, window.location.href);
    }

    async connectedCallback() {
        try {
            const sfListResult = await getListNames();
            const five9ListResult = await getFive9ListName();

            this.optionsList = sfListResult.map(element => ({ label: element.Name, value: element.Id }));
            this.five9OptionsList = five9ListResult.map(element => ({ label: element.Name, value: element.Id }));
            this.removeOptionsList = five9ListResult.map(element => ({ label: element.Name, value: element.Id }));
        } catch (error) {
            console.error(error);
        }
    }

    handleSubmit() {
        console.log('URL: ', this.value);
        console.log('List Name: ', this.five9Label);
        report({ urlp: this.value, listName: this.five9Label })
            .then(result => {
                console.log('URL submitted successfully');
            })
            .catch(error => {
                console.error(error);
            });

        this.showModal = true;
    }

    handleSubmit1() {
        removeFive9Leads({ five9ListId: this.removeValue })
            .then(result => {
                this.showNotification('Success', 'Request submitted successfully', 'success');
            })
            .catch(error => {
                this.showNotification('Error', error.body.message, 'error');
            });

        this.showModal = true;
    }

    showNotification(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(evt);
    }
}