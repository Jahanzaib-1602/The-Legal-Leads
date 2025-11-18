import { api, LightningElement, track, wire } from "lwc";
import getRecordData from "@salesforce/apex/plaidService.getRecordData";
import getPlaidStatus from "@salesforce/apex/plaidService.getPlaidStatus";
import updateProspectRecord from "@salesforce/apex/plaidService.updateProspectRecord";
import { refreshApex } from "@salesforce/apex";
import { CurrentPageReference } from "lightning/navigation";
import { subscribe } from "lightning/empApi";
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import LEAD_PLAID_ID_FIELD from "@salesforce/schema/Lead.Plaid_ID__c";
import CLIENT_PLAID_ID_FIELD from "@salesforce/schema/Client__c.Plaid_ID__c";

export default class PlaidIdentityDocuments extends LightningElement {
  isLoading = false;
  @api recordId;
  @track plaidData = {};
  @track ProspectplaidId;
  @track pdfUrl;
  // pdf status?
  @track showPDF = false;
  @api channelName = "/event/Plaid_Prospect__e";
  isModalOpen = false;
  lead = {};
  refreshedData;
  isRefreshed = false;
  currentPlaidId = "";
  objectApiName;
  lastPdfStatus = null;
  // Add this property with your other properties
  isPdfGenerating = false;

  @wire(getRecord, { recordId: "$recordId", fields: [LEAD_PLAID_ID_FIELD, CLIENT_PLAID_ID_FIELD] })
  wiredRecord({ data, error }) {
    if (data) {
      this.objectApiName = data.apiName;
      const newPlaidId =
        this.objectApiName === "Lead"
          ? getFieldValue(data, LEAD_PLAID_ID_FIELD)
          : getFieldValue(data, CLIENT_PLAID_ID_FIELD);

      // Detect Plaid ID changes
      if (newPlaidId !== this.currentPlaidId) {
        this.currentPlaidId = newPlaidId;
        this.handlePlaidIdChange();
      }
    } else if (error) {
      console.error("Error detecting Plaid ID change", error);
    }
  }

  // Handle Plaid ID changes
  // Handle Plaid ID changes
  handlePlaidIdChange() {
    this.isLoading = true;
    this.plaidData = {};
    this.pdfUrl = null;
    this.showPDF = false;

    // First, fetch the latest status from Plaid when ID changes
    if (this.currentPlaidId) {
      // Always call Plaid API directly when the ID changes
      this.fetchPlaidStatus(this.currentPlaidId)
        .then(() => {
          console.log("Plaid status updated after ID change");
          // After updating from Plaid, refresh the Apex data to get the new values
          return refreshApex(this.refreshedData);
        })
        .catch((error) => {
          console.error("Error updating Plaid status:", error);
          return refreshApex(this.refreshedData);
        })
        .finally(() => {
          this.isLoading = false;
        });
    } else {
      // No Plaid ID yet, just refresh the UI
      refreshApex(this.refreshedData)
        .then(() => {
          this.isLoading = false;
        })
        .catch((error) => {
          console.error("Error refreshing data:", error);
          this.isLoading = false;
        });
    }
  }

  @wire(CurrentPageReference)
  getPageRef(pageRef) {
    if (!this.recordId && pageRef?.attributes?.recordId) {
      this.recordId = pageRef.attributes.recordId;
    }
  }

  // Get Lead or Client Record Data
  @wire(getRecordData, { recId: "$recordId" })
  wiredLead(result) {
    this.isLoading = true;
    this.refreshedData = result;
    const { data, error } = result;

    if (data) {
      this.lead = data;
      const link = this.lead.AttachmentLink;
      if (link !== "PDF_PROCESSING") {
        this.isPdfGenerating = false;
      }
      // Handle PDF status and show toast as needed
      if (
        link &&
        link !== "PDF_PROCESSING" &&
        link !== "PDF_GENERATION_BLOCKED" &&
        link !== "No File found" &&
        link !== "ContentVersion not found"
      ) {
        // PDF available
        this.pdfUrl = link;
        this.showPDF = true;
        if (this.lastPdfStatus === "PDF_PROCESSING") {
          this.dispatchEvent(
            new ShowToastEvent({
              title: "Plaid PDF Ready",
              message: "Plaid PDF has been generated and is now available.",
              variant: "success",
              duration: 10000 // 10 seconds
            })
          );
        }
      } else {
        this.pdfUrl = null;
        this.showPDF = false;

        // Show appropriate toast for each scenario
        if (link === "No File found" || link === "ContentVersion not found") {
          this.dispatchEvent(
            new ShowToastEvent({
              title: "Plaid PDF Not Available",
              message: "No Plaid PDF for lead, please refresh plaid component.",
              variant: "warning",
              duration: 10000 // 10 seconds
            })
          );
        } else if (link === "PDF_GENERATION_BLOCKED") {
          this.dispatchEvent(
            new ShowToastEvent({
              title: "Plaid PDF Blocked",
              message:
                "ID Verification status is active or failed, please ensure plaid status is success.",
              variant: "error",
              duration: 10000 // 10 seconds
            })
          );
        } else if (link === "PDF_PROCESSING") {
          // Set PDF-specific loading state
          this.pdfUrl = null;
          this.showPDF = false;
          this.isPdfGenerating = true; // Add this property to your class

          this.dispatchEvent(
            new ShowToastEvent({
              title: "Plaid PDF Processing",
              message: "PDF is generating, please wait. The component will refresh automatically.",
              variant: "info",
              duration: 15000 // 15 seconds
            })
          );

          // Setup a loading indicator and refresh cycle
          setTimeout(() => {
            this.refreshMyData();
          }, 20000); // Refresh after 20 seconds
        }
      }

      // Track last status for success toast
      this.lastPdfStatus = link;

      // Check if we need to fetch Plaid status
      if (
        this.lead &&
        !this.isRefreshed &&
        this.lead.ID_Verification_Status != "success" &&
        !this.lead.ID_Verification_Status
      ) {
        this.fetchPlaidStatus(this.lead.Plaid_ID);
      }

      this.isLoading = false;
    } else if (error) {
      console.error("Error fetching record:", error);
      this.isLoading = false;
    } else {
      this.isLoading = false;
    }
  }

  // Subscribe to the Plaid event channel
  connectedCallback() {
    const self = this;
    const callbackFunction = function (response) {
      console.log("Event received:", JSON.stringify(response));
      self.refreshMyData();
    };
    subscribe(this.channelName, -1, callbackFunction).then((response) => {
      console.log("Successfully subscribed to channel");
    });
  }

  // Refresh data from the Apex
  refreshMyData() {
    this.isRefreshed = true;
    this.isLoading = true;

    refreshApex(this.refreshedData)
      .then(() => {
        console.log("Data refreshed successfully");
        this.isLoading = false;
      })
      .catch((error) => {
        console.error("Error refreshing data:", error);
        this.isLoading = false;
      });
  }

  // Refresh PDF status
  refreshPdfStatus() {
    if (this.pdfStatus === "processing") {
      this.refreshMyData();
    }
  }

  // Fetch Plaid Status and update the Lead Record UI
  async fetchPlaidStatus(overridePlaidId) {
    this.isLoading = true;

    // Use the passed-in plaidId if provided, otherwise use the one from lead
    const plaidId = overridePlaidId || (this.lead && this.lead.Plaid_ID);

    if (!plaidId) {
      console.error("No Plaid ID available");
      this.isLoading = false;
      return;
    }

    try {
      const data = await getPlaidStatus({ plaidId: plaidId });

      // console.log("Plaid Status Response:", JSON.stringify(data));

      if (!data || !data.result) {
        console.error("Invalid API response:", data);
        this.plaidData = {};
        this.isLoading = false;
        return;
      }

      this.plaidData = data.result.steps;
      this.ProspectplaidId = data.result.id;

      // pull birth date
      // Extract date of birth from successful document verification
      let dateOfBirth = null;
      if (
        data.result.documentary_verification &&
        data.result.documentary_verification.documents &&
        Array.isArray(data.result.documentary_verification.documents)
      ) {
        // Find the first successful document
        const successfulDoc = data.result.documentary_verification.documents.find(
          (doc) => doc.status === "success"
        );

        // Extract date of birth if document was found
        if (
          successfulDoc &&
          successfulDoc.extracted_data &&
          successfulDoc.extracted_data.date_of_birth
        ) {
          dateOfBirth = successfulDoc.extracted_data.date_of_birth;
          console.log("Found date of birth:", dateOfBirth);
        }
      }

      // Update the record with Plaid data
      await updateProspectRecord({
        recordId: this.recordId,
        docVerificationStatus: this.plaidData.documentary_verification,
        kycStatus: this.plaidData.kyc_check,
        plaidId: plaidId,
        riskStatus: this.plaidData.risk_check,
        selfieStatus: this.plaidData.selfie_check,
        watchlistScreening: this.plaidData.watchlist_screening,
        idVerificationStatus: data.result.status,
        socialSecurity: data.result.SSN,
        plaidCustomerReference: data.result.client_user_id,
        dateOfBirth: dateOfBirth
      });

      console.log("Record updated with Plaid data");

      // Refresh data to get updated PDF link
      this.refreshMyData();
    } catch (error) {
      console.error("Error fetching Plaid status:", error);
    } finally {
      this.isLoading = false;
    }
  }

  //------------old method--------------------//
  // async getPlaidDocumnet(plaidId) {
  //     await getPlaidPDF({ plaidId: plaidId, recId: this.recordId }).then((data) => {
  //         console.log('Plaid PDF Response:', JSON.stringify(data));
  //         if (data) {
  //             this.pdfUrl = `/servlet/servlet.FileDownload?file=${data}`;
  //             this.showPDF = true;
  //         } else {
  //             this.pdfUrl = null;
  //             this.showPDF = false;
  //         }

  //         this.isLoading = false;

  //         // ensure we get the latest lead info
  //         this.refreshMyData();
  //     }).catch((error) => {
  //         console.error('Error fetching Plaid PDF:', error);
  //         this.isLoading = false;
  //     });
  // }

  //-----------new method-------------------------//
  // async getPlaidDocumnet(plaidId) {
  //     try {
  //         this.isLoading = true;
  //         const pdfUrl = await getPlaidPDF({ plaidId: plaidId, recId: this.recordId });

  //         if (pdfUrl === 'PDF_PROCESSING') {
  //             // Handle processing state
  //             console.log('PDF generation in progress...');
  //             // You might want to set a timer to check back later
  //             setTimeout(() => this.checkPdfStatus(), 10000); // Check after 10s
  //         } else if (pdfUrl) {
  //             this.pdfUrl = pdfUrl;
  //             this.showPDF = true;
  //         } else {
  //             this.pdfUrl = null;
  //             this.showPDF = false;
  //         }
  //     } catch (error) {
  //         console.error('Error fetching Plaid PDF:', error);
  //     } finally {
  //         this.isLoading = false;
  //         this.refreshMyData();
  //     }
  // }

  // UPDATED: Add forceGenerate parameter
  // async getPlaidDocumnet(plaidId, forceGenerate = false) {
  //   try {
  //     this.isLoading = true;
  //     const pdfUrl = await getPlaidPDF({
  //       plaidId: plaidId,
  //       recId: this.recordId,
  //       forceGenerate: forceGenerate // Pass force flag
  //     });

  //     if (pdfUrl === "PDF_PROCESSING") {
  //       console.log("PDF generation in progress...");
  //       setTimeout(() => this.checkPdfStatus(plaidId, forceGenerate), 10000);
  //     } else if (pdfUrl) {
  //       this.pdfUrl = pdfUrl;
  //       this.showPDF = true;
  //     } else {
  //       this.pdfUrl = null;
  //       this.showPDF = false;
  //     }
  //   } catch (error) {
  //     console.error("Error fetching Plaid PDF:", error);
  //   } finally {
  //     this.isLoading = false;
  //   }
  // }

  // UPDATED: Add forceGenerate parameter //----new----//
  // checkPdfStatus(plaidId, forceGenerate = false) {
  //   this.getPlaidDocumnet(plaidId, forceGenerate);
  // }

  // Getter to check if plaidData.result is available
  get isResultAvailable() {
    if (this.lead) {
      // let leadData = JSON.parse(JSON.stringify(this.lead));
      // console.log('thisone-> ' + JSON.stringify(this.lead.KYC));
      return this.lead;
    }
    return null;
  }

  // check verification Status
  get verificationStatus() {
    if (
      this.lead &&
      (this.lead.ID_Verification_Status === "success" ||
        this.lead.ID_Verification_Status === "manually_approved")
    ) {
      return "action:approval";
    } else if (
      this.lead &&
      (this.lead.ID_Verification_Status === "failed" ||
        this.lead.ID_Verification_Status === "expired" ||
        this.lead.ID_Verification_Status === "canceled")
    ) {
      return "action:remove";
    } else if (
      this.lead &&
      (this.lead.ID_Verification_Status === "active" ||
        this.lead.ID_Verification_Status === "pending_review")
    ) {
      return "action:defer";
    }
  }

  // get the verification status title to show in the UI
  get verificationStatusTitle() {
    if (this.lead) {
      if (this.lead.ID_Verification_Status === "success") {
        return "Success";
      } else if (this.lead.ID_Verification_Status === "manually_approved") {
        return "Manually Approved";
      } else if (
        this.lead.ID_Verification_Status === "failed" ||
        this.lead.ID_Verification_Status === "expired" ||
        this.lead.ID_Verification_Status === "canceled"
      ) {
        return "Failed";
      } else if (
        this.lead.ID_Verification_Status === "active" ||
        this.lead.ID_Verification_Status === "pending_review"
      ) {
        return "Pending";
      }
    }
    return "";
  }

  // get verificationStatus() {
  //     if (this.lead && this.lead.ID_Verification_Status == 'success') {
  //         return 'action:approval';
  //     } else if (this.lead && (this.lead.ID_Verification_Status == 'failed' || this.lead.ID_Verification_Status__c == 'expired' || this.lead.ID_Verification_Status == 'canceled')) {
  //         return 'action:remove';
  //     } else if (this.lead && (this.lead.ID_Verification_Status == 'active' || this.lead.ID_Verification_Status__c == 'pending_review')) {
  //         return 'action:defer';
  //     }
  // }
  // get verificationStatusTitle() {
  //     if (this.lead && this.lead.ID_Verification_Status__c == 'success') {
  //         return 'Success';
  //     } else if (this.lead && (this.lead.ID_Verification_Status == 'failed' || this.lead.ID_Verification_Status == 'expired' || this.lead.ID_Verification_Status == 'canceled')) {
  //         return 'Failed';
  //     } else if (this.lead && (this.lead.ID_Verification_Status == 'active' || this.lead.ID_Verification_Status == 'pending_review')) {
  //         return 'Pending';
  //     }
  // }

  get plaidIdCheck() {
    return this.lead && this.lead.Plaid_ID != null;
  }

  get isKYCSuccess() {
    if (this.lead && (this.lead.KYC === "success" || this.lead.KYC === "manually_approved")) {
      return "action:approval";
    } else if (this.lead && this.lead.KYC && this.lead.KYC === "failed") {
      return "action:remove";
    } else {
      return "action:defer";
    }
  }

  get isKYCSuccessTitle() {
    if (this.lead) {
      if (this.lead.KYC === "success") {
        return "Success";
      } else if (this.lead.KYC === "manually_approved") {
        return "Manually Approved";
      } else if (this.lead.KYC === "failed") {
        return "Failed";
      } else {
        return "Pending";
      }
    }
    return "";
  }

  get isDocumentationSuccess() {
    if (
      this.lead &&
      (this.lead.Documentation === "success" || this.lead.Documentation === "manually_approved")
    ) {
      return "action:approval";
    } else if (this.lead && this.lead.Documentation === "failed") {
      return "action:remove";
    } else {
      return "action:defer";
    }
  }

  get isDocumentationSuccessTitle() {
    if (this.lead) {
      if (this.lead.Documentation === "success") {
        return "Success";
      } else if (this.lead.Documentation === "manually_approved") {
        return "Manually Approved";
      } else if (this.lead.Documentation === "failed") {
        return "Failed";
      } else {
        return "Pending";
      }
    }
    return "";
  }

  get isSelfieSuccess() {
    if (this.lead && (this.lead.Selfie === "success" || this.lead.Selfie === "manually_approved")) {
      return "action:approval";
    } else if (this.lead && this.lead.Selfie === "failed") {
      return "action:remove";
    } else {
      return "action:defer";
    }
  }

  get isSelfieSuccessTitle() {
    if (this.lead) {
      if (this.lead.Selfie === "success") {
        return "Success";
      } else if (this.lead.Selfie === "manually_approved") {
        return "Manually Approved";
      } else if (this.lead.Selfie === "failed") {
        return "Failed";
      } else {
        return "Pending";
      }
    }
    return "";
  }

  get isWatchlistScreeningSuccess() {
    if (
      this.lead &&
      (this.lead.Watchlist_Screening === "success" ||
        this.lead.Watchlist_Screening === "manually_approved")
    ) {
      return "action:approval";
    } else if (this.lead && this.lead.Watchlist_Screening === "failed") {
      return "action:remove";
    } else {
      return "action:defer";
    }
  }

  get isWatchlistScreeningSuccessTitle() {
    if (this.lead) {
      if (this.lead.Watchlist_Screening === "success") {
        return "Success";
      } else if (this.lead.Watchlist_Screening === "manually_approved") {
        return "Manually Approved";
      } else if (this.lead.Watchlist_Screening === "failed") {
        return "Failed";
      } else {
        return "Pending";
      }
    }
    return "";
  }

  get isRiskSuccess() {
    if (this.lead && (this.lead.Risk === "success" || this.lead.Risk === "manually_approved")) {
      return "action:approval";
    } else if (this.lead && this.lead.Risk === "failed") {
      return "action:remove";
    } else {
      return "action:defer";
    }
  }

  get isRiskSuccessTitle() {
    if (this.lead) {
      if (this.lead.Risk === "success") {
        return "Success";
      } else if (this.lead.Risk === "manually_approved") {
        return "Manually Approved";
      } else if (this.lead.Risk === "failed") {
        return "Failed";
      } else {
        return "Pending";
      }
    }
    return "";
  }
  // get isKYCSuccess() {
  //     if (this.lead && this.lead.KYC == 'success') {
  //         return 'action:approval';
  //     } else if (this.lead && this.lead.KYC && this.lead.KYC == 'failed') {
  //         return 'action:remove';
  //     } else {
  //         return 'action:defer';
  //     }
  // }
  // get isKYCSuccessTitle() {
  //     if (this.lead && this.lead.KYC == 'success') {
  //         return 'Success';
  //     } else if (this.lead && this.lead.KYC == 'failed') {
  //         return 'Failed';
  //     } else {
  //         return 'Pending';
  //     }
  // }
  // get isDocumentationSuccess() {
  //     if (this.lead && this.lead.Documentation == 'success') {
  //         return 'action:approval';
  //     } else if (this.lead && this.lead.Documentation == 'failed') {
  //         return 'action:remove';
  //     } else {
  //         return 'action:defer';
  //     }
  // }
  // get isDocumentationSuccessTitle() {
  //     if (this.lead && this.lead.Documentation == 'success') {
  //         return 'Success';
  //     } else if (this.lead && this.lead.Documentation == 'failed') {
  //         return 'Failed';
  //     } else {
  //         return 'Pending';
  //     }
  // }
  // get isSelfieSuccess() {
  //     if (this.lead && this.lead.Selfie == 'success') {
  //         return 'action:approval';
  //     } else if (this.lead && this.lead.Selfie == 'failed') {
  //         return 'action:remove';
  //     } else {
  //         return 'action:defer';
  //     }
  // }
  // get isSelfieSuccessTitle() {
  //     if (this.lead && this.lead.Selfie == 'success') {
  //         return 'Success';
  //     } else if (this.lead && this.lead.Selfie == 'failed') {
  //         return 'Failed';
  //     } else {
  //         return 'Pending';
  //     }
  // }
  // get isWatchlistScreeningSuccess() {
  //     if (this.lead && this.lead.Watchlist_Screening == 'success') {
  //         return 'action:approval';
  //     } else if (this.lead && this.lead.Watchlist_Screening == 'failed') {
  //         return 'action:remove';
  //     } else {
  //         return 'action:defer';
  //     }
  // }
  // get isWatchlistScreeningSuccessTitle() {
  //     if (this.lead && this.lead.Watchlist_Screening == 'success') {
  //         return 'Success';
  //     } else if (this.lead && this.lead.Watchlist_Screening == 'failed') {
  //         return 'Failed';
  //     } else {
  //         return 'Pending';
  //     }
  // }
  // get isRiskSuccess() {
  //     if (this.lead && this.lead.Risk == 'success') {
  //         return 'action:approval';
  //     } else if (this.lead && this.lead.Risk == 'failed') {
  //         return 'action:remove';
  //     } else {
  //         return 'action:defer';
  //     }
  // }
  // get isRiskSuccessTitle() {
  //     if (this.lead && this.lead.Risk == 'success') {
  //         return 'Success';
  //     } else if (this.lead && this.lead.Risk == 'failed') {
  //         return 'Failed';
  //     }
  //     else {
  //         return 'Pending';
  //     }
  // }

  openModal() {
    this.isModalOpen = true;
  }

  closeModal() {
    this.isModalOpen = false;
  }

  handleRefresh() {
    this.dispatchEvent(
      new ShowToastEvent({
        title: "Refreshing",
        message: "Refreshing Plaid verification details...",
        variant: "info",
        duration: 6000 // 6 seconds
      })
    );
    this.refreshMyData();

    // Use the current Plaid ID if available
    const plaidId = this.lead?.Plaid_ID || this.currentPlaidId;
    if (plaidId) {
      this.fetchPlaidStatus(plaidId);
    } else {
      console.warn("No Plaid ID available for refresh");
    }
  }
}