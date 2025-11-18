import { LightningElement, api, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecordNotifyChange, getRecord, getFieldValue } from 'lightning/uiRecordApi';
import { refreshApex } from '@salesforce/apex';
import LightningConfirm from 'lightning/confirm';

// Imports for User Profile
import USER_ID from '@salesforce/user/Id';
import PROFILE_NAME_FIELD from '@salesforce/schema/User.Profile.Name';

import fetchBackgroundReport from '@salesforce/apex/GenerateReportService.fetchBackgroundReport';
import fetchMedicalReport from '@salesforce/apex/GenerateReportService.fetchMedicalReport';
import hasReport from '@salesforce/apex/GenerateReportService.hasReport';
import sendLatestReport from '@salesforce/apex/ManualReportSender.sendLatestReport';

export default class GenerateReportService extends LightningElement {
    @api recordId; 
    @track isLoading = false;
    @track backgroundExists = false;
    @track medicalExists = false;
    @track wiredBackgroundResult;
    @track wiredMedicalResult;

    // Property to hold the user's profile data
    userProfile;


    // Wire service to get the current user's profile name
    @wire(getRecord, { recordId: USER_ID, fields: [PROFILE_NAME_FIELD] })
    wiredUser({ error, data }) {
        if (data) {
            this.userProfile = data;
        } else if (error) {
            console.error('Error fetching user profile:', error);
            this.showToast('Error', 'Could not retrieve user profile information.', 'error');
        }
    }

    // Getter to control the visibility of the "Send" buttons
    get showSendButtons() {
        if (this.userProfile) {
            const profileName = getFieldValue(this.userProfile, PROFILE_NAME_FIELD);
            return profileName && profileName !== 'Sales';
        }
        return false; // By default, hide if profile data is not yet available
    }



    @wire(hasReport, { clientId: '$recordId', reportType: 'Background' })
    wiredBackground(result) {
        this.wiredBackgroundResult = result;
        if (result.data !== undefined) {
            this.backgroundExists = result.data;
        } else if (result.error) {
            console.error('Error checking for background report:', result.error);
        }
    }

    @wire(hasReport, { clientId: '$recordId', reportType: 'Medical' })
    wiredMedical(result) {
        this.wiredMedicalResult = result;
        if (result.data !== undefined) {
            this.medicalExists = result.data;
        } else if (result.error) {
            console.error('Error checking for medical report:', result.error);
        }
    }

    // Getters for the "Get" buttons
    get isBackgroundDisabled() {
        return this.isLoading || this.backgroundExists;
    }

    get isMedicalDisabled() {
        return this.isLoading || this.medicalExists;
    }

    // The "Send" button should be disabled if a report does NOT exist.
    get isSendBackgroundDisabled() {
        return this.isLoading || !this.backgroundExists;
    }

    get isSendMedicalDisabled() {
        return this.isLoading || !this.medicalExists;
    }


    get backgroundLabel() {
        return this.backgroundExists ? 'Background Report Attached' : 'Get Background Report';
    }

    get medicalLabel() {
        return this.medicalExists ? 'Medical Report Attached' : 'Get Medical Report';
    }

    async handleBackground() {
        this.isLoading = true;
        try {
            await fetchBackgroundReport({ clientId: this.recordId });
            this.showToast('Success', 'Background Report attached to Client record.', 'success');
            await refreshApex(this.wiredBackgroundResult);
            getRecordNotifyChange([{recordId: this.recordId}]);
        } catch (error) {
            this.showToast('Error', error.body ? error.body.message : error.message, 'error');
        } finally {
            this.isLoading = false;
        }
    }

    async handleMedical() {
        this.isLoading = true;
        try {
            await fetchMedicalReport({ clientId: this.recordId });
            this.showToast('Success', 'Medical Report attached to Client record.', 'success');
            await refreshApex(this.wiredMedicalResult);
            getRecordNotifyChange([{recordId: this.recordId}]);
        } catch (error) {
            this.showToast('Error', error.body ? error.body.message : error.message, 'error');
        } finally {
            this.isLoading = false;
        }
    }

    async handleSendBackground() {
        await this.sendReport('Background', 'Background Report');
    }

    async handleSendMedical() {
        await this.sendReport('Medical', 'Medical Report');
    }

    async sendReport(reportType, reportLabel) {
        const confirmed = await LightningConfirm.open({
            message: `This will find the latest ${reportLabel} and submit a request to send it to Broughton Partners. Are you sure?`,
            variant: 'header',
            label: `Confirm Send ${reportLabel}`,
        });

        if (confirmed) {
            this.isLoading = true;
            sendLatestReport({ recordId: this.recordId, reportType: reportType })
                .then(() => {
                    this.showToast('Success', `Request to send ${reportLabel} has been submitted.`, 'success');
                })
                .catch(error => {
                    this.showToast('Error Sending Report', error.body.message, 'error');
                })
                .finally(() => {
                    this.isLoading = false;
                });
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}
// import { LightningElement, api, track, wire } from 'lwc';
// import fetchBackgroundReport from '@salesforce/apex/GenerateReportService.fetchBackgroundReport';
// import fetchMedicalReport from '@salesforce/apex/GenerateReportService.fetchMedicalReport';
// import hasReport from '@salesforce/apex/GenerateReportService.hasReport';
// import { ShowToastEvent } from 'lightning/platformShowToastEvent';
// import { getRecordNotifyChange } from 'lightning/uiRecordApi';
// import { refreshApex } from '@salesforce/apex';


// export default class GenerateReportService extends LightningElement {
//     @api recordId; 
//     @track message;
//     @track isLoading = false;

//     @track backgroundExists = false;
//     @track medicalExists = false;

//     @track wiredBackgroundResult;
//     @track wiredMedicalResult;

//     @wire(hasReport, { clientId: '$recordId', reportType: 'Background' })
//     wiredBackground(result) {
//         this.wiredBackgroundResult = result;
//         if (result.data !== undefined) {
//             this.backgroundExists = result.data;
//         }
//         if (result.error) {
//             console.error(result.error);
//         }
//     }

//     @wire(hasReport, { clientId: '$recordId', reportType: 'Medical' })
//     wiredMedical(result) {
//         this.wiredMedicalResult = result;
//         if (result.data !== undefined) {
//             this.medicalExists = result.data;
//         }
//         if (result.error) {
//             console.error(result.error);
//         }
//     }

//     get isBackgroundDisabled() {
//     return this.isLoading || this.backgroundExists;
//     }

//     get isMedicalDisabled() {
//         return this.isLoading || this.medicalExists;
//     }

//     get backgroundLabel() {
//     return this.backgroundExists ? 'Background Report Attached' : 'Get Background Report';
//     }

//     get medicalLabel() {
//         return this.medicalExists ? 'Medical Report Attached' : 'Get Medical Report';
//     }


//     async handleBackground() {
//         this.isLoading = true;
//         try {
//             const fileId = await fetchBackgroundReport({ clientId: this.recordId });
//             this.showToast('Success', 'Background Report attached to Client record.', 'success');
//             this.message = 'Background Report attached successfully (File Id: ' + fileId + ')';
//             this.backgroundExists = true; // disable button after attaching
//             getRecordNotifyChange([{recordId: this.recordId}]);
//             await refreshApex(this.wiredBackgroundResult);
//         } catch (error) {
//             this.showToast('Error', error.body ? error.body.message : error.message, 'error');
//         } finally {
//             this.isLoading = false;
//         }
//     }

//     async handleMedical() {
//         this.isLoading = true;
//         try {
//             const fileId = await fetchMedicalReport({ clientId: this.recordId });
//             this.showToast('Success', 'Medical Report attached to Client record.', 'success');
//             this.message = 'Medical Report attached successfully (File Id: ' + fileId + ')';
//             this.medicalExists = true; // disable button after attaching
//             getRecordNotifyChange([{recordId: this.recordId}]);
//             await refreshApex(this.wiredMedicalResult);
//         } catch (error) {
//             this.showToast('Error', error.body ? error.body.message : error.message, 'error');
//         } finally {
//             this.isLoading = false;
//         }
//     }

//     showToast(title, message, variant) {
//         this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
//     }
// }