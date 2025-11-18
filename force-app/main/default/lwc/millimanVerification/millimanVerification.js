import { LightningElement, api, track } from "lwc";
import createCaseViaApi from "@salesforce/apex/millimanForClientObject.createCaseViaApi";
import getCaseStatus from "@salesforce/apex/millimanForClientObject.getCaseStatus";
import getOrderTrackingId from "@salesforce/apex/millimanForClientObject.getOrderTrackingId";

import { getRecordNotifyChange } from "lightning/uiRecordApi";
import { ShowToastEvent } from "lightning/platformShowToastEvent";



export default class CaseApiHandler extends LightningElement {
  @api recordId;
  @track message;
  @track caseId;
  
  // Polling config
  pollingIntervalId = null;
  pollingAttempts = 0;
  maxPollingAttempts = 20;
  pollingDelay = 10000;
 

  
  // Computed property to control the button state
  get isCreateCaseDisabled() {
    return this.caseId;
  }

  connectedCallback() {
    this.loadTrackingId();
  }

  async loadTrackingId() {
    try {
      const existingId = await getOrderTrackingId({ clientId: this.recordId });
      this.caseId = existingId;
      if (existingId) {
        this.message = `Existing case ID found: ${existingId}`;
      }
    } catch (error) {
      this.message = `Error loading case ID: ${error.body?.message || error.message}`;
    }
  }

  // Control "Check Result" button availability
  get isCheckDisabled() {
    return !this.caseId;
  }

  // Called when "Create Case" button is clicked
  async handleCreateCase() {
    this.message = "Authenticating and creating case...";
    try {
      const result = await createCaseViaApi({ recordId: this.recordId });
      this.caseId = result;
      this.message = `Case created in IRIX system. ID: ${result}`;

      // Start polling for status
      this.startPollingStatus();
    } catch (error) {
      this.message = `Error: ${error.body ? error.body.message : error.message}`;
    }
  }

  // Called when "Check Result" button is manually clicked
  async handleCheckResult() {
    if (!this.caseId) {
      this.message = "No case ID found. Please create a case first.";
      return;
    }

    await this.fetchCaseStatus();
  }

  // Central polling function for the Get Case Status endpoint
  startPollingStatus() {
    this.pollingAttempts = 0;

    // Clearing any existing polling interval to prevent multiple timers from running
    if (this.pollingIntervalId) {
        clearTimeout(this.pollingIntervalId);
        this.pollingIntervalId = null; // Resetting the ID
    }
    
    const poll = async () => {
        this.pollingAttempts += 1;
        console.log(`Polling attempt ${this.pollingAttempts}`);
        
        try {
            const result = await getCaseStatus({ orderTrackingId: this.caseId, leadId: this.recordId });
            this.message = `Case Status: ${result}`;
            
            // Check for a final status using keywords
            if (result.includes('Match') || result.includes('No Match')) {
                this.message += " (Polling complete)";
                // Log that polling has stopped due to a final result
                console.log(`Polling stopped: Final result found for Case ID ${this.caseId}.`);

                this.refreshRecordAndNotify('Success', `Result available in Status Log`, 'success');
                
                if (this.pollingIntervalId) {
                    clearTimeout(this.pollingIntervalId);
                    this.pollingIntervalId = null;
                }
                return;
            }
            
            // Check if max polling attempts have been reached
            if (this.pollingAttempts >= this.maxPollingAttempts) {
                this.message += " (Max polling attempts reached)";
                // Log that polling has stopped due to max attempts
                console.log(`Polling stopped: Max attempts reached for Case ID ${this.caseId}.`);

                this.refreshRecordAndNotify('Warning', 'Polling timed out. Refreshing data.', 'warning');

                if (this.pollingIntervalId) {
                    clearTimeout(this.pollingIntervalId);
                    this.pollingIntervalId = null;
                }
                return;
            }
            
            // Continue polling for the next attempt
            this.pollingIntervalId = setTimeout(poll, this.pollingDelay);
        } catch (error) {
            this.message = `Polling error: ${error.body ? error.body.message : error.message}`;
            // Log that polling has stopped due to an error
            console.error(`Polling stopped: An error occurred for Case ID ${this.caseId}. Error: ${error.body?.message || error.message}`);

            if (this.pollingIntervalId) {
                clearTimeout(this.pollingIntervalId);
                this.pollingIntervalId = null;
            }
        }
    };

    poll();
}

  // Manual fetch logic reused by button
  async fetchCaseStatus() {
    this.message = "Fetching case status...";
    try {
      const result = await getCaseStatus({ orderTrackingId: this.caseId, leadId: this.recordId });
      this.message = `Case Status & Description : ${result}`;
      //this.refreshRecordAndNotify('Status Refreshed', `The latest result is: ${result}`, 'info');
      this.refreshRecordAndNotify('Status Refreshed', `Check Status Log for Latest Result`, 'info');
    } catch (error) {
      this.message = `Error: ${error.body ? error.body.message : error.message}`;
    }
  }


  /**
   * Check and Notification via Salesforce Toast
   *
   * @param {String} title - Title of the toast notification
   * @param {String} message - Message to display in the toast
   * @param {String} variant - Variant of the toast (e.g., 'success', 'error', 'info')
   *
   * @returns {void} - No return value, but shows a toast notification and refreshes the record
   */
  refreshRecordAndNotify(title, message, variant) {
    getRecordNotifyChange([{ recordId: this.recordId }]);

    this.dispatchEvent(
      new ShowToastEvent({
        title: title,
        message: message,
        variant: variant,
        duration: 10000 // 10 seconds
      })
    );
  }


get messageStyle() {
  if (!this.message) return 'background-color: #eef4ff;'; // default

  const lowerMessage = this.message.toLowerCase();

  if (lowerMessage.includes("match") && !lowerMessage.includes("partial")) {
    return 'background-color: #90EE90; color: #000000ff;'; // green for Match
  } else if (lowerMessage.includes("partial match")) {
    return 'background-color: #fff176; color: #000000ff;'; // yellow for Partial Match
  } else if (lowerMessage.includes("no match")) {
    return 'background-color: #545454;'; // gray for No Match
  } else {
    return 'background-color: #545454;'; // default fallback
  }
}


}