import { LightningElement, api, track } from "lwc";
import triggerPlaidReminder from "@salesforce/apex/PlaidVerificationIncompleteReminder.triggerPlaidReminder";

export default class PlaidVerificationIncompleteReminder extends LightningElement {
  @api recordId; // The Lead record ID
  @track showModal = false; // Controls modal visibility

  connectedCallback() {
    this.checkPlaidReminder();
  }

  checkPlaidReminder() {
    console.log('RECORD ID ' + this.recordId);
    triggerPlaidReminder({leadId: this.recordId}).then(result => {
      // Show the modal if Plaid reminder is needed
      console.log('RESULT ' + result);
      this.showModal = result;
    }
    ).catch(error => {
      console.error("Error retrieving lead information: ", error);
    });
  }

  handleCloseModal() {
    this.showModal = false;
  }
}