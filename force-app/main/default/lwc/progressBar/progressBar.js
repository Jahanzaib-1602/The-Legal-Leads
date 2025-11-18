import { LightningElement, api, track, wire } from "lwc";
import getExistingProgress from "@salesforce/apex/ProgressController.getExistingProgress";
import createProgressIfNeeded from "@salesforce/apex/ProgressController.createProgressIfNeeded";
import updateProgressBarIdOnLead from "@salesforce/apex/ProgressController.updateProgressBarIdOnLead";
import { refreshApex } from "@salesforce/apex";
import { subscribe, unsubscribe, onError } from "lightning/empApi";
// importing utilities
import { Utils } from "./utils/utils";
// may need to update progress bar to remove
// import verifyLeadContactInformation from "@salesforce/apex/ProgressController.verifyLeadContactInformation";
import updateStepStatus from "@salesforce/apex/ProgressController.updateStepStatus";
import personSearch from "@salesforce/apex/ProgressController.personSearch";
// import reconcileBirthDatesUI from "@salesforce/apex/MillimanPersonSearchDataService.reconcileBirthDatesUI";
import reconcileBirthDatesUI from "@salesforce/apex/PersonSearchResult.reconcileBirthDatesUI";
import createCaseViaApi from "@salesforce/apex/millimanVerification.createCaseViaApi";
import getCaseStatus from "@salesforce/apex/millimanVerification.getCaseStatus";
import getOrderTrackingId from "@salesforce/apex/millimanVerification.getOrderTrackingId";
// pandaDoc
import sendHIPAADoc from "@salesforce/apex/PandaDocHIPAASender.sendHIPAADoc";
import sendSigningUrlViaSMS from "@salesforce/apex/PandaDocHIPAASender.sendSigningUrlViaSMS";
import sendHIPAADocToSecondary from "@salesforce/apex/PandaDocHIPAASender.sendHIPAADocToSecondary";
import sendSigningUrlViaSMSToSecondary from "@salesforce/apex/PandaDocHIPAASender.sendSigningUrlViaSMSToSecondary";
import checkForSignedHIPAADoc from "@salesforce/apex/ProgressController.checkForSignedHIPAADoc";

// import the method for the two Documents one for the Patient Authorization and other for the HIPAA and Questionnaire (C) Form
import checkForSignedHIPAAforBothDoc from "@salesforce/apex/ProgressController.checkForSignedHIPAAforBothDoc";
// MongoDB Save
import saveFinalMedicalReport from "@salesforce/apex/millimanVerification.saveFinalMedicalReport";
// KYC Verification
import kycVerification from "@salesforce/apex/ProgressController.kycVerification";
// idFraudCriminalSearch
import idFraudAndCriminalVerification from "@salesforce/apex/ProgressController.idFraudAndCriminalVerification";
// import idFraudCriminalSearch from "@salesforce/apex/ProgressController.idFraudCriminalSearch";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { getRecordNotifyChange } from "lightning/uiRecordApi";
import { getRecord } from "lightning/uiRecordApi";
import getModalFields from "@salesforce/apex/ModalFieldConfigController.getModalFields";
//new
import getModalFieldsStep3 from "@salesforce/apex/ModalFieldStep3ConfigController.getModalFieldsStep3";
// import isHipaaFormAttached from "@salesforce/apex/ProgressController.isHipaaFormAttached";

// Add these field imports at the top
import NAME_FIELD from "@salesforce/schema/Lead.Name";
import FIRST_NAME_FIELD from "@salesforce/schema/Lead.First_Name__c";
import LAST_NAME_FIELD from "@salesforce/schema/Lead.Last_Name__c";
import GENDER_FIELD from "@salesforce/schema/Lead.Gender__c";
import BIRTH_DATE_FIELD from "@salesforce/schema/Lead.Birth_Date__c";
import STREET_FIELD from "@salesforce/schema/Lead.Street__c";
import CITY_FIELD from "@salesforce/schema/Lead.City__c";
import STATE_FIELD from "@salesforce/schema/Lead.State__c";
import ZIP_CODE_FIELD from "@salesforce/schema/Lead.Zip_Code__c";
import VIS_UNIQUE_ID_FIELD from "@salesforce/schema/Lead.vis_unique_id__c";
import VIS_DOB_FIELD from "@salesforce/schema/Lead.vis_date_of_birth__c";
import PLAID_DOB_FIELD from "@salesforce/schema/Lead.plaid_birthdate__c";
import MEDICAL_RECORDS_RESULT_FIELD from "@salesforce/schema/Lead.Milliman_Result__c";
import IRIX_CASE_ID_FIELD from "@salesforce/schema/Lead.IRIX_Case_ID__c";
import PANDADOC_ID_FIELD from "@salesforce/schema/Lead.PandaDoc_HIPAA_ID__c";
import PANDADOC_ID_FIELD2 from "@salesforce/schema/Lead.PandaDoc_CMD_HIPAA_ID__c";
import PANDADOC_EXPIRY_FIELD from "@salesforce/schema/Lead.PandaDoc_Expiry__c";
import PANDADOC_CMD_EXPIRY_FIELD from "@salesforce/schema/Lead.PandaDoc_CMD_Expiry__c";
import STATUS_FIELD from "@salesforce/schema/Lead.Status";
import SOCIAL_SECURITY_FIELD from "@salesforce/schema/Lead.Social_Security__c";
import MIDDLE_NAME_FIELD from "@salesforce/schema/Lead.Middle_Name__c";
import MONGO_ID_FIELD from "@salesforce/schema/Lead.mongo_id__c";
import MONGO_COMPLIANCE_ID_FIELD from "@salesforce/schema/Lead.mongo_compliance_id__c";
import MONGO_STATUS_MESSAGE_FIELD from "@salesforce/schema/Lead.mongo_status_message__c";
// Add these field imports at the top with your existing imports
import VIS_FIRST_NAME_FIELD from "@salesforce/schema/Lead.vis_first_name__c";
import VIS_LAST_NAME_FIELD from "@salesforce/schema/Lead.vis_last_name__c";
import VIS_SSN_FIELD from "@salesforce/schema/Lead.vis_ssn__c";
import VIS_GENDER_FIELD from "@salesforce/schema/Lead.vis_gender__c";
import VIS_ZIP_CODE_LIST_FIELD from "@salesforce/schema/Lead.vis_zip_code_list__c";
import PROGRESS_BAR_ID_FIELD from "@salesforce/schema/Lead.progress_bar_id__c";
// import PERSON_SEARCH_COMPLETED_FIELD from "@salesforce/schema/Lead.person_search_completed__c";
import sendToPrimary from '@salesforce/apex/PandadocQuestionnaireSender1.sendToPrimary';
import sendToSecondary from '@salesforce/apex/PandadocQuestionnaireSender1.sendToSecondary';
export default class ProgressBar extends LightningElement {
  @api recordId;
  @track progress;

  // Properties for Platform Event subscription
  channelName = "/event/HIPAA_Document_Signed__e";
  subscription = {};

  @track stepMessages = [];
  @track currentStep = 1;
  @track inProgressStep = null;
  @track showErrorModal = false;
  @track errorList = [];
  progressId;
  @track showStickyMiniBar = false;
  @track isLoading = false;
  @track isFieldsLoading = false;

  @track isSavingStep3 = false;
  @track stickyMiniBarTop = 0;

  @track showPiiModal = false;
  @track isVerifyingPii = false;

  @track leadData = null;
  @track missingFields = [];
  @track showRequiredFieldsModal = false;

  // Birth date reconciliation error modals
  @track showDateMissingModal = false;
  @track showDateMismatchModal = false;
  @track showVisDateMismatchModal = false;
  @track dateErrorDetails = {};

  // Medical verification buttons state
  @track showMedicalVerificationButtons = false;
  @track showAuthButtons = false;
  @track isSendingEmail = false; // HIPAA
  @track isSendingSMS = false; // HIPAA
  @track message = "";
  @track medicalVerificationMessages = []; // Persistent medical verification log
  caseId;

  //New Track to prevent multiple case creations upon double-triple clicking on Create case button in step 5 before being disabled
  @track isCreatingCase = false;
  // NEW Track for HIPAA Form Real time Attachment checking
  @track hipaaAttached = false;

  personSearchPollingAttempts = 0;
  maxPersonSearchPollingAttempts = 10;
  personSearchPollingDelay = 5000;
  personSearchPollingTimeoutId = null;
  // Add these with your other polling variables
  hipaaPollingAttempts = 0;
  maxHipaaPollingAttempts = 60;
  hipaaPollingDelay = 10000;
  hipaaPollingTimeoutId = null;
  hipaaDocumentId = null;

  // Polling for Medical record config
  pollingIntervalId = null;
  pollingAttempts = 0;
  maxPollingAttempts = 20;
  pollingDelay = 10000;

  // Add this property with your other polling variables
  checkResultPollingTimeoutId = null;
  checkResultPollingAttempts = 0;
  maxCheckResultPollingAttempts = 30; // Adjust as needed
  checkResultPollingDelay = 10000;
  @track isPollingMedical = false;

  //Modal after Progess Bar
  @api objectApiName;
  @api step;
  @api section;
  @track isModalOpen = false;
  //new
  @track isModalOpen3 = false;

  @track allFields = [];
  @track leftFields = [];
  @track rightFields = [];

  @track isVerifyingBirthdate = false;

  // check flags that should stop the process
  @track ssnCheckFailed = false;
  @track criminalCheckFailed = false;

  // Add this property with your other tracking variables
  @track lastProcessedMedicalResult = null;

  @track isOboCase = false;
  @track previousMessageCount = 0;

  @track documentExists = false;
  @track isPrimaryDisabled = false;
  @track isSecondaryDisabled = false;



  _wiredLeadResult;

  // Add this wire
  @wire(getRecord, {
    recordId: "$recordId",
    fields: [
      NAME_FIELD,
      FIRST_NAME_FIELD,
      LAST_NAME_FIELD,
      GENDER_FIELD,
      BIRTH_DATE_FIELD,
      STREET_FIELD,
      CITY_FIELD,
      STATE_FIELD,
      ZIP_CODE_FIELD,
      VIS_UNIQUE_ID_FIELD,
      VIS_DOB_FIELD,
      PLAID_DOB_FIELD,
      MEDICAL_RECORDS_RESULT_FIELD,
      IRIX_CASE_ID_FIELD,
      STATUS_FIELD,
      PANDADOC_ID_FIELD,
      PANDADOC_ID_FIELD2,
      PANDADOC_EXPIRY_FIELD,
      PANDADOC_CMD_EXPIRY_FIELD,
      SOCIAL_SECURITY_FIELD,
      MIDDLE_NAME_FIELD,
      MONGO_ID_FIELD,
      MONGO_COMPLIANCE_ID_FIELD,
      MONGO_STATUS_MESSAGE_FIELD,
      VIS_FIRST_NAME_FIELD,
      VIS_LAST_NAME_FIELD,
      VIS_SSN_FIELD,
      VIS_GENDER_FIELD,
      VIS_ZIP_CODE_LIST_FIELD,
      PROGRESS_BAR_ID_FIELD
      // PERSON_SEARCH_COMPLETED_FIELD
    ]
  })
  wiredLead(result) {
    this._wiredLeadResult = result;

    const { data, error } = result;
    if (data) {
      this.leadData = data;
      // Check medical records result whenever lead data updates
      this.checkMedicalRecordsOnDataChange();
    } else if (error) {
      console.error("Error loading lead data", error);
    }
  }

  /**
   * PB Function
   *
   * Helper method to update step status with automatic timestamps
   *
   * @param {number} stepNumber - Step number to update
   * @param {string} status - Status to set
   * @param {string} note - Note to add
   * @returns {Promise} Update result
   */
  async updateStepWithTimestamp(stepNumber, status, note) {
    const timestamp = Utils.formatFullTimestamp(new Date().toISOString());
    const timestampedNote = `${note} [${timestamp}]`;

    return await updateStepStatus({
      progressId: this.progressId,
      stepNumber: stepNumber,
      status: status,
      note: timestampedNote
    });
  }

  /**
   * PB Function
   *
   * Init component, Load progress data
   * Set up listener to handle progress bar sticky behavior
   *
   * @param none
   * @returns void
   */

  notifiedSignedDocs;

  connectedCallback() {
    // for handling the toast msgs for the signed Documents 
    this.notifiedSignedDocs = new Set();

    this.loadProgress();
    this.loadTrackingId();
    this.handleSubscribe(); // Subscribe to Platform Event

    // Bind listeners
    this._boundScroll = this.handleScroll.bind(this);
    this._boundResize = this.updateStickyOffset.bind(this);

    window.addEventListener("scroll", this._boundScroll);
    window.addEventListener("resize", this._boundResize);

    // Initial offset calculation
    this.updateStickyOffset();

    if (!this.recordId) return;

  }

  /**
   * PB Function
   *
   * Handle component cleanup
   * Remove scroll listener to prevent memory leaks
   *
   * @param none
   * @returns void
   */
  disconnectedCallback() {
    this.handleUnsubscribe(); // Unsubscribe from Platform Event
    window.removeEventListener("scroll", this._boundScroll);
    window.removeEventListener("resize", this._boundResize);

    // Clean up all polling timeouts
    if (this.pollingTimeoutId) clearTimeout(this.pollingTimeoutId);
    if (this.hipaaPollingTimeoutId) clearTimeout(this.hipaaPollingTimeoutId);
    if (this.personSearchPollingTimeoutId) clearTimeout(this.personSearchPollingTimeoutId);
    if (this.checkResultPollingTimeoutId) clearTimeout(this.checkResultPollingTimeoutId);
    if (this.kycPollingTimeoutId) clearTimeout(this.kycPollingTimeoutId);
    if (this.idFraudPollingTimeoutId) clearTimeout(this.idFraudPollingTimeoutId);
  }

  /**
   * PB Function
   *
   * Handle scroll event to show/hide sticky mini bar
   * Adjust threshold as needed (300px in this case)
   * This is used to show the mini progress bar when user scrolls down
   * and hides it when they scroll back up
   *
   * @param none
   * @returns void
   */
  handleScroll() {
    const scrollTop = window.scrollY;
    this.showStickyMiniBar = scrollTop > 300; // adjust threshold
    this.updateStickyOffset(); // recalc position whenever scroll fires
  }

  /**
   * Update sticky bar offset based on Salesforce header height
   */
  updateStickyOffset() {
    let top = 0;
    const possibleSelectors = [
      ".slds-global-header.slds-grid.slds-grid_align-spread", // Header 1
      ".slds-context-bar", // Header 2
      ".highlights.slds-clearfix.slds-page-header.slds-page-header_record-home.fixed-position" // Header 3
    ];

    possibleSelectors.forEach((selector) => {
      const header = document.querySelector(selector);
      if (header) {
        const style = getComputedStyle(header);
        if (
          ["fixed", "sticky", "absolute"].includes(style.position) &&
          style.display !== "none" &&
          style.visibility !== "hidden" &&
          parseFloat(style.opacity) > 0
        ) {
          const rect = header.getBoundingClientRect();
          if (rect.height > 0 && rect.top >= 0) {
            top += rect.height; // Sum heights for stacked headers
          }
        }
      }
    });

    this.stickyMiniBarTop = top > 0 ? top : 135; // Safe fallback
  }

  /**
   * PB Function
   *
   * Handles rendering the Sticky Bar to the bottom of lead
   * record page as the agent scrolls down
   *
   * @param none
   * @returns void
   */
  renderedCallback() {
    this.updateStickyOffset();

    // For Status Log
    if (this.stepMessages && this.stepMessages.length !== this.previousMessageCount) {
      this.previousMessageCount = this.stepMessages.length;
      this.scrollToLatestMessage();
    }
  }

  /**
   * GETTER
   *
   * This getter will add appropriate styling to the sticky bar
   *
   * @param none
   * @returns {string} CSS styles for the sticky mini bar
   */
  get stickyMiniBarStyle() {
    return `top: ${this.stickyMiniBarTop}px; left: 0; right: 0; position: fixed; z-index: 1000; background: #fff; box-shadow: 0 2px 5px rgba(0,0,0,0.2);`;
  }
  /**
   * GETTER
   *
   * This getter will make the sticky bar visible as the user scrolls down.
   *
   * @param none
   * @returns {string} CSS class for the sticky mini bar
   */
  get stickyMiniBarClass() {
    return `sticky-mini-bar slds-grid slds-p-around_small${this.showStickyMiniBar ? " sticky-mini-bar--visible" : ""}`;
  }

  /**
   * PB Function
   *
   * This function will load progress for the current Progress Bar in Progress__c
   * If no Progress is found we create a new Progress__c
   *
   * @param none
   * @returns void - No return value, creates or loads a existing or new Progress statuses
   */
  async loadProgress() {
    try {
      let result = await getExistingProgress({ recordId: this.recordId });
      console.log("Loaded progress: ", result);

      if (!result) {
        result = await createProgressIfNeeded({ recordId: this.recordId });
        console.log("Created new progress: ", result);
      }

      this.progress = JSON.parse(JSON.stringify(result));
      this.progressId = result.Id;

      // Update the progress_bar_id__c on the Lead record if it's a Lead
      if (result && result.Prospect__c) {
        await updateProgressBarIdOnLead({ leadId: result.Prospect__c, progressId: result.Id });
      }

      getRecordNotifyChange([{ recordId: this.recordId }]);

      // Session storage logic
      // if (sessionStorage.getItem(`reminderSent-${this.recordId}-primary`) === "true") {
      //   this.hasSentPrimaryEmail = true;
      //   this.hasSentPrimaryReminder = true;       
      // }
      // if (sessionStorage.getItem(`reminderSent-${this.recordId}-secondary`) === "true") {

      //   this.hasSentAlternativeEmail = true;
      //   this.hasSentAlternativeReminder = true;
      // }
      this.hasSentPrimaryEmail = sessionStorage.getItem(`reminderSent-${this.recordId}-primary`) === "true";
      this.hasSentAlternativeEmail = sessionStorage.getItem(`reminderSent-${this.recordId}-secondary`) === "true";

      this.hasSentPrimaryReminder = this.hasSentPrimaryEmail && sessionStorage.getItem(`reminderSent-${this.recordId}-primary-reminder`) === "true";
      this.hasSentAlternativeReminder = this.hasSentAlternativeEmail && sessionStorage.getItem(`reminderSent-${this.recordId}-secondary-reminder`) === "true";

      this.hasSentPrimary = sessionStorage.getItem(`reminderSent-${this.recordId}-cmd-primary`) === "true";
      this.hasSentSecondary = sessionStorage.getItem(`reminderSent-${this.recordId}-cmd-secondary`) === "true";

      this.hasSentPrimaryReminder2 = this.hasSentPrimary && sessionStorage.getItem(`reminderSent-${this.recordId}-cmd-primary-reminder`) === "true";
      this.hasSentSecondaryReminder = this.hasSentSecondary && sessionStorage.getItem(`reminderSent-${this.recordId}-cmd-secondary-reminder`) === "true";

      // if (sessionStorage.getItem(`reminderSent-${this.recordId}-cmd-primary`) === "true") {
      //   this.hasSentPrimary = true;
      //   this.hasSentPrimaryReminder2 = true;


      // }
      // if (sessionStorage.getItem(`reminderSent-${this.recordId}-cmd-secondary`) === "true") {
      //   this.hasSentSecondary = true;
      //   this.hasSentSecondaryReminder = true;
      // }

      this.recordObjectName = result.Prospect__c ? "Lead" : "Client";
      console.log("Record Object Name right now: ", this.recordObjectName);

      // CRITICAL: Handle failures FIRST (may trigger status updates)
      await this.handleCriticalFailures();

      // THEN calculate and prepare messages (now fast and synchronous)
      this.calculateCurrentStep();
      this.prepareStepMessages(); // Now synchronous!
      this.checkMedicalVerificationButtonsState();

      if (
        this.progress.Step_1_Status__c === "Error" ||
        this.progress.Step_2_Status__c === "Error" ||
        this.progress.Step_3_Status__c === "Error"
      ) {
        this.errorList = this.getErrorListFromStatus();
      }
    } catch (error) {
      console.error("Error in loadProgress:", error);
      this.showToast("Error", "Failed to load progress: " + error.message, "error");
    }
  }

  /**
   * PB Function
   *
   * This function will check the progress status
   * and return a list of error messages based on the status of each step
   *
   * @param none
   * @returns errorList - Array of error messages
   */
  getErrorListFromStatus() {
    const errorList = [];

    // Step 1 Errors
    if (this.progress.Step_1_Status__c === "Error") {
      errorList.push("Person Search Failed");
      if (
        this.progress.Step_1_Notes__c &&
        this.progress.Step_1_Notes__c.includes("Missing required fields")
      ) {
        errorList.push("Missing Required Lead Fields");
      }
    }

    // Step 2 Errors
    if (this.progress.Step_2_Status__c === "Error") {
      errorList.push("Background Verification Failed");
      if (this.progress.Step_2_Notes__c && this.progress.Step_2_Notes__c.includes("unique ID")) {
        errorList.push("Missing Unique ID - Run Step 1 First");
      }
    }

    // Step 3 Errors
    if (this.progress.Step_3_Status__c === "Error") {
      errorList.push("Relative Associate Report Failed");
      if (this.progress.Step_3_Notes__c && this.progress.Step_3_Notes__c.includes("unique ID")) {
        errorList.push("Missing Unique ID - Ensure Step 1 was completed");
      }
    }

    // Step 4 Errors
    if (this.progress.Step_4_Status__c === "Error") {
      errorList.push("Medical Record Verification Failed");
      if (this.progress.Step_4_Notes__c && this.progress.Step_4_Notes__c.includes("unique ID")) {
        errorList.push("Missing Unique ID - Ensure Step 1 was completed");
      }
    }

    return errorList.length ? errorList : ["Verification Process Error"];
  }

  /**
   * PB Function
   *
   * 1- Verify PII - Agents will be prompted to ensure Lead Contact Information is accurate
   * 2- KYC Check - Instant ID, Email and Phone Verification
   * 3- Background Verification - Verify the Lead's PII in detail
   * 4- Birth Date Verification - Ensure the Lead's birth date is accurate
   * 5- ID Fraud & Criminal Check - Verify the Lead's identity and check for any criminal records
   * 6- Lead Authorization - Ensure the Lead has authorized the verification process
   * 7- Medical Record Verification - Ensure the Lead's medical records are accurate
   * 8- Relative and Associate Report - Ensure the Lead's relatives and associates are verified
   *
   * This function creates the current step based on the progress status
   * It checks the status of each step and determines the first step that is not completed or has an error
   * If all steps are completed, it sets the current step to the maximum number of steps
   *
   * @param none
   * @returns currentStep - The current step number based on the progress status
   */
  calculateCurrentStep() {
    if (!this.progress) return;

    const statusMap = [
      this.progress.Step_1_Status__c,
      this.progress.Step_2_Status__c,
      this.progress.Step_3_Status__c,
      this.progress.Step_4_Status__c,
      this.progress.Step_5_Status__c,
      this.progress.Step_6_Status__c,
      this.progress.Step_7_Status__c,
      this.progress.Step_8_Status__c
    ];

    // Find first step that's not completed or error
    for (let i = 0; i < statusMap.length; i++) {
      const status = statusMap[i];

      if (!status || (status !== "Completed" && status !== "Error")) {
        this.currentStep = i + 1;
        return;
      }
    }

    // If all steps are completed, set to max step (8)
    this.currentStep = 8;
  }

  /**
   * PB Function
   *
   * This function prepares the step messages based on the progress data
   * It collects notes and statuses for each step and formats them into user-friendly messages
   * Now includes timestamps for each log entry and appends verification flags to relevant steps
   * FIXED: Flags now persist regardless of step notes
   *
   * @param none
   * @returns void
   */
  prepareStepMessages() {
    this.stepMessages = [];

    // FIRST: Check for critical failures and set flags (no status updates here)
    // if (this.progress?.ssn_check_flags__c) {
    //   const ssnFlags = this.progress.ssn_check_flags__c.split(",");
    //   const hasSSNFailure = ssnFlags.some((flag) =>
    //     flag.trim().toLowerCase().includes("status: fail")
    //   );
    //   if (hasSSNFailure) {
    //     this.ssnCheckFailed = true;
    //     console.log("SSN Check Failed detected - setting flag to true");
    //   }
    // }

    // if (this.progress?.criminal_check_flags__c) {
    //   const criminalFlags = this.progress.criminal_check_flags__c.split(",");
    //   const hasCriminalDQ = criminalFlags.some((flag) =>
    //     flag.trim().toLowerCase().includes("criminal record dq: true")
    //   );
    //   if (hasCriminalDQ) {
    //     this.criminalCheckFailed = true;
    //     console.log("Criminal DQ detected - setting flag to true");
    //   }
    // }

    // Handle all 8 steps with timestamps
    //Handle all 8 steps with timestamps
    for (let i = 1; i <= 8; i++) {
      const note = this.progress[`Step_${i}_Notes__c`];
      const status = this.progress[`Step_${i}_Status__c`];

      // Add step message if there's a note
      if (note) {
        let stepMessage = `Step ${i} (${status}): ${note}`;
        this.stepMessages.push(stepMessage);
      }

      // Add flags without any status updates (handleCriticalFailures already did that)
      if (i === 2 && this.progress.kyc_check_flags__c) {
        const kycFlags = this.progress.kyc_check_flags__c.split(",");
        for (const flag of kycFlags) {
          if (flag.trim()) {
            const flagText = `KYC ${flag.trim()}`;
            const colors = this.getFlagColors("kyc", flagText);
            this.stepMessages.push({
              text: `   ${flagText}`,
              hasFlag: true,
              flagType: "kyc",
              iconColor: colors.iconColor,
              messageColor: colors.messageColor
            });
          }
        }
      }

      if (i === 3 && this.progress.ssn_check_flags__c) {
        const ssnFlags = this.progress.ssn_check_flags__c.split(",");
        // Process only SSN Status flags
        for (const flag of ssnFlags) {
          if (flag.trim() && flag.trim().toLowerCase().includes("status:")) {
            const flagText = `SSN ${flag.trim()}`;
            const colors = this.getFlagColors("ssn", flagText);
            this.stepMessages.push({
              text: `   ${flagText}`,
              hasFlag: true,
              flagType: "ssn",
              iconColor: colors.iconColor,
              messageColor: colors.messageColor
            });
          }
        }
      }

      // Add this where you process criminal flags in prepareStepMessages()
      // Show criminal flags if they exist, regardless of current step
      if (i === 5 && this.progress.criminal_check_flags__c) {
        const criminalFlags = this.progress.criminal_check_flags__c.split(",");

        // Extract DQ status and record count from flags
        let criminalDQ = null;
        let recordCount = 0;
        let isOboCase = false;

        for (const flag of criminalFlags) {
          const flagLower = flag.trim().toLowerCase();

          // Check for DQ status
          if (flagLower.includes("criminal record dq:")) {
            const dqMatch = flagLower.match(/criminal record dq:\s*(true|false)/);
            if (dqMatch) {
              criminalDQ = dqMatch[1] === "true";
            }
          }

          // Check for record count
          if (flagLower.includes("criminal records in the last 10 years:")) {
            const countMatch = flagLower.match(/criminal records in the last 10 years:\s*(\d+)/);
            if (countMatch) {
              recordCount = parseInt(countMatch[1], 10);
            }
          }

          // Check for OBO case
          if (flag.includes("(OBO Case)")) {
            isOboCase = true;
          }
        }

        // Generate simplified criminal check message - ONLY if we have valid data
        if (criminalDQ !== null) {
          let flagText = "";
          let flagColor = "";

          if (criminalDQ === true && recordCount >= 1) {
            // Criminal Record DQ: true and records found
            flagText = "Criminal Check Failed";
            flagColor = "red";
          } else if (criminalDQ === false && recordCount >= 1) {
            // Criminal Record DQ: false but records found
            flagText = "Criminal Check Passed";
            flagColor = "yellow";
          } else if (criminalDQ === false && recordCount === 0) {
            // Criminal Record DQ: false and no records
            flagText = "Criminal Check Passed";
            flagColor = "green";
          } else {
            // Fallback for any other cases
            flagText = "Criminal Check Status Unknown";
            flagColor = "grey";
          }

          // Add OBO indicator if present
          if (isOboCase) {
            flagText += " (OBO Case)";
          }

          // Determine icon color based on flag color
          let iconColor = "";
          let messageColor = "";

          switch (flagColor) {
            case "red":
              iconColor = "slds-m-right_x-small flag-icon-red";
              messageColor = "flag-message-red";
              break;
            case "yellow":
              iconColor = "slds-m-right_x-small flag-icon-yellow";
              messageColor = "flag-message-yellow";
              break;
            case "green":
              iconColor = "slds-m-right_x-small flag-icon-green";
              messageColor = "flag-message-green";
              break;
            default:
              iconColor = "slds-m-right_x-small flag-icon-grey";
              messageColor = "flag-message-grey";
          }

          this.stepMessages.push({
            text: `   ${flagText}`,
            hasFlag: true,
            flagType: "criminal",
            iconColor: iconColor,
            messageColor: messageColor,
            isObo: isOboCase
          });
        }
      }
    }

    // Keep your existing addPersistentFlags() as a backup safeguard
    this.addPersistentFlags();

    // ... rest of your existing PANDADOC/EXPIRY MESSAGES logic
    if (this.currentStep === 6) {
      const pandaId = this.leadData?.fields?.[PANDADOC_ID_FIELD.fieldApiName]?.value;

      // id field for CMD Document
      const pandaId2 = this.leadData?.fields?.[PANDADOC_ID_FIELD2.fieldApiName]?.value;
      const pandaExpiry = this.leadData?.fields?.[PANDADOC_EXPIRY_FIELD.fieldApiName]?.value;

      // make the new field for CMD Expiry
      const pandaCMDExpiry = this.leadData?.fields?.[PANDADOC_CMD_EXPIRY_FIELD.fieldApiName]?.value;

      let pandaStatusMessage = "";

      // check the status of the HIPAA and Questionnaire (C) Form
      if (!pandaId2) {
        pandaStatusMessage =
          "HIPAA and Questionnaire (C) Form has not been sent yet. Proceed with the buttons below.";
        this.hasSentPrimary = false;
        this.hasSentPrimaryReminder2 = false;
        this.hasSentSecondary = false;
        this.hasSentSecondaryReminder = false;
        sessionStorage.removeItem(`reminderSent-${this.recordId}-cmd-primary`);
        sessionStorage.removeItem(`reminderSent-${this.recordId}-cmd-secondary`);
        sessionStorage.removeItem(`reminderSent-${this.recordId}-cmd-primary-reminder`);
        sessionStorage.removeItem(`reminderSent-${this.recordId}-cmd-secondary-reminder`);
      }

      // check the expiry status for the HIPAA and Questionnaire (C) Form
      else if (pandaCMDExpiry) {
        const now = new Date();
        const expiryDate = new Date(pandaCMDExpiry);

        if (expiryDate < now) {
          pandaStatusMessage = "❗️ HIPAA and Questionnaire (C) Form has expired. Please resend.";
          // Right buttons
          this.hasSentPrimary = false;
          this.hasSentPrimaryReminder2 = false;
          this.hasSentSecondary = false;
          this.hasSentSecondaryReminder = false;
          //Right Buttons
          sessionStorage.removeItem(`reminderSent-${this.recordId}-cmd-primary`);
          sessionStorage.removeItem(`reminderSent-${this.recordId}-cmd-secondary`);
          sessionStorage.removeItem(`reminderSent-${this.recordId}-cmd-primary-reminder`);
          sessionStorage.removeItem(`reminderSent-${this.recordId}-cmd-secondary-reminder`);

        } else {
          const timeRemaining = this.formatTimeRemaining(pandaCMDExpiry);
          pandaStatusMessage = `⏳ HIPAA and Questionnaire (C) Form sent. Form expires in: ${timeRemaining}`;
        }
      }
      else {
        pandaStatusMessage = "HIPAA and Questionnaire (C) Form status is unknown (missing expiry date).";
      }

      if (!pandaId) {
        pandaStatusMessage =
          "Patient Authorization Form has not been sent yet. Proceed with the buttons below.";
        this.hasSentPrimaryEmail = false;
        this.hasSentPrimaryReminder = false;
        this.hasSentAlternativeEmail = false;
        this.hasSentAlternativeReminder = false;
        // sessionStorage.removeItem(`reminderSent-${this.recordId}-primary`);
        // sessionStorage.removeItem(`reminderSent-${this.recordId}-secondary`);
        sessionStorage.removeItem(`reminderSent-${this.recordId}-primary`);
        sessionStorage.removeItem(`reminderSent-${this.recordId}-secondary`);
        sessionStorage.removeItem(`reminderSent-${this.recordId}-primary-reminder`);
        sessionStorage.removeItem(`reminderSent-${this.recordId}-secondary-reminder`);
      }
      else if (pandaExpiry) {
        const now = new Date();
        const expiryDate = new Date(pandaExpiry);

        if (expiryDate < now) {
          pandaStatusMessage = "❗️ Patient Authorization Form has expired. Please resend.";
          this.hasSentPrimaryEmail = false;
          this.hasSentPrimaryReminder = false;
          this.hasSentAlternativeEmail = false;
          this.hasSentAlternativeReminder = false;
          // sessionStorage.removeItem(`reminderSent-${this.recordId}-primary`);
          // sessionStorage.removeItem(`reminderSent-${this.recordId}-secondary`);
          sessionStorage.removeItem(`reminderSent-${this.recordId}-primary`);
          sessionStorage.removeItem(`reminderSent-${this.recordId}-secondary`);
          sessionStorage.removeItem(`reminderSent-${this.recordId}-primary-reminder`);
          sessionStorage.removeItem(`reminderSent-${this.recordId}-secondary-reminder`);

        } else {
          const timeRemaining = this.formatTimeRemaining(pandaExpiry);
          pandaStatusMessage = `⏳ Patient Authorization Form sent. Form expires in: ${timeRemaining}`;
        }
      }
      else {
        pandaStatusMessage = "Patient Authorization Form status is unknown (missing expiry date).";
      }

      if (pandaStatusMessage) {
        this.stepMessages.push(pandaStatusMessage);
      }
    }

    // Add medical verification messages with their existing timestamps
    if (this.medicalVerificationMessages && this.medicalVerificationMessages.length > 0) {
      this.stepMessages.push(...this.medicalVerificationMessages);
    }

    // Add current medical verification message if present
    if (this.message && this.showMedicalVerificationButtons) {
      const hasTimestamp = this.message.match(/\[\d{1,2}:\d{2}\s?(AM|PM)\]$/);
      if (!hasTimestamp) {
        const currentTimestamp = new Date().toLocaleTimeString("en-US", {
          hour: "2-digit",
          minute: "2-digit",
          hour12: true
        });
        this.stepMessages.push(`${this.message} [${currentTimestamp}]`);
      } else {
        this.stepMessages.push(this.message);
      }
    }

    // Using setTimeout with 0ms ensures this runs after the DOM updates
    setTimeout(() => {
      this.scrollToLatestMessage();
    }, 0);
  }

  /**
   * GETTER
   *
   * This Getter will create the Labels for teh Action Button at every appropriate step
   * Works along the progress and get current step to get the appropriate label
   *
   * @param none
   * @returns {string} The label for the current action button based on the step
   */
  get currentButtonLabel() {
    if (this.isLoading) {
      return "Processing...";
    }

    // Custom labels for each step
    const stepLabels = {
      1: "Verify PII",
      2: "KYC",
      3: "Background",
      4: "Birthdate",
      5: "ID & Criminal",
      6: "Medical Authorization",
      7: "Medical Record",
      8: "Relative Report"
    };

    // Special case for Step 3 - show "Retry" if already completed or has error
    if (this.currentStep === 3 && this.progress) {
      const step3Status = this.progress.Step_3_Status__c;
      if (step3Status === "Completed" || step3Status === "Error") {
        return `Retry ${stepLabels[this.currentStep]}`;
      }
    }

    if (this.inProgressStep === this.currentStep) {
      // Step 1 has a special "Finished" label
      if (this.currentStep === 1) {
        return "Complete PII Verification";
      }
      return `Complete ${stepLabels[this.currentStep]}`;
    }

    return `Begin ${stepLabels[this.currentStep]}`;
  }

  /**
   * GETTER
   *
   * This will determine if the button should be disabled based on the current step
   *
   * @param none
   * @returns {boolean} true if the button should be disabled, false otherwise
   */
  get buttonDisabled() {
    if (!this.progress || !this.currentStep || this.isLoading) return true;

    const status = this.progress[`Step_${this.currentStep}_Status__c`];

    // Disable if this action button is during step 4 HIPAA Auth
    if (this.currentStep === 4 && this.showPatientAuthorizationButton) {
      return true;
    }

    // If current step is complete, button should be disabled
    // EXCEPTION: Step 3 can always be retried
    if (status === "Completed" && this.currentStep !== 3) return true;

    // For step 2, require step 1 to be complete first
    if (this.currentStep === 2 && this.progress.Step_1_Status__c !== "Completed") return true;

    // For step 3, require step 2 to be complete first
    if (this.currentStep === 3 && this.progress.Step_2_Status__c !== "Completed") return true;

    // For step 4, require step 3 to be complete first
    if (this.currentStep === 4 && this.progress.Step_3_Status__c !== "Completed") return true;

    // For Step 5, require step 4 to be complete first
    if (this.currentStep === 5 && this.progress.Step_4_Status__c !== "Completed") return true;

    return false;
  }

  /**
   * GETTER
   *
   * @TODO maybe seperate the labels and colors into its own functions
   *
   * This will update the UI with correct color for each progress bar step
   * Also Labels the sticky bar with appropriate acronyms for each step
   *
   * @param none
   * @returns {Array} Array of step objects with styles and labels
   */

  //NEW FLAGS FOR THE EMAIL GETTERS BELOW
  hasSentPrimaryEmail = false;
  hasSentAlternativeEmail = false;

  // NEW GETTERS

  get primaryEmailSMSLabel() {
    return this.hasSentPrimaryEmail ? "Send Reminder" : "Send Email & SMS";
  }

  get alternativeEmailSMSLabel() {
    return this.hasSentAlternativeEmail
      ? "Send Reminder to Alternative Email & SMS"
      : "Send Form to Alternative Email & SMS";
  }

  // NEW FLAGS TO HANDLE DISABLING THE EMAIL BUTTONS AFTER REMINDER IS SENT
  hasSentPrimaryReminder = false;
  hasSentAlternativeReminder = false;


  // // NEW GETTERS FOR REMINDER
  get isPrimaryEmailDisabled() {
    // if (this.isPrimaryEmailDisabled) return "Send Reminder";
    // Disable if a reminder has already been sent OR if an email is currently being sent.
    return this.isSendingEmail || this.hasSentPrimaryReminder || this.hasSentAlternativeReminder;
  }

  get isAlternativeEmailDisabled() {
    // if (this.isAlternativeEmailDisabled) return "Send Reminder to Alternative Email & SMS";
    // Disable if a reminder has already been sent OR if an email is currently being sent.
    return this.isSendingEmail || this.hasSentPrimaryReminder || this.hasSentAlternativeReminder;
  }

  /**
   * Pandadoc Expiry function
   *
   * Calculates and formats the time remaining until a given expiry date.
   *
   * @param {string} expiryDateString - The ISO string of the expiration date.
   * @returns {string} A formatted string like "2 days, 5 hours, 30 minutes remaining".
   */
  formatTimeRemaining(expiryDateString) {
    const now = new Date();
    const expiryDate = new Date(expiryDateString);
    const diff = expiryDate - now;

    if (diff <= 0) {
      return "Expired";
    }

    const days = Math.floor(diff / (1000 * 60 * 60 * 24));
    const hours = Math.floor((diff % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60));
    const minutes = Math.floor((diff % (1000 * 60 * 60)) / (1000 * 60));

    let parts = [];
    if (days > 0) parts.push(`${days} day${days > 1 ? "s" : ""}`);
    if (hours > 0) parts.push(`${hours} hour${hours > 1 ? "s" : ""}`);
    if (minutes > 0) parts.push(`${minutes} minute${minutes > 1 ? "s" : ""}`);

    if (parts.length === 0) {
      return "Expires in less than a minute";
    }

    return `${parts.join(", ")} remaining`;
  }

  get steps() {
    if (!this.progress) return [];

    return [1, 2, 3, 4, 5, 6, 7, 8].map((i) => {
      const status = this.progress[`Step_${i}_Status__c`];
      const medicalResult =
        i === 7 && this.leadData?.fields?.[MEDICAL_RECORDS_RESULT_FIELD.fieldApiName]?.value;
      let bgColor = "#d8dde6"; // Default gray
      let color = "white";

      if (status === "Completed") {
        bgColor = "#2e844a"; // Green
        color = "white";
      } else if (status === "In Progress") {
        // Special handling for Step 7 with Milliman result
        if (i === 7 && medicalResult) {
          if (
            medicalResult.includes("YELLOW") ||
            medicalResult === "Yellow" ||
            medicalResult === "Orange"
          ) {
            bgColor = "#f2b632"; // Yellow
            color = "black";
          } else if (medicalResult === "Blue") {
            bgColor = "#0070d2"; // Blue
            color = "white";
          } else {
            // Default In Progress
            bgColor = "#f2b632"; // Yellow
            color = "black";
          }
        } else {
          // Standard In Progress for other steps
          bgColor = "#f2b632"; // Yellow
          color = "black";
        }
      } else if (status === "Error") {
        bgColor = "#c23934"; // Red
        color = "white";
      } else if (i === 1) {
        // Step 1 not started
        bgColor = "#5a5a5a"; // Dark gray
        color = "white";
      } else {
        // Steps 2, 3, 4, 5 not started
        bgColor = "#dbd7d7ff"; // Light gray
        color = "#666666";
      }

      // mini sticky bar labels
      let miniLabel = "";
      switch (i) {
        case 1:
          miniLabel = "PII";
          break;
        case 2:
          miniLabel = "KYC";
          break;
        case 3:
          miniLabel = "BGC";
          break;
        case 4:
          miniLabel = "DOB";
          break;
        case 5:
          miniLabel = "IDC";
          break;
        case 6:
          miniLabel = "AUTH";
          break;
        case 7:
          miniLabel = "MED";
          break;
        case 8:
          miniLabel = "RAC";
          break;
        default:
          miniLabel = `Step ${i}`;
      }

      return {
        stepNumber: i,
        label: this.getLabelForStep(i),
        miniLabel,
        style: `background-color: ${bgColor}; color: ${color}; width: 24%; margin-right: 1%; padding: 10px; border-radius: 8px;`
      };
    });
  }

  /**
   * PB Function
   *
   * This is the lable generator for each step based on the number of steps
   *
   * @param stepNum - Number defining the current step
   * @returns {string} - Returns the label for the step displayed in the Progress Bar
   */
  getLabelForStep(stepNum) {
    switch (stepNum) {
      case 1:
        return "PII Verification";
      case 2:
        return "KYC Verification";
      case 3:
        return "Background Verification";
      case 4:
        return "Birthdate Verification";
      case 5:
        return "ID & Criminal Verification";
      case 6:
        return "Medical Authorization";
      case 7:
        return "Medical Record Results";
      case 8:
        return "Relatives & Associates Report";
      default:
        return `Step ${stepNum}`;
    }
  }

  /**
   * PB Function
   *
   * @TODO - Create a function for Step 1 and Step 2 to seperate logic
   *
   * This is the function that calls all other Logic when we start progress
   * Calls steps in an order sequence.
   *
   * @param none
   * @returns void
   */
  async handleBeginStep() {
    if (this.isLoading) return;

    try {
      console.log("Step Clicked:", this.currentStep);
      // Handle Step 1 - PII Verification
      if (this.currentStep === 1) {
        await this.handleStep1PiiVerification();
        return;
      }

      // Step 2- KYC Verification
      if (this.currentStep === 2) {
        await this.handleStep2KycVerification();
        return;
      }

      // Handle Step 3 - Person Search here
      if (this.currentStep === 3) {
        await this.handleStep3PersonSearch();
        return;
      }

      // Handle Step 4 - Birth Date Verification
      if (this.currentStep === 4) {
        await this.handleStep4BirthDateVerification();
        return;
      }

      // Handle Step 5 - ID Fraud & Criminal Verification
      if (this.currentStep === 5) {
        await this.handleStep5IdFraudAndCriminalSearch();
        return;
      }

      // Handle Step 6 - Medical Authorization
      if (this.currentStep === 6) {
        await this.handleStep6PatientAuthorizationForm();
        return;
      }

      if (this.currentStep === 7) {
        await this.handleStep7MedicalVerification();
        return;
      }
      if (this.currentStep === 8) {
        // await this.handleStep3BirthDateVerification();
        console.log("Will Run till prospect becomes client");
        return;
      }
    } catch (error) {
      console.error("Error updating step:", error);
      this.showToast("Error", `Process error: ${this.reduceErrors(error)}`, "error");
      this.inProgressStep = null;
      this.isLoading = false;
    }
  }

  /**
   * PB Function
   *
   * Acknowledges PII verification when we verify the lead PII
   *
   * @param none
   * @returns void
   */
  // async handleAcknowledgePii() {
  //   this.isVerifyingPii = true;

  //   try {
  //     // No need to manually submit the form - the button is already type="submit"
  //     // The form's onsubmit and onsuccess events will handle the submission process

  //     // After form submission is handled by the form's events,
  //     // we just need to update the progress status to Completed
  //     const updated = await this.updateStepWithTimestamp(
  //       1,
  //       "Completed",
  //       "PII verification completed by agent"
  //     );

  //     // Update local progress data
  //     this.progress = JSON.parse(JSON.stringify(updated));

  //     // Set inProgressStep to null since we've completed the step
  //     this.inProgressStep = null;

  //     // Refresh the UI
  //     this.prepareStepMessages();
  //     this.calculateCurrentStep();

  //     // Show success toast
  //     this.showToast("Success", "PII verification completed successfully", "success");

  //     // Auto-progress to next step
  //     this.autoProgressToNextStep();
  //   } catch (error) {
  //     console.error("Error in PII verification:", error);
  //     this.showToast("Error", `Verification error: ${this.reduceErrors(error)}`, "error");
  //   } finally {
  //     this.isVerifyingPii = false;
  //     this.showPiiModal = false;
  //   }
  // }

  /**
   * Record Modal
   *
   * @TODO - Remove this function add it to a new folder, Rename
   *
   * Pulls current PII fields in the record and displays them for agent in step 1
   *
   * @param none
   * @returns {Promise} Promise returns the fields for the current record
   */
  fetchFields() {
    // Set a specific loading state for fields
    this.isFieldsLoading = true;

    return getModalFields({
      objectApiName: this.objectApiName,
      step: this.step,
      section: this.section
    })
      .then((result) => {
        this.allFields = result || [];
        console.log("Fetched fields:", JSON.stringify(this.allFields));

        this.leftFields = this.allFields
          .filter((field) => field.order % 2 !== 0)
          .map((field) => field.fieldApiName);

        this.rightFields = this.allFields
          .filter((field) => field.order % 2 === 0)
          .map((field) => field.fieldApiName);
      })
      .catch((error) => {
        console.error("Error fetching modal fields", error);
        this.showToast("Error", "Failed to load fields: " + this.reduceErrors(error), "error");
      })
      .finally(() => {
        this.isFieldsLoading = false;
      });
  }

  /**
   * DELETE
   *
   * @TODO - Remove this function, its not being used or reference in current implementation
   */
  openModal() {
    this.isModalOpen = true;
  }

  /**
   * DELETE
   *
   * @TODO - Remove, may not be used, double check as isModalOpen3 is used 9 times
   *
   */
  openModalStep3() {
    this.isModalOpen3 = true;
  }

  /**
   * PB Function
   *
   * Closes the Step 1 Verification PII modal
   *
   * @param none
   * @returns void
   */
  closeModal() {
    this.showPiiModal = false;
    this.isVerifyingPii = false;
  }

  /**
   * PB Function
   *
   * Closes Birthdate Verification modal
   *
   * @param none
   * @returns void
   */
  closeModalStep3() {
    this.isModalOpen3 = false;
  }

  /**
   * Record Modal
   *
   * Handles the successful response of updating what ever section is shown
   * In this case we close the modal and show a success toast for Step 1
   *
   * @param none
   * @returns void
   */
  async handleSuccess(event) {
    console.log("SUCCESS HANDLER CALLED - Step 1 PII Verification");
    try {
      // 1. Update step to completed
      const updated = await this.updateStepWithTimestamp(
        1,
        "Completed",
        "PII verification completed by agent"
      );

      // 2. Update local progress data
      this.progress = JSON.parse(JSON.stringify(updated));
      this.inProgressStep = null;

      // 3. Refresh the UI
      this.prepareStepMessages();
      this.calculateCurrentStep();

      // 4. Show success toast
      this.showToast("Success", "PII verification completed successfully", "success");

      // 5. Close modal
      this.closeModal();

      // 6. Auto-progress to next step
      this.autoProgressToNextStep();
    } catch (error) {
      console.error("Error completing PII verification:", error);
      this.showToast("Error", `Verification error: ${this.reduceErrors(error)}`, "error");
    } finally {
      this.isVerifyingPii = false;
    }
  }

  /**
   * Handle form errors (called if form submission fails)
   * @param {*} event
   */
  handleError(event) {
    console.log("ERROR HANDLER CALLED", event.detail);
    this.isVerifyingPii = false;
    console.error("Form submission error:", event.detail);
    this.showToast("Error", "Failed to save record: " + event.detail.message, "error");
  }

  /**
   * Record Modal
   *
   * Handles Birthdate Verification successful response
   *
   * @param none
   * @returns void
   */
  handleSuccessStep3() {
    // Close the modal temporarily
    this.closeModalStep3();

    // Re-verify birth dates after saving to check if the issue is fixed
    this.isLoading = true;

    // Add a short delay to ensure the record is refreshed
    setTimeout(() => {
      // Re-run the birth date verification
      reconcileBirthDatesUI({ leadId: this.recordId })
        .then((result) => {
          console.log("Birth date re-verification result:", result);
          if (result.status === "SUCCESS") {
            // Birth dates now match! Update step to completed
            return this.updateStepWithTimestamp(
              4,
              "Completed",
              `Birth Date Verification completed successfully${result.is_obo ? " (OBO Case)" : ""}`
            );
          } else {
            // Still have issues - reopen the modal with the current error
            this.dateErrorDetails = result;
            // Open the modal again to show the error
            this.isModalOpen3 = true;
            // Update step to Error
            return this.updateStepWithTimestamp(
              4, // Explicitly use step 4, not this.currentStep
              "Error",
              `Birth Date Verification failed: ${result.message}${result.is_obo ? " (OBO Case)" : ""}`
            );
          }
        })
        .then((updatedProgress) => {
          if (updatedProgress) {
            // Update local progress data
            this.progress = JSON.parse(JSON.stringify(updatedProgress));
            this.prepareStepMessages();
            this.calculateCurrentStep();

            // If verification is now successful, show success message
            if (updatedProgress.Step_4_Status__c === "Completed") {
              this.showToast(
                "Success",
                "Birth Date Verification completed successfully!",
                "success"
              );

              // REMOVE THIS LINE - this is what's causing the auto-progression
              // this.autoProgressToNextStep();

              // Instead, add a more informative toast message
              setTimeout(() => {
                console.log("Auto-progression disabled - user must manually proceed to next step");
              }, 1000);
            }
          }

          // Refresh record data regardless of outcome
          getRecordNotifyChange([{ recordId: this.recordId }]);
        })
        .catch((error) => {
          console.error("Error re-checking birth dates:", error);
          this.showToast(
            "Error",
            "Error verifying birth dates: " + this.reduceErrors(error),
            "error"
          );
          this.isSavingStep3 = false;
        })
        .finally(() => {
          this.isLoading = false;
        });
    }, 1000); // 1 second delay to ensure record is refreshed
  }

  /**
   * Record Modal
   *
   * @TODO - Add Logic to show loaders and disble buttons here
   * Handles the submission of the record modal
   *
   * @param {*} event
   * @returns void
   */
  handleSubmit(event) {
    // Don't call preventDefault() - let the form handle submission normally
    this.isVerifyingPii = true; // Show loading state

    // Add logging but no timeout
    console.log("Form submission started:", new Date().toISOString());
    console.log("Submitting fields:", event.detail.fields);
  }

  /**
   * Lexis Nexis
   *
   * This function will reduce and check for errors during person search polling
   *
   * @param {*} searchResult
   * @returns
   */
  getErrorsFromSearchResult(searchResult) {
    const errors = [];

    if (searchResult.error && searchResult.error.includes("Missing required fields")) {
      errors.push("Missing Required Lead Fields");

      // Extract the missing field names
      const fieldMatch = searchResult.error.match(/Missing required fields: (.*)/);
      if (fieldMatch && fieldMatch[1]) {
        const fields = fieldMatch[1].split(", ");
        fields.forEach((field) => {
          errors.push(`Missing: ${field}`);
        });
      }
    } else {
      errors.push("Person Search Failed");

      // Check for specific API errors
      if (searchResult.statusCode && searchResult.statusCode !== 200) {
        errors.push(`API Status: ${searchResult.statusCode}`);
      }

      // Extract any data issues
      const data = searchResult.extractedData;
      if (data) {
        if (data.criminal_search_count > 0) {
          errors.push("Criminal Records Found");
        }
        if (data.phone_counts === 0) {
          errors.push("Phone Verification Failed");
        }
        if (data.ssn_count === 0) {
          errors.push("SSN Verification Failed");
        }
      }
    }

    return errors.length ? errors : ["Verification Process Error"];
  }

  /**
   * Utils
   *
   * This function creates a toast using given params
   *
   * @param {string} title
   * @param {string} message
   * @param {string} variant
   */
  showToast(title, message, variant) {
    const evt = new ShowToastEvent({
      title: title,
      message: message,
      variant: variant
    });
    this.dispatchEvent(evt);
  }

  /**
   * Utils
   *
   * This function will truncate errors into readable messages
   *
   * @param {*} error
   * @returns {string} Reduced error message
   */
  reduceErrors(error) {
    if (typeof error === "string") {
      return error;
    }

    if (Array.isArray(error) && error.length > 0) {
      return error[0].message;
    }

    if (error.body) {
      if (typeof error.body.message === "string") {
        return error.body.message;
      }

      if (Array.isArray(error.body.output.errors) && error.body.output.errors.length > 0) {
        return error.body.output.errors[0].message;
      }
    }

    return JSON.stringify(error);
  }

  /**
   * Utils
   *
   * Checks if the field has value at any point
   *
   * @param {string} field
   * @returns {boolean} if the field has a value
   */
  hasValue(field) {
    return field && field.value !== null && field.value !== undefined && field.value !== "";
  }

  /**
   * Record Modal
   *
   * Checks if all the fields needed in the PII or lead contact Section are field.
   *
   * @param none
   * @returns {boolean} - true if all present, false is any missing
   */
  checkLeadPIIFields() {
    this.missingFields = [];
    if (this.leadData && this.leadData.fields) {
      const fields = this.leadData.fields;
      if (!this.hasValue(fields[NAME_FIELD.fieldApiName])) this.missingFields.push("Name");
      if (!this.hasValue(fields[FIRST_NAME_FIELD.fieldApiName]))
        this.missingFields.push("First Name");
      if (!this.hasValue(fields[LAST_NAME_FIELD.fieldApiName]))
        this.missingFields.push("Last Name");
      if (!this.hasValue(fields[GENDER_FIELD.fieldApiName])) this.missingFields.push("Gender");
      if (!this.hasValue(fields[BIRTH_DATE_FIELD.fieldApiName]))
        this.missingFields.push("Birth Date");
      if (!this.hasValue(fields[STREET_FIELD.fieldApiName])) this.missingFields.push("Street");
      if (!this.hasValue(fields[CITY_FIELD.fieldApiName])) this.missingFields.push("City");
      if (!this.hasValue(fields[STATE_FIELD.fieldApiName])) this.missingFields.push("State");
      if (!this.hasValue(fields[ZIP_CODE_FIELD.fieldApiName])) this.missingFields.push("Zip Code");
    }
    if (this.missingFields.length > 0) {
      this.showRequiredFieldsModal = true;
      return false;
    }
    return true;
  }

  handleCloseRequiredFieldsModal() {
    this.showRequiredFieldsModal = false;
  }

  // Add these properties to store initial VIS values
  initialVisUniqueId = null;
  initialVisFirstName = null;
  initialVisLastName = null;
  initialVisSSN = null;
  initialVisGender = null;
  initialVisZipCodeList = null;
  initialVisDOB = null;

  // Real-time Event Subscription Properties

  handleSubscribe() {
    // Callback function that will be invoked on every event.
    const messageCallback = (response) => {
      console.log("New message received from webhook event: ", JSON.stringify(response));
      const payload = response.data.payload;

      // IMPORTANT: We only care about events for the record we are currently viewing.
      if (payload.LeadId__c === this.recordId) {
        console.log(`Event received for this record (${this.recordId}). Processing success...`);
        this.handleHipaaSignedSuccess();
      }
    };

    // Invoke subscribe method of empApi.
    subscribe(this.channelName, -1, messageCallback).then((response) => {
      // Response contains the subscription object. We save it so we can unsubscribe later.
      console.log("Successfully subscribed to channel: ", JSON.stringify(response.channel));
      this.subscription = response;
    });

    // It's a best practice to also handle connection errors.
    onError((error) => {
      console.error("Streaming API error: ", JSON.stringify(error));
      // You could add a toast message here if you want to notify the user of a connection issue.
    });
  }

  // In ProgressBar.js

  handleUnsubscribe() {
    // Invoke unsubscribe method of empApi to prevent memory leaks.
    unsubscribe(this.subscription, (response) => {
      console.log("Unsubscribed from channel: ", response.subscription);
      // Add this line to clear the object reference
      this.subscription = {};
    });
  }

  // async handleHipaaSignedSuccess() {
  //   // GUARD CLAUSE
  //   // If the step is already completed, do nothing. This prevents race conditions.
  //   if (this.progress && this.progress.Step_6_Status__c === "Completed") {
  //     console.log("Step 6 is already complete. Ignoring duplicate event.");
  //     return;
  //   }

  //   const result = await checkForSignedHIPAAforBothDoc({
  //     leadId: this.recordId,
  //     docTitle1: "Patient Authorization Form -",
  //     docTitle2: "HIPAA and Questionnaire (C) -"
  //   });

  //   if (!result.found && result.has('documentTitle1')) {
  //     this.showToast(
  //       "Success",
  //       result.documentTitle1 +" forms signed! Proceeding to next step.",
  //       "success"
  //     );
  //   }
  //   else if (result.found){
  //     this.showToast("Success", "Authorization & HIPAA Questionnaire Forms has been signed!", "success");

  //     // Update the step status to 'Completed'
  //     await this.updateStepWithTimestamp(
  //       6, // Hardcoding Step 6 for clarity
  //       "Completed",
  //       "Patient Authorization Form completed (Real-time Platform Event)."
  //     );

  //     // Hide the authorization buttons
  //     this.showAuthButtons = false;

  //   // REFRESH THE PAGE AND RELATED LISTS
  //     console.log("Refreshing UI to show the new file...");
  //     getRecordNotifyChange([{ recordId: this.recordId }]);
  //   }

  //   try {
  //     eval("$A.get('e.force:refreshView').fire();");
  //   } catch (e) {
  //     console.warn(
  //       "force:refreshView is not available in this context. File list may not refresh automatically."
  //     );
  //   }

  //   // Refresh the component's state and UI
  //   await this.loadProgress();

  //   // Automatically advance to the next step's button
    // this.autoProgressToNextStep();
  // }
  async handleHipaaSignedSuccess() {
    // GUARD CLAUSE: If Step 6 already completed, ignore duplicate events
    if (this.progress && this.progress.Step_6_Status__c === "Completed") {
      console.log("Step 6 is already complete. Ignoring duplicate event.");
      return;
    }

    // Check for both signed documents
    const result = await checkForSignedHIPAAforBothDoc({
      leadId: this.recordId,
      docTitle1: "Patient Authorization Form -",
      docTitle2: "HIPAA and Questionnaire (C) -"
    });

    // Both documents signed — complete Step 6
    if (result.found) {
      await this.updateStepWithTimestamp(
        6,
        "Completed",
        "Patient Authorization & HIPAA Questionnaire complete. Both documents signed "
      );

      this.showAuthButtons = false;

      this.showToast(
        "Success",
        "Both Patient Authorization & HIPAA Questionnaire forms signed! Proceeding to next step.",
        "success"
      );

      console.log("Refreshing UI to show the new files...");
      getRecordNotifyChange([{ recordId: this.recordId }]);

    } else {
      // Only one document signed — show info toast **once per document**
      if (result.documentTitle1 && !this.notifiedSignedDocs.has(result.documentTitle1)) {
        this.showToast(
          "Info",
          `${result.documentTitle1} signed. Waiting for the other document...`,
          "info"
        );
        this.notifiedSignedDocs.add(result.documentTitle1);
      }

      if (result.documentTitle2 && !this.notifiedSignedDocs.has(result.documentTitle2)) {
        this.showToast(
          "Info",
          `${result.documentTitle2} signed. Waiting for the other document...`,
          "info"
        );
        this.notifiedSignedDocs.add(result.documentTitle2);
      }
    }
    //  else if (result.documentTitle1 || result.documentTitle2) {
    //     // Only one document signed — show info toast, wait for the other
    //     const signedDoc = result.documentTitle1 ? result.documentTitle1 : result.documentTitle2;
    //     this.showToast(
    //         "Info",
    //         `${signedDoc} signed. Waiting for the other document...`,
    //         "info"
    //     );
    // }

    try {
      eval("$A.get('e.force:refreshView').fire();");
    } catch (e) {
      console.warn("force:refreshView is not available in this context. File list may not refresh automatically.");
    }

    // Refresh the component's state and UI
    await this.loadProgress();

    // Automatically advance to Step 7 if both docs signed
    if (result.found) {
      this.autoProgressToNextStep();
    }
  }



  // Person Search Polling to capture initial VIS values
  async startPersonSearchPolling() {
    // Reset polling state
    this.personSearchPollingAttempts = 0;
    if (this.personSearchPollingTimeoutId) {
      clearTimeout(this.personSearchPollingTimeoutId);
    }

    console.log("Starting Person Search polling...");

    // Ensure progress is loaded
    if (!this.progress) {
      await this.loadProgress();
    }

    // Start polling immediately - no need to capture initial values
    await this.pollForPersonSearchResult();
  }

  // In the pollForPersonSearchResult method, remove the currentPersonSearchCompleted logic
  async pollForPersonSearchResult() {
    const poll = async () => {
      try {
        this.personSearchPollingAttempts += 1;
        console.log(
          `Person Search polling attempt ${this.personSearchPollingAttempts}/${this.maxPersonSearchPollingAttempts}`
        );

        // Trigger wire refresh to get latest Lead data
        getRecordNotifyChange([{ recordId: this.recordId }]);

        if (this._wiredLeadResult) {
          await refreshApex(this._wiredLeadResult);
        }

        await new Promise((resolve) => setTimeout(resolve, 1000));

        const currentStatus = this.progress?.Step_3_Status__c;
        const currentNotes = this.progress?.Step_3_Notes__c || "";
        const leadStatus = this.leadData?.fields?.Status?.value;

        console.log(`Current Progress Status: ${currentStatus}`);
        console.log(`Current Lead Status: ${leadStatus}`);

        // FIXED: Check ONLY Lead status for KYC Pending, not notes content
        // This ensures we don't show the warning again after status is changed
        if (
          leadStatus === "Background Check Pending" || // With space
          leadStatus === "Background_Check_Pending" // With underscore
        ) {
          console.log(
            "Background Check Pending detected - Background verification requires admin review"
          );

          // Don't override the status set by the backend (which is now "In Progress")
          // Just update the UI to reflect that admin intervention is needed

          this.showToast(
            "Warning",
            "Background verification requires admin review. " +
            (currentNotes || "Please contact administrator."),
            "warning"
          );

          this.isLoading = false;
          this.inProgressStep = null;
          await this.loadProgress(); // Single call
          return;
        }

        // Get current VIS field values
        const currentVisUniqueId = this.leadData?.fields?.[VIS_UNIQUE_ID_FIELD.fieldApiName]?.value;

        // SUCCESS CASE 1: Progress status shows "Completed"
        if (currentStatus === "Completed") {
          console.log("Person Search completed successfully - Progress status is Completed");

          // OPTIMIZED: Only ONE loadProgress call with delay
          console.log("Waiting for SSN flags to be saved to Progress record...");
          await new Promise((resolve) => setTimeout(resolve, 3000));
          await this.loadProgress(); // Single call instead of 3

          console.log("Progress refreshed - SSN flags should now be visible");
          console.log("Current SSN flags:", this.progress?.ssn_check_flags__c);

          this.showToast("Success", "Person Search completed successfully", "success");
          this.isLoading = false;
          this.inProgressStep = null;
          this.autoProgressToNextStep();
          return;
        }

        // SUCCESS CASE 2: VIS unique_id is populated
        if (currentVisUniqueId) {
          console.log("Person Search completed successfully - VIS unique_id populated");

          await this.updateStepWithTimestamp(
            this.currentStep,
            "Completed",
            "Person Search completed successfully, Required VIS Fields have been Updated."
          );

          // OPTIMIZED: Only ONE loadProgress call with delay
          console.log("Waiting for SSN flags to be saved to Progress record...");
          await new Promise((resolve) => setTimeout(resolve, 3000));
          await this.loadProgress(); // Single call instead of 3

          console.log("Progress refreshed - SSN flags should now be visible");
          console.log("Current SSN flags:", this.progress?.ssn_check_flags__c);

          this.showToast("Success", "Person Search completed successfully", "success");
          this.isLoading = false;
          this.inProgressStep = null;
          this.autoProgressToNextStep();
          return;
        }

        // ERROR CASE: Progress status shows Error
        if (currentStatus === "Error") {
          console.log("Person Search failed with error status");
          this.showToast("Error", currentNotes || "Person Search failed.", "error");
          this.isLoading = false;
          this.inProgressStep = null;
          await this.loadProgress(); // Single call
          return;
        }

        // Continue polling if still "In Progress" and under max attempts
        // FIXED: Remove duplicate KYC Pending check since we already checked leadStatus above
        // This was causing the warning to appear twice even after status was changed

        // Otherwise continue polling for normal "In Progress" status
        if (this.personSearchPollingAttempts < this.maxPersonSearchPollingAttempts) {
          console.log(
            `Still in progress, waiting ${this.personSearchPollingDelay / 1000} seconds...`
          );
          this.personSearchPollingTimeoutId = setTimeout(poll, this.personSearchPollingDelay);
        } else {
          // Max polling attempts reached
          console.log("Max Person Search polling attempts reached");

          if (currentVisUniqueId) {
            console.log("Completing Person Search despite max attempts reached");
            await this.updateStepWithTimestamp(
              this.currentStep,
              "Completed",
              "Person Search completed after maximum polling attempts."
            );
            await this.loadProgress(); // Single call
            this.showToast("Success", "Person Search completed successfully", "success");
            this.autoProgressToNextStep();
          } else {
            this.showToast(
              "Warning",
              "Person Search is still processing. The page will update when complete.",
              "warning"
            );
          }

          this.isLoading = false;
          this.inProgressStep = null;
        }
      } catch (error) {
        console.error("Error during Person Search polling:", error);
        this.showToast("Error", "Error while checking Person Search status", "error");
        this.isLoading = false;
        this.inProgressStep = null;
      }
    };

    await poll();
  }

  handleCloseErrorModal() {
    // this.showErrorModal = false;
    this.errorList = [];
  }

  // Birth date reconciliation modal handlers
  handleCloseDateMissingModal() {
    this.showDateMissingModal = false;
    getRecordNotifyChange([{ recordId: this.recordId }]);
  }

  handleCloseDateMismatchModal() {
    this.showDateMismatchModal = false;
    getRecordNotifyChange([{ recordId: this.recordId }]);
  }

  handleCloseVisDateMismatchModal() {
    this.showVisDateMismatchModal = false;
    getRecordNotifyChange([{ recordId: this.recordId }]);
  }

  /**
   * Check if medical verification buttons should be shown based on Step 4 status
   * This ensures buttons persist after page refresh if Step 4 is in progress
   */
  checkMedicalVerificationButtonsState() {
    if (
      this.progress &&
      ["In Progress", "Completed", "Error"].includes(this.progress.Step_7_Status__c)
    ) {
      this.showMedicalVerificationButtons = true;
      console.log("Step 7 is in progress - showing medical verification buttons");
    } else {
      this.showMedicalVerificationButtons = false;
    }
  }

  /**
   * Check medical records result when lead data changes and process if needed
   */
  async checkMedicalRecordsOnDataChange() {
    // Only run if we have progress data and Step 7 is in progress
    if (!this.progress || this.progress.Step_7_Status__c !== "In Progress") {
      return;
    }

    const medicalResult = this.leadData?.fields?.[MEDICAL_RECORDS_RESULT_FIELD.fieldApiName]?.value;
    const irixCaseId = this.leadData?.fields?.[IRIX_CASE_ID_FIELD.fieldApiName]?.value;

    // Check if we've already processed this exact result
    if (medicalResult && medicalResult === this.lastProcessedMedicalResult) {
      console.log("Medical result already processed, skipping:", medicalResult);
      return;
    }

    // Only process if medical result is present and we haven't already processed it
    if (medicalResult && irixCaseId) {
      console.log("New medical records result detected:", medicalResult);

      // Store the result to prevent reprocessing
      this.lastProcessedMedicalResult = medicalResult;

      // Add a small delay to ensure all data is loaded
      setTimeout(() => {
        this.handleMedicalRecordsResult();
      }, 500);
    }
  }

  /**
   * Auto-progress to the next available step after current step completes
   */
  autoProgressToNextStep() {
    // Small delay to ensure UI updates first
    setTimeout(() => {
      if (this.currentStep < 8 && !this.buttonDisabled) {
        //this.showToast("Info", `Ready for ${this.getLabelForStep(this.currentStep)}`, "info");
      }
    }, 1000);
  }

  /**
   * Step 4 - Birth Date Verification
   * Verifies birth date matching between Lead and Person Search results using reconcileBirthDatesUI
   */
  // Update the fetchFieldsStep4 method
  fetchFieldsStep4() {
    this.isFieldsLoading = true;

    // Clear existing fields first
    this.allFields = [];
    this.leftFields = [];
    this.rightFields = [];

    return getModalFieldsStep3({
      objectApiName: this.objectApiName || "Lead",
      step: 4, // Always use step 4 for this modal
      section: "Birth Dates",
      leadId: this.recordId
    })
      .then((result) => {
        console.log("Fetched birth date fields:", JSON.stringify(result));

        if (!result || result.length === 0) {
          console.error("No fields returned for birth date verification");
          this.showToast("Error", "Failed to load birthdate fields: No fields found", "error");
          return;
        }

        this.allFields = result;

        // Determine if this is an OBO case based on the returned fields
        const hasOboField = result.some((field) => field.fieldApiName === "OBO_Birth_Date__c");
        this.isOboCase = hasOboField;
        console.log("OBO Case detected:", this.isOboCase);

        // Split fields into left and right columns
        this.leftFields = this.allFields
          .filter((field) => field.order % 2 !== 0)
          .map((field) => field.fieldApiName);

        this.rightFields = this.allFields
          .filter((field) => field.order % 2 === 0)
          .map((field) => field.fieldApiName);

        console.log("Left fields:", this.leftFields);
        console.log("Right fields:", this.rightFields);

        // Add a class to the modal based on OBO status for styling if needed
        if (this.isOboCase) {
          const modalElement = this.template.querySelector(".birthdate-modal");
          if (modalElement) {
            modalElement.classList.add("obo-case-modal");
          }
        }
      })
      .catch((error) => {
        console.error("Error fetching modal fields for birthdate check:", error);
        this.showToast(
          "Error",
          "Failed to load birthdate fields: " + this.reduceErrors(error),
          "error"
        );
      })
      .finally(() => {
        this.isFieldsLoading = false;
      });
  }

  /**
   * Step 6 - Patient Authorization
   * Authorizes the release of medical information
   */
  async handleStep6PatientAuthorizationForm() {
    this.isLoading = true;
    // Check if Criminal check failed - prevent Step 4 from running
    if (this.criminalCheckFailed) {
      this.showToast(
        "Error",
        "Cannot proceed to Step 4 - Criminal check failed in Step 5.",
        "error"
      );
      return;
    }
    try {
      // Mark Step 6 as completed and move to Step 7
      await this.updateStepWithTimestamp(
        //this.currentStep,
        6,
        "In Progress",
        "Medical Authorization started - Use authorization buttons below to send HIPAA form"
      );

      await this.loadProgress();

      //this.progress = JSON.parse(JSON.stringify(updated));
      //this.prepareStepMessages();
      //this.calculateCurrentStep();
      // Show the new button
      this.showAuthButtons = true; // Hide medical verification buttons
      this.showToast(
        "Info",
        "Medical Authorization started. Use the buttons below to send the HIPAA form.",
        "info"
      );
    } catch (error) {
      console.error("Error in Step 6:", error);
      await this.updateStepWithTimestamp(
        //this.currentStep,
        6,
        "Error",
        `Medical Authorization failed: ${this.reduceErrors(error)}`
      );
      this.showToast("Error", `Medical Authorization failed: ${this.reduceErrors(error)}`, "error");
      await this.loadProgress();
    } finally {
      this.isLoading = false;
      this.inProgressStep = null;
    }
  }

  /**
   * Step 5 - Medical Record Verification (Final Step)
   * Verifies medical records for the client
   */
  async handleStep7MedicalVerification() {
    if (this.isLoading) return;

    try {
      this.isLoading = true;
      this.inProgressStep = this.currentStep;

      // Check if we have the required vis_unique_id from Step 2
      if (!this.leadData?.fields?.[VIS_UNIQUE_ID_FIELD.fieldApiName]?.value) {
        throw new Error("Missing unique ID from Person Search. Please complete Step 2 first.");
      }

      // Reset last processed result to allow reprocessing
      this.lastProcessedMedicalResult = null;

      // Mark step as in progress with timestamp
      //const updated = await this.updateStepWithTimestamp(
      await this.updateStepWithTimestamp(
        this.currentStep,
        "In Progress",
        "Medical Record Verification started - Use Create Case and Check Case buttons below"
      );

      await this.loadProgress();
      // this.progress = JSON.parse(JSON.stringify(updated));
      // this.prepareStepMessages();
      // this.calculateCurrentStep();

      // Show medical verification buttons
      this.showMedicalVerificationButtons = true;

      this.showToast(
        "Info",
        "Medical Record Verification started. Use the buttons below to proceed.",
        "info"
      );
    } catch (error) {
      console.error("Error in Step 4:", error);
      await this.updateStepWithTimestamp(
        this.currentStep,
        "Error",
        `Medical Record Verification failed: ${this.reduceErrors(error)}`
      );
      this.showToast(
        "Error",
        `Medical Record Verification failed: ${this.reduceErrors(error)}`,
        "error"
      );
      await this.loadProgress();
    } finally {
      this.isLoading = false;
      this.inProgressStep = null;
    }
  }

  /**
   * Step 1 - PII Verification
   * Opens the PII verification modal for the current Lead record
   * This is now handled by the handleSuccess method after form submission
   */
  async handleStep1PiiVerification() {
    // First click - show the PII verification modal
    this.isLoading = true; // Show loading immediately

    // Set parameters for modal
    this.objectApiName = "Lead";
    this.step = 1;
    this.section = "Lead Contact Information";

    // UPDATED: First update step status with timestamp and note
    const updated = await this.updateStepWithTimestamp(
      this.currentStep,
      "In Progress",
      "PII verification started by agent" // Consistent with completion note style
    );

    // Update progress with the result from updateStepWithTimestamp
    this.progress = JSON.parse(JSON.stringify(updated));

    // Set in progress step
    this.inProgressStep = 1;

    // Refresh the UI
    this.prepareStepMessages();
    this.calculateCurrentStep();

    // Show the modal with loading indicator
    this.showPiiModal = true;

    // Fetch fields with loading state
    await this.fetchFields();

    this.isLoading = false;
  }

  /**
   * Step 2 - KYC Verification
   * Initiates the KYC verification process for the current Lead record
   */
  async handleStep2KycVerification() {
    this.isLoading = true;
    this.inProgressStep = 2;

    // Final KYC Result
    let result;

    try {
      // Update step status to In Progress first
      await this.updateStepWithTimestamp(
        this.currentStep,
        "In Progress",
        "Starting KYC verification process..."
      );

      // Update the UI to show the step is in progress
      await this.loadProgress();

      // Call the KYC verification method
      result = await kycVerification({ recordId: this.recordId });

      console.log("KYC verification result:", result);

      if (result.success) {
        // Success - KYC process initiated
        this.showToast("Info", "KYC verification process initiated successfully", "info");

        // Start polling for MongoDB field updates
        this.startKycPolling();
      } else {
        // Error occurred
        const errorMessage = result.error || "Unknown error occurred during KYC verification";
        this.showToast("Error", `KYC verification failed: ${errorMessage}`, "error");

        // Update step status to Error
        await this.updateStepWithTimestamp(
          this.currentStep,
          "Error",
          `KYC verification failed: ${errorMessage}`
        );

        // Refresh the progress data
        await this.loadProgress();
      }
    } catch (error) {
      console.error("Error in KYC verification:", error);

      // Update step status to Error
      await this.updateStepWithTimestamp(
        this.currentStep,
        "Error",
        `KYC verification error: ${this.reduceErrors(error)}`
      );

      this.showToast("Error", `KYC verification failed: ${this.reduceErrors(error)}`, "error");

      await this.loadProgress();
    } finally {
      // Don't set isLoading = false here, leave it until polling completes
      // This prevents user from clicking again while processing
      if (!result?.success) {
        this.isLoading = false;
        this.inProgressStep = null;
      }
    }
  }

  /**
   * Step 3 - Person Search
   * Polls the progress record until Person Search completes or fails
   * Uses both getRecordNotifyChange and refreshApex for maximum reliability
   * Also checks Lead.Status for "Background Check Pending" to halt polling if admin review needed
   */
  async handleStep3PersonSearch() {
    this.isLoading = true;
    this.inProgressStep = this.currentStep;

    let result;

    // Check required fields before proceeding
    if (!this.checkLeadPIIFields()) {
      // Modal will show, do not proceed
      this.isLoading = false;
      this.inProgressStep = null;
      return;
    }

    try {
      // 1. Call the updated personSearch method
      result = await personSearch({ recordId: this.recordId });

      if (result.success) {
        // Success - Person Search initiated
        this.showToast("Info", "Person Search process initiated successfully", "info");

        // Start polling for completion
        this.startPersonSearchPolling();
      } else {
        // Error occurred
        const errorMessage = result.error || "Unknown error occurred during Person Search";
        this.showToast("Error", `Person Search failed: ${errorMessage}`, "error");

        // Update step status to Error
        await this.updateStepWithTimestamp(
          this.currentStep,
          "Error",
          `Person Search failed: ${errorMessage}`
        );
        await this.loadProgress();
      }
    } catch (error) {
      console.error("Error in Person Search:", error);

      // Update step status to Error
      await this.updateStepWithTimestamp(
        this.currentStep,
        "Error",
        `Person Search error: ${this.reduceErrors(error)}`
      );

      this.showToast("Error", `Person Search failed: ${this.reduceErrors(error)}`, "error");
      await this.loadProgress();
    } finally {
      // Don't set isLoading = false here, leave it until polling completes
      if (!result?.success) {
        this.isLoading = false;
        this.inProgressStep = null;
      }
    }
  }

  /**
   * Step 5 - ID Fraud & Criminal Search
   * Polls the progress records from the ID Fraud and Criminal Search until complete or fails
   * uses both getRecordNotifyChange and refreshApex for maximum reliability
   *
   */
  async handleStep5IdFraudAndCriminalSearch() {
    this.isLoading = true;
    this.inProgressStep = 5;

    let result;

    try {
      // Check if we have the required vis_unique_id from Step 3
      if (!this.leadData?.fields?.[VIS_UNIQUE_ID_FIELD.fieldApiName]?.value) {
        throw new Error("Missing unique ID from Person Search. Please complete Step 3 first.");
      }

      // Check current MongoDB status message to see if verification already completed
      const currentMongoStatusMessage =
        this.leadData?.fields?.[MONGO_STATUS_MESSAGE_FIELD.fieldApiName]?.value || "";

      // Enhanced list of completion phrases to detect both regular and OBO cases
      const completionPhrases = [
        // Standard completion phrases
        "id fraud and criminal checks completed",
        "id fraud check completed",
        "criminal check completed",

        // OBO case specific phrases
        "id fraud and criminal checks completed (obo)",
        "id fraud check completed. criminal check completed",

        // Generic phrases that also indicate completion
        "verification processed",
        "obo case processed"
      ];

      const alreadyCompleted = completionPhrases.some(
        (phrase) =>
          currentMongoStatusMessage &&
          currentMongoStatusMessage.toLowerCase().includes(phrase.toLowerCase())
      );

      // Detect OBO case from the message
      const isOboCase =
        currentMongoStatusMessage && currentMongoStatusMessage.toLowerCase().includes("obo");

      if (alreadyCompleted) {
        console.log("ID Fraud verification already completed according to status message");
        console.log("Is OBO case:", isOboCase);

        // Update step status directly to Completed with appropriate message
        const completionMessage = isOboCase
          ? "ID Fraud and Criminal Search previously completed (OBO Case). Status: " +
          currentMongoStatusMessage
          : "ID Fraud and Criminal Search previously completed. Status: " +
          currentMongoStatusMessage;

        await this.updateStepWithTimestamp(this.currentStep, "Completed", completionMessage);

        // Update UI
        await this.loadProgress();

        // Show appropriate success message
        this.showToast(
          "Success",
          `ID Fraud and Criminal verification already completed${isOboCase ? " (OBO Case)" : ""}`,
          "success"
        );

        this.isLoading = false;
        this.inProgressStep = null;

        // Progress to next step
        this.autoProgressToNextStep();
        return;
      }

      // Update step status to In Progress first
      await this.updateStepWithTimestamp(
        this.currentStep,
        "In Progress",
        "Starting ID Fraud and Criminal verification process..."
      );

      // Update the UI to show the step is in progress
      await this.loadProgress();

      // Call the ID Fraud and Criminal verification method
      result = await idFraudAndCriminalVerification({ recordId: this.recordId });

      console.log("ID Fraud and Criminal verification result:", result);

      if (result.success) {
        // Success - ID Fraud and Criminal process initiated
        this.showToast(
          "Info",
          "ID Fraud and Criminal verification process initiated successfully",
          "info"
        );

        // Start polling for MongoDB field updates
        this.startIdFraudPolling();
      } else {
        // Error occurred
        const errorMessage =
          result.error || "Unknown error occurred during ID Fraud and Criminal verification";
        this.showToast(
          "Error",
          `ID Fraud and Criminal verification failed: ${errorMessage}`,
          "error"
        );

        // Update step status to Error
        await this.updateStepWithTimestamp(
          this.currentStep,
          "Error",
          `ID Fraud and Criminal verification failed: ${errorMessage}`
        );

        // Refresh the progress data
        await this.loadProgress();
      }
    } catch (error) {
      console.error("Error in ID Fraud and Criminal verification:", error);

      // Update step status to Error
      await this.updateStepWithTimestamp(
        this.currentStep,
        "Error",
        `ID Fraud and Criminal verification error: ${this.reduceErrors(error)}`
      );

      this.showToast(
        "Error",
        `ID Fraud and Criminal verification failed: ${this.reduceErrors(error)}`,
        "error"
      );

      await this.loadProgress();
    } finally {
      // Don't set isLoading = false here, leave it until polling completes
      if (!result?.success) {
        this.isLoading = false;
        this.inProgressStep = null;
      }
    }
  }

  // Add these properties with your other polling variables
  idFraudPollingAttempts = 0;
  maxIdFraudPollingAttempts = 20;
  idFraudPollingDelay = 3000;
  idFraudPollingTimeoutId = null;

  // Add these properties to store initial MongoDB values for Step 5
  initialStep5MongoStatusMessage = null;

  // Add these properties to your class
  kycPollingAttempts = 0;
  maxKycPollingAttempts = 20;
  kycPollingDelay = 3000;
  kycPollingTimeoutId = null;

  // Add this new method for KYC field polling
  // Add these properties to store initial values
  initialMongoId = null;
  initialMongoComplianceId = null;
  initialMongoStatusMessage = null;

  // Poll for KYC Verification to get final values
  async startKycPolling() {
    // Reset polling state
    this.kycPollingAttempts = 0;
    if (this.kycPollingTimeoutId) {
      clearTimeout(this.kycPollingTimeoutId);
    }

    // Capture initial values before starting polling
    this.initialMongoId = this.leadData?.fields?.[MONGO_ID_FIELD.fieldApiName]?.value;
    this.initialMongoComplianceId =
      this.leadData?.fields?.[MONGO_COMPLIANCE_ID_FIELD.fieldApiName]?.value;
    this.initialMongoStatusMessage =
      this.leadData?.fields?.[MONGO_STATUS_MESSAGE_FIELD.fieldApiName]?.value;

    console.log("Initial MongoDB values:");
    console.log("- mongo_id__c:", this.initialMongoId);
    console.log("- mongo_compliance_id__c:", this.initialMongoComplianceId);
    console.log("- mongo_status_message__c:", this.initialMongoStatusMessage);

    // Start polling
    await this.pollKycFields();
  }

  /**
   * Poll for KYC field updates on the Lead record
   * Uses both getRecordNotifyChange and refreshApex for maximum reliability
   * @returns {Promise<void>}
   */
  async pollKycFields() {
    try {
      this.kycPollingAttempts++;
      console.log(`KYC polling attempt ${this.kycPollingAttempts}/${this.maxKycPollingAttempts}`);

      // Use both methods for maximum reliability
      getRecordNotifyChange([{ recordId: this.recordId }]);

      // Force server refresh
      if (this._wiredLeadResult) {
        await refreshApex(this._wiredLeadResult);
      }

      // Longer delay to ensure async update completes
      await new Promise((resolve) => setTimeout(resolve, 2000));

      // Get current values
      const mongoId = this.leadData?.fields?.[MONGO_ID_FIELD.fieldApiName]?.value;
      const mongoComplianceId =
        this.leadData?.fields?.[MONGO_COMPLIANCE_ID_FIELD.fieldApiName]?.value;
      const mongoStatusMessage =
        this.leadData?.fields?.[MONGO_STATUS_MESSAGE_FIELD.fieldApiName]?.value;

      console.log("Current MongoDB values:");
      console.log("- mongo_id__c:", mongoId);
      console.log("- mongo_compliance_id__c:", mongoComplianceId);
      console.log("- mongo_status_message__c:", mongoStatusMessage);

      // Complete if we have both required MongoDB IDs
      if (mongoId && mongoComplianceId) {
        console.log("MongoDB fields populated - KYC verification complete");

        // Update step status to Completed
        await this.updateStepWithTimestamp(
          this.currentStep,
          "Completed",
          "KYC verification has been successfully completed."
        );

        // OPTIMIZED: Only ONE loadProgress call with delay
        console.log("Waiting for KYC flags to be saved to Progress record...");
        await new Promise((resolve) => setTimeout(resolve, 3000));
        await this.loadProgress(); // Single call instead of 3

        console.log("Progress refreshed - KYC flags should now be visible");
        console.log("Current KYC flags:", this.progress?.kyc_check_flags__c);

        // Show success toast with status message
        this.showToast("Success", `KYC Status: ${mongoStatusMessage || "Complete"}`, "success");

        // End loading state
        this.isLoading = false;
        this.inProgressStep = null;

        // Auto-progress to next step
        this.autoProgressToNextStep();
        return; // End polling
      }

      // Continue polling if under max attempts
      if (this.kycPollingAttempts < this.maxKycPollingAttempts) {
        this.kycPollingTimeoutId = setTimeout(() => this.pollKycFields(), this.kycPollingDelay);
      } else {
        // Max attempts reached
        console.log("Max KYC polling attempts reached");

        // If we have the MongoDB IDs but reached max attempts, still complete the step
        if (mongoId && mongoComplianceId) {
          console.log("Completing KYC verification despite max attempts reached");

          await this.updateStepWithTimestamp(
            this.currentStep,
            "Completed",
            "KYC verification completed after maximum polling attempts."
          );

          // OPTIMIZED: Only one loadProgress call
          await this.loadProgress();

          this.showToast("Success", `KYC Status: ${mongoStatusMessage || "Complete"}`, "success");
          this.autoProgressToNextStep();
        } else {
          this.showToast(
            "Warning",
            "KYC verification is still processing. The page will update when complete.",
            "warning"
          );
        }

        // End loading state
        this.isLoading = false;
        this.inProgressStep = null;
      }
    } catch (error) {
      console.error("Error during KYC polling:", error);
      this.isLoading = false;
      this.inProgressStep = null;
    }
  }

  // Start polling for ID Fraud and Criminal field updates
  async startIdFraudPolling() {
    // Reset polling state
    this.idFraudPollingAttempts = 0;
    if (this.idFraudPollingTimeoutId) {
      clearTimeout(this.idFraudPollingTimeoutId);
    }

    console.log("Starting ID Fraud polling process...");

    // Refresh data before capturing initial state
    getRecordNotifyChange([{ recordId: this.recordId }]);
    if (this._wiredLeadResult) {
      await refreshApex(this._wiredLeadResult);
    } else {
      console.log("Warning: No wired lead result to refresh");
    }

    // Short delay to ensure latest data is loaded
    await new Promise((resolve) => setTimeout(resolve, 1000));

    // Capture initial MongoDB field values
    this.initialStep5MongoStatusMessage =
      this.leadData?.fields?.[MONGO_STATUS_MESSAGE_FIELD.fieldApiName]?.value || "";

    const initialMongoId = this.leadData?.fields?.[MONGO_ID_FIELD.fieldApiName]?.value || "";
    const initialMongoComplianceId =
      this.leadData?.fields?.[MONGO_COMPLIANCE_ID_FIELD.fieldApiName]?.value || "";

    console.log("Initial MongoDB values for ID Fraud step:", {
      statusMessage: this.initialStep5MongoStatusMessage,
      mongoId: initialMongoId,
      mongoComplianceId: initialMongoComplianceId
    });

    // Check if this is potentially an OBO case based on lead data
    this.isOboCase = this.checkIfOboCase();
    console.log("OBO case detection from lead data:", this.isOboCase);

    // Start polling
    await this.pollIdFraudFields();
  }

  // Helper method to determine if this is an OBO case based on lead data
  checkIfOboCase() {
    // Check for deceased date
    const hasDeceasedDate = this.leadData?.fields?.Date_Deceased__c?.value;

    // Check for "calling for someone else" field
    const callingFor = this.leadData?.fields?.Calling_for_yourself_or_someone_else__c?.value;
    const isCallingForSomeoneElse =
      callingFor &&
      (callingFor.toLowerCase().includes("someone else") ||
        callingFor.toLowerCase().includes("loved one"));

    const isObo = hasDeceasedDate || isCallingForSomeoneElse;

    console.log("OBO detection:", {
      hasDeceasedDate: !!hasDeceasedDate,
      callingFor: callingFor || "not set",
      isCallingForSomeoneElse,
      isObo
    });

    return isObo;
  }

  // Poll for ID Fraud and Criminal field updates
  async pollIdFraudFields() {
    try {
      this.idFraudPollingAttempts++;
      console.log(
        `ID Fraud polling attempt ${this.idFraudPollingAttempts}/${this.maxIdFraudPollingAttempts}`
      );

      // Log current lead data values to debug MongoDB updates
      console.log("Current Lead Data:", {
        hasLeadData: !!this.leadData,
        mongoId: this.leadData?.fields?.[MONGO_ID_FIELD.fieldApiName]?.value || "not set",
        mongoComplianceId:
          this.leadData?.fields?.[MONGO_COMPLIANCE_ID_FIELD.fieldApiName]?.value || "not set",
        mongoStatusMessage:
          this.leadData?.fields?.[MONGO_STATUS_MESSAGE_FIELD.fieldApiName]?.value || "not set"
      });

      // Use both methods for maximum reliability
      getRecordNotifyChange([{ recordId: this.recordId }]);

      // Force server refresh
      if (this._wiredLeadResult) {
        console.log("Refreshing lead data from server...");
        await refreshApex(this._wiredLeadResult);
      } else {
        console.log("Warning: No wired lead result to refresh");
      }

      // Longer delay to ensure async update completes
      await new Promise((resolve) => setTimeout(resolve, 2000));

      // Get current MongoDB status message
      const currentMongoStatusMessage =
        this.leadData?.fields?.[MONGO_STATUS_MESSAGE_FIELD.fieldApiName]?.value;

      // Debug MongoDB data
      console.log("Current MongoDB status message:", currentMongoStatusMessage);
      console.log("Initial MongoDB status message:", this.initialStep5MongoStatusMessage);

      // Check if MongoDB status message has been updated
      const hasMongoStatusMessageChanged =
        currentMongoStatusMessage !== this.initialStep5MongoStatusMessage;

      console.log("MongoDB status message changed:", hasMongoStatusMessageChanged);

      // Enhanced debugging for message comparison
      if (currentMongoStatusMessage && this.initialStep5MongoStatusMessage) {
        console.log("Current message length:", currentMongoStatusMessage.length);
        console.log("Initial message length:", this.initialStep5MongoStatusMessage.length);
        console.log(
          "Messages exactly equal:",
          currentMongoStatusMessage === this.initialStep5MongoStatusMessage
        );
      }

      // Check for different possible message formats that indicate completion
      // Enhanced detection with more patterns for both regular and OBO cases
      const completionPhrases = [
        // Standard completion phrases
        "id fraud and criminal checks completed",
        "id fraud check completed",
        "criminal check completed",

        // OBO case specific phrases
        "id fraud and criminal checks completed (obo)",
        "id fraud check completed. criminal check completed",

        // Backend API response formats
        "verification processed",
        "obo case processed",
        "Status: Complete",
        "Criminal records:",

        // Individual check phrases - be more specific
        "id fraud check completed",
        "criminal check completed"
      ];

      // Check each phrase individually for better debugging
      console.log("Checking completion phrases in current message:");
      const matchedPhrases = [];

      if (currentMongoStatusMessage) {
        completionPhrases.forEach((phrase) => {
          const includes = currentMongoStatusMessage.toLowerCase().includes(phrase.toLowerCase());
          console.log(`- "${phrase}": ${includes}`);
          if (includes) matchedPhrases.push(phrase);
        });
      }

      const messageContainsCompletion = matchedPhrases.length > 0;
      console.log("Message contains completion phrase:", messageContainsCompletion);
      console.log("Matched phrases:", matchedPhrases);

      // Add a third scenario - forced completion after multiple attempts with any status message
      // We should complete in three scenarios:
      // 1. Message has changed AND contains completion indicator
      // 2. Message hasn't changed BUT already contains completion indicator AND this is at least the 3rd attempt
      // 3. We've tried multiple times AND there is any non-empty status message
      const forcedCompletion =
        this.idFraudPollingAttempts >= 10 &&
        currentMongoStatusMessage &&
        currentMongoStatusMessage.trim().length > 0;

      console.log("Forced completion condition met:", forcedCompletion);

      // Check other MongoDB fields for changes that indicate processing completed
      const mongoIdChanged =
        this.leadData?.fields?.[MONGO_ID_FIELD.fieldApiName]?.value !== undefined &&
        this.leadData?.fields?.[MONGO_ID_FIELD.fieldApiName]?.value !== null;

      const mongoComplianceIdChanged =
        this.leadData?.fields?.[MONGO_COMPLIANCE_ID_FIELD.fieldApiName]?.value !== undefined &&
        this.leadData?.fields?.[MONGO_COMPLIANCE_ID_FIELD.fieldApiName]?.value !== null;

      console.log("MongoDB ID changed/set:", mongoIdChanged);
      console.log("MongoDB Compliance ID changed/set:", mongoComplianceIdChanged);

      // Broader completion detection logic
      if (
        // Case 1: Status message changed and contains completion phrase
        (hasMongoStatusMessageChanged && currentMongoStatusMessage && messageContainsCompletion) ||
        // Case 2: Status message hasn't changed but already contains completion phrase and we've polled multiple times
        (!hasMongoStatusMessageChanged &&
          messageContainsCompletion &&
          this.idFraudPollingAttempts >= 3) ||
        // Case 3: Forced completion after multiple attempts with any status message
        forcedCompletion ||
        // Case 4: MongoDB fields have been populated, indicating background process completed
        (mongoIdChanged && mongoComplianceIdChanged && this.idFraudPollingAttempts >= 3)
      ) {
        console.log("ID Fraud and Criminal verification complete - MongoDB status updated");

        // Determine if this is an OBO case based on the status message
        const isOboCase =
          currentMongoStatusMessage &&
          (currentMongoStatusMessage.toLowerCase().includes("obo") ||
            (forcedCompletion &&
              (this.isOboCase ||
                // Check lead data for OBO indicators
                this.leadData?.fields?.Calling_for_yourself_or_someone_else__c?.value ===
                "Someone Else" ||
                this.leadData?.fields?.Date_Deceased__c?.value)));

        // Get more descriptive completion message
        let completionMessage = "ID Fraud and Criminal Search Successfully completed.";

        if (isOboCase) {
          completionMessage = "ID Fraud and Criminal Search Successfully completed (OBO Case).";
          console.log("OBO Case detected in ID Fraud verification");
        }

        if (forcedCompletion && !messageContainsCompletion) {
          completionMessage = `ID Fraud and Criminal Search completed after ${this.idFraudPollingAttempts} attempts.`;
          console.log("Forced completion of ID Fraud verification after multiple attempts");
        }

        // Update step status to Completed with appropriate message
        await this.updateStepWithTimestamp(this.currentStep, "Completed", completionMessage);

        // Final UI refresh
        await this.loadProgress();

        // Show success toast with status message
        this.showToast(
          "Success",
          `ID Fraud and Criminal Search completed${isOboCase ? " (OBO Case)" : ""}`,
          "success"
        );

        // End loading state
        this.isLoading = false;
        this.inProgressStep = null;

        // Auto-progress to next step
        this.autoProgressToNextStep();

        return; // End polling
      }

      // Continue polling if under max attempts
      if (this.idFraudPollingAttempts < this.maxIdFraudPollingAttempts) {
        console.log(
          `Scheduling next polling attempt in ${this.idFraudPollingDelay / 1000} seconds`
        );
        this.idFraudPollingTimeoutId = setTimeout(
          () => this.pollIdFraudFields(),
          this.idFraudPollingDelay
        );
      } else {
        // Max attempts reached
        console.log("Max ID Fraud polling attempts reached");

        // Even if we've reached max attempts, check if we have a status message
        if (currentMongoStatusMessage && currentMongoStatusMessage.trim().length > 0) {
          console.log(
            "Status message exists - treating as completed despite reaching max attempts"
          );

          // Determine if this is an OBO case
          const isOboCase = currentMongoStatusMessage.toLowerCase().includes("obo");

          // Get completion message
          let completionMessage = isOboCase
            ? "ID Fraud and Criminal Search completed (OBO Case)."
            : "ID Fraud and Criminal Search completed.";

          await this.updateStepWithTimestamp(this.currentStep, "Completed", completionMessage);

          // Final UI refresh
          await this.loadProgress();

          // Show success toast
          this.showToast(
            "Success",
            `ID Fraud and Criminal Search completed${isOboCase ? " (OBO Case)" : ""}`,
            "success"
          );

          // Auto-progress
          this.autoProgressToNextStep();
        } else {
          // No status message - show warning
          this.showToast(
            "Warning",
            "ID Fraud and Criminal verification is still processing. The page will update when complete.",
            "warning"
          );
        }

        // End loading state but keep step "In Progress"
        this.isLoading = false;
        this.inProgressStep = null;
      }
    } catch (error) {
      console.error("Error during ID Fraud polling:", error);
      this.isLoading = false;
      this.inProgressStep = null;
    }
  }

  // MIlliman Helpers
  async loadTrackingId() {
    try {
      const existingId = await getOrderTrackingId({ leadId: this.recordId });
      this.caseId = existingId;
      if (existingId) {
        const timestamp = new Date().toLocaleTimeString("en-US", {
          hour: "2-digit",
          minute: "2-digit",
          hour12: true
        });
        this.message = `Existing case ID found: ${existingId} [${timestamp}]`;
      }
    } catch (error) {
      const timestamp = new Date().toLocaleTimeString("en-US", {
        hour: "2-digit",
        minute: "2-digit",
        hour12: true
      });
      this.message = `Error loading case ID: ${error.body?.message || error.message} [${timestamp}]`;
    }
  }

  // Control "Check Result" button availability
  get isCheckDisabled() {
    // first check if we're polling
    if (this.isPollingMedical) {
      return true;
    }
    return false;
    // return !this.caseId;
  }

  // Control "Create Case" button availability - disable when Step 5 is completed or case is created
  get isCreateCaseDisabled() {
    if (this.isCreatingCase) return true; // instant disabling of CREATE CASE BUTTON to prevent double-triple clicking and creating multiple cases

    // First check if we're polling
    if (this.isPollingMedical) {
      return true;
    }

    if (this.progress && this.progress.Step_7_Status__c === "Completed") {
      // ✅ FIXED - Now checks Step 7
      return true;
    }

    // Disable if both Medical Records Result and IRIX Case ID fields are populated
    const medicalResult = this.leadData?.fields?.[MEDICAL_RECORDS_RESULT_FIELD.fieldApiName]?.value;
    const irixCaseId = this.leadData?.fields?.[IRIX_CASE_ID_FIELD.fieldApiName]?.value;

    return medicalResult && irixCaseId;
  }

  // Called when "Create Case" button is clicked
  async handleCreateCase() {
    this.isCreatingCase = true; // Immediately disable the CREATE CASE button

    this.showToast("Info", "Creating medical verification case...", "info");
    const timestamp = Utils.formatFullTimestamp(new Date());
    this.message = `Authenticating and creating case... [${timestamp}]`;
    this.prepareStepMessages(); // Update the log immediately

    try {
      // Create the case via API
      const result = await createCaseViaApi({ recordId: this.recordId });
      this.caseId = result;
      const successTimestamp = Utils.formatFullTimestamp(new Date());
      this.message = `Case created in IRIX system. ID: ${result} [${successTimestamp}]`;
      this.prepareStepMessages(); // Update the log with success message

      // Start polling for case completion
      // When polling completes, it will automatically:
      // 1. Refresh lead data to get Medical_Records_Result__c
      // 2. Call handleMedicalRecordsResult() to process the result
      // 3. Update Step 5 status based on the medical records result
      this.startPollingStatus();
    } catch (error) {
      const errorTimestamp = Utils.formatFullTimestamp(new Date());
      this.message = `Error: ${error.body ? error.body.message : error.message} [${errorTimestamp}]`;
      this.prepareStepMessages(); // Update the log with error

      this.isCreatingCase = false; // Re-enable the CREATE CASE button on error
    }
  }

  async handleCheckResult() {
    if (!this.caseId) {
      const timestamp = Utils.formatFullTimestamp(new Date());
      this.message = `No case ID found. Please create a case first. [${timestamp}]`;
      this.prepareStepMessages();
      return;
    }

    // Clear any existing polling
    if (this.checkResultPollingTimeoutId) {
      clearTimeout(this.checkResultPollingTimeoutId);
    }

    // Reset polling state
    this.checkResultPollingAttempts = 0;

    // Show initial message
    const startTimestamp = Utils.formatFullTimestamp(new Date());
    this.message = `Starting case status check... [${startTimestamp}]`;
    this.prepareStepMessages();

    // Start polling
    this.pollCheckResult();
  }

  async pollCheckResult() {
    this.checkResultPollingAttempts++;
    console.log(`POLL ATTEMPT #${this.checkResultPollingAttempts}`);

    try {
      // Show polling attempt number
      if (this.checkResultPollingAttempts > 1) {
        const pollTimestamp = Utils.formatFullTimestamp(new Date());
        this.message = `Checking case status (attempt ${this.checkResultPollingAttempts})... [${pollTimestamp}]`;
        this.prepareStepMessages();
      }

      const result = await getCaseStatus({ orderTrackingId: this.caseId, leadId: this.recordId });
      const resultTimestamp = Utils.formatFullTimestamp(new Date());
      this.message = `Case Status & Description: ${result} [${resultTimestamp}]`;
      this.prepareStepMessages();

      // Check if we have a medical records result
      const medicalResult = this.extractMedicalRecordsFromResponse(result);

      if (medicalResult) {
        // Save to MongoDB - non-blocking
        saveFinalMedicalReport({
          leadId: this.recordId,
          medicalResult: medicalResult
        })
          .then(() => {
            console.log(
              "Final medical report saved to MongoDB successfully from Check Result flow"
            );
            const mongoTimestamp = Utils.formatFullTimestamp(new Date());
            this.message += ` - MongoDB backup completed [${mongoTimestamp}]`;
            this.prepareStepMessages();
          })
          .catch((mongoError) => {
            console.error("Error saving to MongoDB (non-critical):", mongoError);
            // Log the error but don't show it to user - this is background operation
            const mongoTimestamp = Utils.formatFullTimestamp(new Date());
            this.message += ` - MongoDB backup failed (non-critical) [${mongoTimestamp}]`;
            this.prepareStepMessages();
          });
        // We have a definitive result, process it
        let status, note, toastMessage;

        switch (medicalResult) {
          case "Match (GREEN)":
            status = "Completed";
            note = "Medical Records Verified.";
            toastMessage = "Medical records verification successful!";
            break;
          case "Partial Match (YELLOW)":
            status = "In Progress";
            note = "Medical Records Partially verified. Ok to move forward with lead";
            toastMessage = "Medical records partially verified - OK to proceed.";
            break;
          case "No Match":
            status = "Error";
            note = "System was unable to verify medical records.";
            toastMessage = "Medical records verification failed - No Match found.";
            break;
          default:
            status = "Error";
            note = "Unknown medical records result.";
            toastMessage = "Unknown medical records result.";
        }

        // Update progress step 5
        await this.updateStepWithTimestamp(this.currentStep, status, note);

        // Show toast
        this.showToast(
          status === "Completed" ? "Success" : status === "Error" ? "Error" : "Info",
          toastMessage,
          status === "Completed" ? "success" : status === "Error" ? "error" : "info"
        );

        // Refresh UI
        this.prepareStepMessages();
        this.calculateCurrentStep();
        getRecordNotifyChange([{ recordId: this.recordId }]);

        // Stop polling - we have our result
        return;
      }

      // No definitive result yet - continue polling if under max attempts
      if (this.checkResultPollingAttempts < this.maxCheckResultPollingAttempts) {
        this.message = `Still checking case status, no result yet (attempt ${this.checkResultPollingAttempts}/${this.maxCheckResultPollingAttempts})... [${resultTimestamp}]`;
        this.prepareStepMessages();

        console.log(
          `Still checking case status, no result yet (attempt ${this.checkResultPollingAttempts}/${this.maxCheckResultPollingAttempts})...`
        );

        // Schedule next poll
        this.checkResultPollingTimeoutId = setTimeout(() => {
          console.log(`Scheduling next poll in ${this.checkResultPollingDelay}ms`);
          this.pollCheckResult();
        }, this.checkResultPollingDelay);
      } else {
        // Max attempts reached
        this.message = `Max polling attempts reached. The case may still be processing. Try again in a few moments. [${resultTimestamp}]`;
        this.prepareStepMessages();
        console.log(
          `Max polling attempts reached. The case may still be processing. Try again in a few moments.`
        );
      }
    } catch (error) {
      const errorTimestamp = Utils.formatFullTimestamp(new Date());

      // For transient errors, continue polling
      if (
        this.checkResultPollingAttempts < this.maxCheckResultPollingAttempts &&
        (error.name === "AuraFetchEvaluationError" ||
          error.body?.message?.includes("timeout") ||
          error.name === "TypeError")
      ) {
        this.message = `Temporary error checking status, retrying... [${errorTimestamp}]`;
        this.prepareStepMessages();

        // Use exponential backoff for retries
        const backoffDelay = Math.min(this.checkResultPollingDelay * 1.5, 10000);

        this.checkResultPollingTimeoutId = setTimeout(() => {
          this.pollCheckResult();
        }, backoffDelay);
      } else {
        // Fatal error, stop polling
        this.message = `Error: ${error.body ? error.body.message : error.message} [${errorTimestamp}]`;
        this.prepareStepMessages();
        this.showToast(
          "Error",
          "Failed to check case status: " + this.reduceErrors(error),
          "error"
        );
      }
    }
  }

  // async handleCheckResult() {
  //   if (!this.caseId) {
  //     const timestamp = Utils.formatFullTimestamp(new Date());
  //     this.message = `No case ID found. Please create a case first. [${timestamp}]`;
  //     this.prepareStepMessages();
  //     return;
  //   }

  //   try {
  //     const result = await getCaseStatus({ orderTrackingId: this.caseId, leadId: this.recordId });
  //     const resultTimestamp = Utils.formatFullTimestamp(new Date());
  //     this.message = `Case Status & Description: ${result} [${resultTimestamp}]`;
  //     this.prepareStepMessages();

  //     // Switch/case on medical result
  //     let status, note, toastMessage;
  //     switch (this.extractMedicalRecordsFromResponse(result)) {
  //       case "Match (GREEN)":
  //         status = "Completed";
  //         note = "Medical Records Verified.";
  //         toastMessage = "Medical records verification successful!";
  //         break;
  //       case "Partial Match (YELLOW)":
  //         status = "In Progress";
  //         note = "Medical Records Partially verified. Ok to move forward with lead";
  //         toastMessage = "Medical records partially verified - OK to proceed.";
  //         break;
  //       case "No Match":
  //         status = "Error";
  //         note = "System was unable to verify medical records.";
  //         toastMessage = "Medical records verification failed - No Match found.";
  //         break;
  //       default:
  //         status = "Error";
  //         note = "Unknown medical records result.";
  //         toastMessage = "Unknown medical records result.";
  //     }

  //     // Update progress step 5
  //     await this.updateStepWithTimestamp(5, status, note);

  //     // Show toast
  //     this.showToast(
  //       status === "Completed" ? "Success" : status === "Error" ? "Error" : "Info",
  //       toastMessage,
  //       status === "Completed" ? "success" : status === "Error" ? "error" : "info"
  //     );

  //     // Optionally refresh UI
  //     this.prepareStepMessages();
  //     this.calculateCurrentStep();
  //     getRecordNotifyChange([{ recordId: this.recordId }]);
  //   } catch (error) {
  //     const errorTimestamp = Utils.formatFullTimestamp(new Date());
  //     this.message = `Error: ${error.body ? error.body.message : error.message} [${errorTimestamp}]`;
  //     this.prepareStepMessages();
  //     this.showToast("Error", "Failed to check case status: " + this.reduceErrors(error), "error");
  //   }
  // }

  // Central polling function for the Get Case Status endpoint
  startPollingStatus() {
    this.pollingAttempts = 0;
    const finalStatuses = ["Completed", "Verified", "Approved", "Resolved"];

    // Set polling flag at start
    this.isPollingMedical = true;

    const poll = async () => {
      this.pollingAttempts += 1;
      console.log(`Polling attempt ${this.pollingAttempts}`);

      try {
        const result = await getCaseStatus({ orderTrackingId: this.caseId, leadId: this.recordId });
        const timestamp = Utils.formatFullTimestamp(new Date());
        this.message = `Case Status: ${result} [${timestamp}]`;
        this.prepareStepMessages(); // Update the log with status

        console.log(
          `Polling attempt ${this.pollingAttempts} completed at ${new Date().toLocaleTimeString()}`
        );
        console.log(`Case status: ${result}`);

        // Check if we have a medical records result in the response (stop polling immediately)
        const medicalResult = this.extractMedicalRecordsFromResponse(result);
        if (medicalResult) {
          this.message += ` - Medical Records Result: ${medicalResult}`;
          this.prepareStepMessages();

          console.log(`Medical records result: ${medicalResult}`);
          console.log(`Polling stopped due to medical records result`);

          // Process the result immediately - non-blocking
          this.processMedicalRecordsResult(medicalResult).catch((error) =>
            console.error("Error processing result:", error)
          );

          // Clear polling flag when done
          this.isPollingMedical = false;
          return;
        }

        // Also stop if we reach final status (even without medical result extracted)
        if (finalStatuses.includes(result)) {
          this.message += " (Polling complete) - Processing medical records result...";
          this.prepareStepMessages();

          console.log(`Polling stopped due to final status: ${result}`);

          // Refresh record without waiting
          getRecordNotifyChange([{ recordId: this.recordId }]);

          // Process results immediately without additional delay
          this.handleMedicalRecordsResult().catch((error) =>
            console.error("Error handling medical records:", error)
          );

          // Clear polling flag when done
          this.isPollingMedical = false;
          return;
        }

        if (this.pollingAttempts >= this.maxPollingAttempts) {
          this.message += " (Max polling attempts reached)";
          this.prepareStepMessages(); // Update the log

          console.log(`Polling stopped due to max attempts reached: ${this.maxPollingAttempts}`);

          // Refresh record even when max attempts reached to get latest field values
          getRecordNotifyChange([{ recordId: this.recordId }]);

          // Clear polling flag when max attempts reached
          this.isPollingMedical = false;
          return;
        }

        // Wait for next attempt
        console.log(`Waiting for next polling attempt in ${this.pollingDelay}ms`);
        setTimeout(poll, this.pollingDelay);
      } catch (error) {
        const errorTimestamp = Utils.formatFullTimestamp(new Date());
        this.message = `Polling error: ${error.body ? error.body.message : error.message} [${errorTimestamp}]`;
        this.prepareStepMessages(); // Update the log with error

        console.error(`Polling error: ${error}`);
        console.log(`Polling stopped due to error`);

        // Clear polling flag on error
        this.isPollingMedical = false;
      }
    };

    // Start first poll
    console.log(`Polling started at ${new Date().toLocaleTimeString()}`);
    poll();
  }

  // Manual fetch logic reused by button
  async fetchCaseStatus() {
    const timestamp = new Date().toLocaleTimeString("en-US", {
      hour: "2-digit",
      minute: "2-digit",
      hour12: true
    });
    this.message = `Fetching case status... [${timestamp}]`;
    this.prepareStepMessages(); // Update the log immediately

    try {
      const result = await getCaseStatus({ orderTrackingId: this.caseId, leadId: this.recordId });
      const resultTimestamp = new Date().toLocaleTimeString("en-US", {
        hour: "2-digit",
        minute: "2-digit",
        hour12: true
      });
      this.message = `Case Status & Description : ${result} [${resultTimestamp}]`;
      this.prepareStepMessages(); // Update the log with result
    } catch (error) {
      const errorTimestamp = new Date().toLocaleTimeString("en-US", {
        hour: "2-digit",
        minute: "2-digit",
        hour12: true
      });
      this.message = `Error: ${error.body ? error.body.message : error.message} [${errorTimestamp}]`;
      this.prepareStepMessages(); // Update the log with error
    }
  }

  // Handle Check Case button click
  async handleCheckCase() {
    if (!this.caseId) {
      const timestamp = new Date().toLocaleTimeString("en-US", {
        hour: "2-digit",
        minute: "2-digit",
        hour12: true
      });
      this.message = `No case ID found. Please create a case first. [${timestamp}]`;
      this.prepareStepMessages();
      return;
    }

    await this.fetchCaseStatus();
  }

  // Extract medical records result from the getCaseStatus API response
  extractMedicalRecordsFromResponse(apiResponse) {
    if (!apiResponse || typeof apiResponse !== "string") {
      return null;
    }

    const response = apiResponse.toLowerCase();

    // GREEN - Full match
    if (
      response.includes("green") ||
      (response.includes("match") &&
        !response.includes("partial") &&
        !response.includes("no match"))
    ) {
      return "Match (GREEN)";
    }

    // YELLOW/ORANGE/BLUE - Partial matches
    else if (
      response.includes("yellow") ||
      response.includes("orange") ||
      response.includes("blue") ||
      (response.includes("partial") && response.includes("match"))
    ) {
      return "Partial Match (YELLOW)";
    }

    // NO MATCH - No matches found
    else if (
      response.includes("no match") ||
      response.includes("nomatch") ||
      response.includes("red")
    ) {
      return "No Match";
    }

    return null; // No recognized pattern
  }

  // Process medical records result directly from API response
  async processMedicalRecordsResult(medicalResult) {
    try {
      let status, note, toastMessage;

      switch (medicalResult) {
        case "No Match":
        case "Red": // Add explicit Red support
          status = "Error";
          note = "System was unable to verify medical records.";
          toastMessage = "Medical records verification failed - No Match found.";
          break;

        case "Match (GREEN)":
        case "Green": // Add explicit Green support
          status = "Completed";
          note = "Medical Records Verified.";
          toastMessage = "Medical records verification successful!";
          break;

        case "Partial Match (YELLOW)":
        case "Yellow":
        case "Orange":
        case "Blue": // Add explicit support for all partial match colors
          status = "In Progress";
          note = "(Complete) Medical Records Partially verified. Ok to move forward with lead";
          toastMessage = "Medical records partially verified - OK to proceed.";
          break;

        default:
          const timestamp = Utils.formatFullTimestamp(new Date());
          this.message = `Unknown medical records result: ${medicalResult} [${timestamp}]`;
          this.prepareStepMessages();
          return;
      }

      const timestamp = Utils.formatFullTimestamp(new Date());
      this.message = `Medical Records Result: ${medicalResult} - ${note} [${timestamp}]`;
      this.prepareStepMessages();

      // Update Step 7 status with timestamp FIRST - don't wait for MongoDB
      //const updated = await this.updateStepWithTimestamp(this.currentStep, status, note);
      const updated = await this.updateStepWithTimestamp(7, status, note);

      // IMPORTANT: Make MongoDB save completely non-blocking and async
      if (medicalResult) {
        // Fire and forget - don't use await here, catch errors silently
        saveFinalMedicalReport({
          leadId: this.recordId,
          medicalResult: medicalResult
        })
          .then(() => {
            console.log("Final medical report saved to MongoDB successfully");
            // Optionally add a subtle success message to the log
            const mongoTimestamp = Utils.formatFullTimestamp(new Date());
            this.addMedicalVerificationMessage(`MongoDB backup completed [${mongoTimestamp}]`);
          })
          .catch((mongoError) => {
            console.error("Error saving to MongoDB (non-critical):", mongoError);
            // Log the error but don't show it to user - this is background operation
            const mongoTimestamp = Utils.formatFullTimestamp(new Date());
            this.addMedicalVerificationMessage(
              `MongoDB backup failed (non-critical) [${mongoTimestamp}]`
            );
          });
      }

      await this.loadProgress();

      // Continue with UI updates immediately - don't wait for MongoDB
      // this.progress = JSON.parse(JSON.stringify(updated));
      // this.prepareStepMessages();
      // this.calculateCurrentStep();

      // Show appropriate success message
      if (status === "Completed") {
        this.showToast("Success", "All verification steps completed successfully!", "success");
      } else {
        this.showToast("Info", toastMessage, status === "Error" ? "error" : "success");
      }

      // Refresh the record to ensure UI is in sync
      getRecordNotifyChange([{ recordId: this.recordId }]);
    } catch (error) {
      console.error("Error processing medical records result:", error);
      const timestamp = Utils.formatFullTimestamp(new Date());
      this.message = `Error processing medical records result: ${this.reduceErrors(error)} [${timestamp}]`;
      this.prepareStepMessages();
    }
  }

  // Handle Medical Records Result field and update Step 4 status accordingly
  async handleMedicalRecordsResult() {
    try {
      const medicalResult =
        this.leadData?.fields?.[MEDICAL_RECORDS_RESULT_FIELD.fieldApiName]?.value;

      if (!medicalResult) {
        const timestamp = Utils.formatFullTimestamp(new Date());
        this.message = `Medical records result not yet available. Please check again later. [${timestamp}]`;
        this.prepareStepMessages();
        return;
      }

      let status, note, toastMessage;

      switch (medicalResult) {
        case "No Match":
        case "Red":
          status = "Error";
          note = "System was unable to verify medical records.";
          toastMessage = "Medical records verification failed - No Match found.";
          break;

        case "Match (GREEN)":
        case "Green":
          status = "Completed";
          note = "Medical Records Verified.";
          toastMessage = "Medical records verification successful!";
          break;

        case "Partial Match (YELLOW)":
        case "Yellow":
        case "Orange":
        case "Blue":
          status = "In Progress";
          note = "(Complete) Medical Records Partially verified. Ok to move forward with lead";
          toastMessage = "Medical records partially verified - OK to proceed.";
          break;

        default:
          const timestamp = Utils.formatFullTimestamp(new Date());
          this.message = `Unknown medical records result: ${medicalResult} [${timestamp}]`;
          this.prepareStepMessages();
          return;
      }

      const timestamp = Utils.formatFullTimestamp(new Date());
      this.message = `Medical Records Result: ${medicalResult} - ${note} [${timestamp}]`;

      //await this.updateStepWithTimestamp(this.currentStep, status, note);
      await this.updateStepWithTimestamp(7, status, note);

      // Update Step 7 status with timestamp (not Step 4 as in original code)
      // const updated = await this.updateStepWithTimestamp(7, status, note);

      // this.progress = JSON.parse(JSON.stringify(updated));
      // this.prepareStepMessages();
      // this.calculateCurrentStep();
      await this.loadProgress();

      // Show appropriate success message
      if (status === "Completed") {
        this.showToast("Success", "All verification steps completed successfully!", "success");
      } else {
        this.showToast("Info", toastMessage, status === "Error" ? "error" : "success");
      }

      getRecordNotifyChange([{ recordId: this.recordId }]);
    } catch (error) {
      console.error("Error handling medical records result:", error);
      const timestamp = Utils.formatFullTimestamp(new Date());
      this.message = `Error processing medical records result: ${this.reduceErrors(error)} [${timestamp}]`;
      this.addMedicalVerificationMessage(`Error processing result: ${this.reduceErrors(error)}`);
      this.prepareStepMessages();
    }
  }
  /**
   * Add a message to the persistent medical verification messages array
   * These messages will appear in the status log but won't be saved to Progress__c
   * Now includes automatic timestamps
   */
  addMedicalVerificationMessage(message) {
    if (!message) return;
    const timestamp = Utils.formatFullTimestamp(new Date());
    //const formattedMessage = `Medical Verification: ${message} [${timestamp}]`;

    const formattedMessage = `${message} [${timestamp}]`;
    this.medicalVerificationMessages.push(formattedMessage);
    if (this.medicalVerificationMessages.length > 20) {
      this.medicalVerificationMessages = this.medicalVerificationMessages.slice(-20);
    }
    this.prepareStepMessages();
  }

  /**
   * Clear all medical verification messages
   * Useful when starting a new medical verification process
   */
  clearMedicalVerificationMessages() {
    this.medicalVerificationMessages = [];
    this.prepareStepMessages();
  }

  /**
   * HIPAA Poll
   *
   * @param {string} service - Name of Polling Service, EMAIL or SMS
   */
  // Add this polling method

  startHIPAADocPolling(service) {
    if (this.currentStep !== 6) {
        console.log("Polling blocked: currentStep is NOT 6. (Step:", this.currentStep, ")");
        return;
    }
    // Don't start polling if we're already doing it
    if (this.hipaaPollingTimeoutId) {
      return;
    }

    // Reset attempts
    this.hipaaPollingAttempts = 0;
    this.maxHipaaPollingAttempts = 60; // Poll for up to 60 attempts (10 min at 10 sec intervals)
    this.hipaaPollingDelay = 10000; // 10 seconds between polls

    const pollForSignedDoc = async () => {
      try {
        this.hipaaPollingAttempts++;

        console.log(
          `Polling for ${service ? service.toUpperCase() : "EMAIL"} Attempts ${this.hipaaPollingAttempts}/${this.maxHipaaPollingAttempts}`
        );

        // Check if signed documents exist
        const result = await checkForSignedHIPAAforBothDoc({
          leadId: this.recordId,
          docTitle1: "Patient Authorization Form -",
          docTitle2: "HIPAA and Questionnaire (C) -"
        });

        // Both documents found — complete step
        if (result.found) {
          await this.updateStepWithTimestamp(
            this.currentStep,
            "Completed",
            `Patient Authorization  & HIPAA Questionnaire complete. Both documents signed and attached.`
          );

          this.showAuthButtons = false;

          this.showToast(
            "Success",
            "Both Patient Authorization & HIPAA Questionnaire forms signed! Proceeding to next step.",
            "success"
          );

          // Refresh progress
          await this.loadProgress();

          // Clear polling
          clearTimeout(this.hipaaPollingTimeoutId);
          this.hipaaPollingTimeoutId = null;

          // Auto-progress to next step
          this.autoProgressToNextStep();
          return;
        }

        // Only one document signed — show info, continue polling
        if (result.documentTitle1 && result.documentTitle2) {
          this.showToast(
            "Info",
            `Both documents found but not complete? Check: ${result.documentTitle1}, ${result.documentTitle2}`,
            "info"
          );
        }
        // Only one document signed — show info, but only once
        if (result.documentTitle1 && !this.notifiedSignedDocs.has(result.documentTitle1)) {
          this.showToast(
            "Info",
            result.documentTitle1 + " signed. Waiting for the other document...",
            "info"
          );
          this.notifiedSignedDocs.add(result.documentTitle1);
        }

        if (result.documentTitle2 && !this.notifiedSignedDocs.has(result.documentTitle2)) {
          this.showToast(
            "Info",
            result.documentTitle2 + " signed. Waiting for the other document...",
            "info"
          );
          this.notifiedSignedDocs.add(result.documentTitle2);
        }

        // else if (result.documentTitle1) {
        //   this.showToast(
        //     "Info",
        //     result.documentTitle1 + " signed. Waiting for the other document...",
        //     "info"
        //   );
        // } else if (result.documentTitle2) {
        //   this.showToast(
        //     "Info",
        //     result.documentTitle2 + " signed. Waiting for the other document...",
        //     "info"
        //   );
        // }

        // If we haven't reached max attempts, keep polling
        if (this.hipaaPollingAttempts < this.maxHipaaPollingAttempts) {
          this.hipaaPollingTimeoutId = setTimeout(pollForSignedDoc, this.hipaaPollingDelay);
        } else {
          // Max attempts reached - let the user know we'll update automatically later
          const timestamp = Utils.formatFullTimestamp(new Date());
          this.message = `Still waiting for patient to sign both forms. The page will update automatically when complete. [${timestamp}]`;
          this.prepareStepMessages();

          // Clear timeout reference
          this.hipaaPollingTimeoutId = null;
        }
      } catch (error) {
        console.error("Error polling for signed HIPAA documents:", error);
      }
    };

    // Start polling
    pollForSignedDoc();
  }

  //NEW:
  startHipaaAttachmentPolling() {
    this.hipaaPollingAttempts = 0;
    this.pollHipaaAttachment();
  }

  async pollHipaaAttachment() {
    try {
      const result = await checkForSignedHIPAAforBothDoc({
        leadId: this.recordId,
        docTitle1: "Patient Authorization Form",
        docTitle2: "HIPAA and Questionnaire (C)"
      });

      if (result.found) {
        // ✅ Stop polling
        if (this.hipaaPollingTimeoutId) {
          clearTimeout(this.hipaaPollingTimeoutId);
          this.hipaaPollingTimeoutId = null;
        }

        // ✅ Signal success to the agent
        this.showToast(
          "Success",
          "Patient Authorization Form has been attached to this record",
          "success"
        );
        this.addMedicalVerificationMessage(
          "Patient Authorization Form attached to Notes & Attachments Section."
        );

        // ✅ Force refresh of Files related list
        getRecordNotifyChange([{ recordId: this.recordId }]);
        try {
          // This triggers UI update for Files related list
          eval("$A.get('e.force:refreshView').fire();");
        } catch (err) {
          console.warn("force:refreshView not available in LWC standalone: ", err);
        }

        return; // stop further polling
      }

      // Keep polling if not found yet
      this.hipaaPollingAttempts++;
      if (this.hipaaPollingAttempts < this.maxHipaaPollingAttempts) {
        this.hipaaPollingTimeoutId = setTimeout(
          () => this.pollHipaaAttachment(),
          this.hipaaPollingDelay
        );
      } else {
        this.showToast("Warning", "HIPAA PDF not found after polling.", "warning");
      }
    } catch (error) {
      console.error("Polling error", error);
    }
  }

  /**
   * Handle Send patient authorization form
   *
   */
  // async sendPatientAuthForm() {
  //   // stop other polling
  //   if (this.hipaaPollingTimeoutId) {
  //     clearTimeout(this.hipaaPollingTimeoutId);
  //     this.hipaaPollingTimeoutId = null;
  //     this.hippaaPollingAttempts = 0;
  //   }

  //   this.isLoading = true;
  //   this.isSendingEmail = true;
  //   // this.showAuthButtons = false; // Hide medical verification buttons
  //   // this.showActionButton = false; // Hide action button while sending
  //   this.showToast("Info", "Sending patient authorization form...", "info");

  //   try {
  //     // Call PandaDoc to send HIPAA document
  //     const result = await sendHIPAADoc({ leadId: this.recordId });

  //     getRecordNotifyChange([{ recordId: this.recordId }]);

  //     if (result.error) {
  //       throw new Error(result.error);
  //     }

  //     // Mark Step 4 as in progress with timestamp
  //     await this.updateStepWithTimestamp(
  //       4,
  //       "In Progress",
  //       "Patient Authorization Form sent to customer. Waiting for signature..."
  //     );

  //     // Store the document ID for reference
  //     this.hipaaDocumentId = result.documentId;

  //     // Notify user about next steps
  //     this.addMedicalVerificationMessage(
  //       "Patient Authorization Form has been sent to the prospect. Step will be completed automatically when signed."
  //     );
  //     this.showToast("Success", "Authorization form sent! Waiting for customer to sign.", "info");

  //     // Start polling for the signed document
  //     this.startHIPAADocPolling("EMAIL");
  //   } catch (error) {
  //     this.showToast(
  //       "Error",
  //       "Failed to send authorization form: " + this.reduceErrors(error),
  //       "error"
  //     );

  //     // Log the error as a message
  //     const timestamp = Utils.formatFullTimestamp(new Date());
  //     this.message = `Error sending HIPAA form: ${this.reduceErrors(error)} [${timestamp}]`;
  //     this.prepareStepMessages();
  //   } finally {
  //     this.isLoading = false;
  //     this.isSendingEmail = false;
  //     // this.showAuthButtons = true;
  //   }
  // }

  // Async function to send patient authorization form via Primary Email & SMS
  async sendPandaDocToPrimary() {
    this.isLoading = true;
    this.isSendingEmail = true;
    this.isSendingSMS = true;

    // Clear any existing polling timer
    if (this.hipaaPollingTimeoutId) {
      clearTimeout(this.hipaaPollingTimeoutId);
      this.hipaaPollingTimeoutId = null;
      this.hipaaPollingAttempts = 0;
    }

    try {
      if (this.hasSentPrimaryEmail) {

        this.showToast("Info", "Sending reminder email...", "info");
        const emailResult = await sendHIPAADoc({ leadId: this.recordId });

        if (emailResult.error) {
          throw new Error(emailResult.error);
        }

        this.showToast("Success", "Reminder email sent successfully!", "success");
        this.addMedicalVerificationMessage("Reminder email sent to the prospect.");

        this.hasSentPrimaryReminder = true;
        sessionStorage.setItem(`reminderSent-${this.recordId}-primary-reminder`, "true");


      } else {

        this.showToast("Info", "Sending patient authorization form...", "info");

        const emailResult = await sendHIPAADoc({ leadId: this.recordId });
        getRecordNotifyChange([{ recordId: this.recordId }]);

        if (emailResult.error) {
          throw new Error(emailResult.error);
        }

        // Send SMS along with initial email
        const smsResult = await sendSigningUrlViaSMS({ leadId: this.recordId });
        if (smsResult.startsWith("Error")) {
          this.showToast("Error", smsResult, "Error sending SMS");
        } else {
          this.startHIPAADocPolling("SMS");
          this.showToast("Success", smsResult, "SMS sent successfully");
        }

        await this.updateStepWithTimestamp(
          6,
          "In Progress",
          "Patient Authorization Form sent to customer. Waiting for signature..."
        );

        this.hipaaDocumentId = emailResult.documentId;
        this.addMedicalVerificationMessage(
          "Patient Authorization Form has been sent to the prospect. Step will be completed automatically when signed."
        );
        this.showToast("Success", "Authorization form sent! Waiting for customer to sign.", "info");

        this.hasSentPrimaryEmail = true;
        sessionStorage.setItem(`reminderSent-${this.recordId}-primary`, "true");
      }

    } catch (error) {
      this.showToast(
        "Error",
        "Failed to send authorization form: " + this.reduceErrors(error),
        "error",
        console.log(error)
      );
      const timestamp = Utils.formatFullTimestamp(new Date());
      this.message = `Error sending HIPAA form: ${this.reduceErrors(error)} [${timestamp}]`;
      this.prepareStepMessages();
    } finally {
      this.isLoading = false;
      this.isSendingEmail = false;
      this.isSendingSMS = false;
    }
  }
  // Async function to send patient authorization form via Secondary Email & SMS

  async sendPandaDocToSecondary() {
    this.isLoading = true;
    this.isSendingEmail = true;
    this.isSendingSMS = true;

    if (this.hipaaPollingTimeoutId) {
      clearTimeout(this.hipaaPollingTimeoutId);
      this.hipaaPollingTimeoutId = null;
      this.hipaaPollingAttempts = 0;
    }

    try {
      let emailResult;
      if (this.hasSentAlternativeEmail) {
        // Reminder logic
        this.showToast("Info", "Sending reminder to alternative email...", "info");
        emailResult = await sendHIPAADocToSecondary({ leadId: this.recordId });
        this.showToast("Success", "Reminder sent to alternative email successfully!", "success");
        this.addMedicalVerificationMessage(
          "Reminder email sent to the prospect's alternative email."
        );

        this.hasSentAlternativeReminder = true;
        sessionStorage.setItem(`reminderSent-${this.recordId}-secondary-reminder`, "true");
      } else {
        // Initial send
        this.showToast("Info", "Sending authorization form to alternative email...", "info");
        emailResult = await sendHIPAADocToSecondary({ leadId: this.recordId });
        getRecordNotifyChange([{ recordId: this.recordId }]);

        if (emailResult.error) {
          throw new Error(emailResult.error);
        }

        //  Send secondary SMS
        const smsResult = await sendSigningUrlViaSMSToSecondary({ leadId: this.recordId });

        if (smsResult.startsWith("Error")) {
          throw new Error(smsResult);
        } else {
          this.showToast("Success", smsResult, "SMS successfully sent to secondary phone.");
          this.startHIPAADocPolling("SMS");
        }

        this.hipaaDocumentId = emailResult.documentId;

        await this.updateStepWithTimestamp(
          6,
          "In Progress",
          "Patient Authorization Form sent to alternative email. Waiting for signature..."
        );

        this.addMedicalVerificationMessage("Authorization Form sent to alternative email.");
        this.showToast("Success", "Authorization form sent! Waiting for customer to sign.", "info");

        this.hasSentAlternativeEmail = true;
        sessionStorage.setItem(`reminderSent-${this.recordId}-secondary`, "true");
      }
    } catch (error) {
      this.showToast(
        "Error",
        "Failed to send authorization form to secondary: " + this.reduceErrors(error),
        "error"
      );
      this.addMedicalVerificationMessage(
        `Error sending to secondary email/SMS: ${this.reduceErrors(error)}`
      );
    } finally {
      // Step 6: Reset flags and stop spinner
      this.isLoading = false;
      this.isSendingEmail = false;
      this.isSendingSMS = false;
    }
  }



  // for right buttons of the progressBar

  hasSentPrimary = false;
  hasSentPrimaryReminder2 = false;

  hasSentSecondary = false;
  hasSentSecondaryReminder = false;
  get isRightPrimaryEmailDisabled() {
    // Disable if a reminder has already been sent OR if an email is currently being sent.
    return this.isSendingEmail || this.hasSentPrimaryReminder2 || this.hasSentSecondaryReminder;
  }

  get isRightAlternativeEmailDisabled() {
    // Disable if a reminder has already been sent OR if an email is currently being sent.
    return this.isSendingEmail || this.hasSentPrimaryReminder2 || this.hasSentSecondaryReminder;
  }

  get rightPrimaryEmailSMSLabel() {
    return this.hasSentPrimary ? "Send Reminder" : "Send Email & SMS";
  }

  get rightAlternativeEmailSMSLabel() {
    return this.hasSentSecondary
      ? "Send Reminder to Secondary Email & SMS"
      : "Send to Secondary Email & SMS";
  }

  async handleSendToPrimary() {
    this.isLoading = true;
    this.isSendingEmail = true;
    this.isPrimaryDisabled = true;
    try {
      if (this.hasSentPrimary) {
        // Send reminder
        const result = await sendToPrimary({ leadId: this.recordId });
        if (result.error) throw new Error(result.error);

        this.hasSentPrimaryReminder2 = true;
        // sessionStorage.setItem(`reminderSent-${this.recordId}-cmd-primary`, "true");
        sessionStorage.setItem(`reminderSent-${this.recordId}-cmd-primary-reminder`, "true");
        this.showToast('Success', 'Reminder sent via Primary Email & SMS', 'success');
        this.addMedicalVerificationMessage("Reminder email sent to the prospect.");
      } else {
        // First time send
        const result = await sendToPrimary({ leadId: this.recordId });
        getRecordNotifyChange([{ recordId: this.recordId }]);
        if (result.error) throw new Error(result.error);
        // Right Button
        this.startHIPAADocPolling('SMS');
        sessionStorage.setItem(`reminderSent-${this.recordId}-cmd-primary`, "true");
        this.hasSentPrimary = true;
        this.showToast('Success', 'Email & SMS sent via Primary', 'success');

        await this.updateStepWithTimestamp(
          6,
          "In Progress",
          "Patient Authorization Form sent to customer. Waiting for signature..."
        );
        this.addMedicalVerificationMessage(
          "HIPAA and Questionnaire (C) Form has been sent to the prospect. Step will be completed automatically when signed."
        );
        this.showToast("Success", "Authorization form sent! Waiting for customer to sign.", "info");
      }
    } catch (error) {
      this.showToast('Error', error.message || 'Error sending Primary document', 'error');
    } finally {
      this.isLoading = false;
      this.isSendingEmail = false;
    }
  }

  async handleSendToSecondary() {
    this.isLoading = true;
    this.isSendingEmail = true;
    this.isSecondaryDisabled = true;
    try {
      if (this.hasSentSecondary) {
        // Send reminder
        const result = await sendToSecondary({ leadId: this.recordId });
        if (result.error) throw new Error(result.error);

        this.hasSentSecondaryReminder = true;
        sessionStorage.setItem(`reminderSent-${this.recordId}-cmd-secondary-reminder`, "true");
        this.showToast('Success', 'Reminder sent via Secondary Email & SMS', 'success');
        this.addMedicalVerificationMessage(
          "Reminder email sent to the prospect's alternative email."
        );
      } else {
        // First time send
        const result = await sendToSecondary({ leadId: this.recordId });
        getRecordNotifyChange([{ recordId: this.recordId }]);
        if (result.error) throw new Error(result.error);
        this.startHIPAADocPolling('SMS');
        this.hasSentSecondary = true;
        sessionStorage.setItem(`reminderSent-${this.recordId}-cmd-secondary`, "true");
        this.showToast('Success', 'Email & SMS sent via Secondary', 'success');
        await this.updateStepWithTimestamp(
          6,
          "In Progress",
          "Patient Authorization Form sent to alternative email. Waiting for signature..."
        );

        this.addMedicalVerificationMessage("Authorization Form sent to alternative email.");
      }
    } catch (error) {
      this.showToast('Error', error.message || 'Error sending Secondary document', 'error');
    } finally {
      this.isLoading = false;
      this.isSendingEmail = false;
    }
  }


  showToast(title, message, variant) {
    const evt = new ShowToastEvent({
      title: title,
      message: message,
      variant: variant
    });
    this.dispatchEvent(evt);
  }


  get showActionButton() {
    // Hide for Step 7 (medical verification) and Step 6 when patient authorization button is shown
    if (this.showMedicalVerificationButtons) return false;
    if (this.currentStep === 6 && this.showAuthButtons) return false;
    // Show only if authButtons is false for Step 6
    if (this.currentStep === 6 && !this.showAuthButtons) return true;

    return true;
  }

  get showBirthdateCheckButton() {
    return this.isModalOpen3 || (this.progress && this.progress.Step_4_Status__c === "Error");
  }

  handleRunBirthdateCheck() {
    if (this.isVerifyingBirthdate) return;

    try {
      this.isVerifyingBirthdate = true;

      // Set the objectApiName and section first
      this.objectApiName = "Lead";
      this.section = "Birth Date Verification";

      // Show the modal first
      this.isModalOpen3 = true;

      // Then fetch the fields with loading indicator
      this.fetchFieldsStep4().then(() => {
        // Only after fields are loaded and displayed, run the reconciliation
        reconcileBirthDatesUI({ leadId: this.recordId })
          .then((result) => {
            // Store if this is an OBO case
            this.isOboCase = result.is_obo === true;

            if (result.status === "SUCCESS") {
              // Handle success but keep modal open for user to see values
              this.showToast(
                "Success",
                `Birth date check passed! ${this.isOboCase ? "(OBO Case)" : ""}`,
                "success"
              );
            } else {
              // For errors, just log - user will fix using the modal
              console.log("Birth date check result:", result);
              this.dateErrorDetails = result;

              // Show an appropriate message in the modal
              const messageDiv = this.template.querySelector(".birthdate-verification-message");
              if (messageDiv) {
                messageDiv.textContent = `Verification Status: ${result.status} - ${result.message} ${this.isOboCase ? "(OBO Case)" : ""}`;
                messageDiv.className =
                  "birthdate-verification-message slds-text-color_error slds-m-bottom_small";
              }
            }
          })
          .catch((error) => {
            console.error("Error running birthdate check:", error);
            this.showToast("Error", `Error: ${this.reduceErrors(error)}`, "error");
          })
          .finally(() => {
            this.isVerifyingBirthdate = false;
          });
      });
    } catch (error) {
      console.error("Error preparing birthdate check:", error);
      this.showToast("Error", `Error: ${this.reduceErrors(error)}`, "error");
      this.isVerifyingBirthdate = false;
    }
  }
  /**
   * NEW METHOD: Add persistent flags as a safeguard
   * This ensures flags are ALWAYS displayed if they exist in the Progress record
   * regardless of step status or notes
   */

  addPersistentFlags() {
    // Check if KYC flags exist and aren't already added
    if (this.progress?.kyc_check_flags__c) {
      const existingKycFlags = this.stepMessages.filter(
        (msg) => typeof msg === "object" && msg.flagType === "kyc"
      );

      if (existingKycFlags.length === 0) {
        // KYC flags not added yet, add them now
        const kycFlags = this.progress.kyc_check_flags__c.split(",");
        kycFlags.forEach((flag) => {
          if (flag.trim()) {
            const flagText = `KYC ${flag.trim()}`;
            const colors = this.getFlagColors("kyc", flagText);

            this.stepMessages.push({
              text: `   ${flagText}`,
              hasFlag: true,
              flagType: "kyc",
              iconColor: colors.iconColor,
              messageColor: colors.messageColor
            });
          }
        });
      }
    }

    // Check if SSN flags exist and aren't already added
    if (this.progress?.ssn_check_flags__c) {
      const existingSsnFlags = this.stepMessages.filter(
        (msg) => typeof msg === "object" && msg.flagType === "ssn"
      );

      if (existingSsnFlags.length === 0) {
        // SSN flags not added yet, add only status flags
        const ssnFlags = this.progress.ssn_check_flags__c.split(",");
        ssnFlags.forEach((flag) => {
          if (flag.trim() && flag.trim().toLowerCase().includes("status:")) {
            const flagText = `SSN ${flag.trim()}`;
            const colors = this.getFlagColors("ssn", flagText);

            this.stepMessages.push({
              text: `   ${flagText}`,
              hasFlag: true,
              flagType: "ssn",
              iconColor: colors.iconColor,
              messageColor: colors.messageColor
            });
          }
        });
      }
    }

    // Check if Criminal flags exist and aren't already added
    if (this.progress?.criminal_check_flags__c) {
      const existingCriminalFlags = this.stepMessages.filter(
        (msg) => typeof msg === "object" && msg.flagType === "criminal"
      );

      if (existingCriminalFlags.length === 0) {
        // Criminal flags not added yet, add simplified criminal check status
        const criminalFlags = this.progress.criminal_check_flags__c.split(",");

        // Extract DQ status and record count from flags
        let criminalDQ = null;
        let recordCount = 0;
        let isOboCase = false;

        for (const flag of criminalFlags) {
          const flagLower = flag.trim().toLowerCase();

          // Check for DQ status
          if (flagLower.includes("criminal record dq:")) {
            const dqMatch = flagLower.match(/criminal record dq:\s*(true|false)/);
            if (dqMatch) {
              criminalDQ = dqMatch[1] === "true";
            }
          }

          // Check for record count
          if (flagLower.includes("criminal records in the last 10 years:")) {
            const countMatch = flagLower.match(/criminal records in the last 10 years:\s*(\d+)/);
            if (countMatch) {
              recordCount = parseInt(countMatch[1], 10);
            }
          }

          // Check for OBO case
          if (flag.includes("(OBO Case)")) {
            isOboCase = true;
          }
        }

        // Generate simplified criminal check message
        if (criminalDQ !== null) {
          let flagText = "";
          let flagColor = "";

          if (criminalDQ === true && recordCount >= 1) {
            // Criminal Record DQ: true and records found
            flagText = "Criminal Check Failed";
            flagColor = "red";
          } else if (criminalDQ === false && recordCount >= 1) {
            // Criminal Record DQ: false but records found
            flagText = "Criminal Check Passed";
            flagColor = "yellow";
          } else if (criminalDQ === false && recordCount === 0) {
            // Criminal Record DQ: false and no records
            flagText = "Criminal Check Passed";
            flagColor = "green";
          } else {
            // Fallback for any other cases
            flagText = "Criminal Check Status Unknown";
            flagColor = "grey";
          }

          // Add OBO indicator if present
          if (isOboCase) {
            flagText += " (OBO Case)";
          }

          // Determine icon color based on flag color
          let iconColor = "";
          let messageColor = "";

          switch (flagColor) {
            case "red":
              iconColor = "slds-m-right_x-small flag-icon-red";
              messageColor = "flag-message-red";
              break;
            case "yellow":
              iconColor = "slds-m-right_x-small flag-icon-yellow";
              messageColor = "flag-message-yellow";
              break;
            case "green":
              iconColor = "slds-m-right_x-small flag-icon-green";
              messageColor = "flag-message-green";
              break;
            default:
              iconColor = "slds-m-right_x-small flag-icon-grey";
              messageColor = "flag-message-grey";
          }

          this.stepMessages.push({
            text: `   ${flagText}`,
            hasFlag: true,
            flagType: "criminal",
            iconColor: iconColor,
            messageColor: messageColor,
            isObo: isOboCase
          });
        }
      }
    }
  }

  /**
   * Determine flag color based on KYC check content
   * @param {string} flagText - The flag text to analyze
   * @returns {string} - CSS class name for the flag color
   */
  determineKycFlagColor(flagText) {
    const text = flagText.toLowerCase();

    // CRITICAL FLAGS - RED (Process stopping errors)
    if (text.includes("instant id status: reject")) {
      return "slds-m-right_x-small flag-icon-red";
    }

    // NON-CRITICAL FLAGS - YELLOW (Warnings but not process stopping)
    if (
      text.includes("phone finder status: reject") ||
      text.includes("email age status: reject") ||
      text.includes("valid phone: false") ||
      text.includes("email is valid: false") ||
      text.includes("primary phone is less than 6 months old: true") ||
      text.includes("email less than 6 months: true")
    ) {
      return "slds-m-right_x-small flag-icon-yellow";
    }

    // Check for Total Phones Seen pattern - Yellow if > 0, Grey if = 0
    const phonesMatch = text.match(/total phones seen in the last year: (\d+)/);
    if (phonesMatch) {
      const phoneCount = parseInt(phonesMatch[1]);
      if (phoneCount === 0) {
        return "slds-m-right_x-small flag-icon-grey";
      } else {
        return "slds-m-right_x-small flag-icon-yellow";
      }
    }

    // GREEN FLAGS (Good/Successful states)
    if (
      (text.includes("instant id status: pass") && text.includes("risk rating: low")) ||
      text.includes("phone finder status: pass") ||
      (text.includes("email age status: pass") && text.includes("risk rating: trusted")) ||
      text.includes("valid phone: true") ||
      text.includes("primary phone is less than 6 months old: false") ||
      text.includes("email is valid: true") ||
      text.includes("email less than 6 months: false")
    ) {
      return "slds-m-right_x-small flag-icon-green";
    }

    // Default to grey if no specific pattern matches
    return "slds-m-right_x-small flag-icon-grey";
  }

  /**
   * Determine flag color based on SSN check content
   * @param {string} flagText - The flag text to analyze
   * @returns {string} - CSS class name for the flag color
   */
  determineSsnFlagColor(flagText) {
    const text = flagText.toLowerCase();

    // Check if ANY SSN flag in this text indicates failure
    // If status is "fail", ALL SSN flags should be RED
    if (text.includes("status: fail")) {
      return "slds-m-right_x-small flag-icon-red";
    }

    // Check if ANY SSN flag in this text indicates success
    // If status is "pass", ALL SSN flags should be GREEN
    if (text.includes("status: pass")) {
      return "slds-m-right_x-small flag-icon-green";
    }

    // For individual flags, we need to check the overall SSN status from the progress record
    // This ensures ALL flags get the same color based on the overall result
    if (this.progress?.ssn_check_flags__c) {
      const allSsnFlags = this.progress.ssn_check_flags__c.toLowerCase();

      // If ANY flag contains "status: fail", make ALL flags red
      if (allSsnFlags.includes("status: fail")) {
        return "slds-m-right_x-small flag-icon-red";
      }

      // If ANY flag contains "status: pass", make ALL flags green
      if (allSsnFlags.includes("status: pass")) {
        return "slds-m-right_x-small flag-icon-green";
      }
    }

    // Default to grey if no status is found
    return "slds-m-right_x-small flag-icon-grey";
  }

  /**
   * Determine flag color based on Criminal check content
   * @param {string} flagText - The flag text to analyze
   * @returns {string} - CSS class name for the flag color
   */
  determineCriminalFlagColor(flagText) {
    const text = flagText.toLowerCase();

    // RED: If ANY Criminal flag indicates DQ: true, ALL Criminal flags should be RED
    if (text.includes("criminal record dq: true")) {
      return "slds-m-right_x-small flag-icon-red";
    }

    // Check the overall Criminal DQ status from ALL flags in the progress record
    if (this.progress?.criminal_check_flags__c) {
      const allCriminalFlags = this.progress.criminal_check_flags__c.toLowerCase();

      // If ANY flag contains "criminal record dq: true", make ALL flags red
      if (allCriminalFlags.includes("criminal record dq: true")) {
        return "slds-m-right_x-small flag-icon-red";
      }

      // If DQ is false, apply specific rules for individual flags
      if (allCriminalFlags.includes("criminal record dq: false")) {
        // GREEN: This specific flag is the DQ flag with false value
        if (text.includes("criminal record dq: false")) {
          return "slds-m-right_x-small flag-icon-green";
        }

        // YELLOW: Criminal records in the last 10 years with count > 0 (but DQ is false)
        if (text.includes("criminal records in the last 10 years:")) {
          // Extract the number after the colon
          const match = text.match(/criminal records in the last 10 years:\s*(\d+)/);
          if (match) {
            const count = parseInt(match[1]);
            if (count > 0) {
              return "slds-m-right_x-small flag-icon-yellow";
            } else if (count === 0) {
              return "slds-m-right_x-small flag-icon-grey";
            }
          }
        }

        // YELLOW: List criminal record categories (when records exist but DQ is false)
        if (
          text.includes("list criminal record categories") ||
          text.includes("criminal record categories:")
        ) {
          return "slds-m-right_x-small flag-icon-yellow";
        }

        // GREY: All other flags when DQ is false (default case)
        return "slds-m-right_x-small flag-icon-grey";
      }
    }

    // Default to grey if no DQ status is found
    return "slds-m-right_x-small flag-icon-grey";
  }

  /**
   * Get flag color and message color based on flag type and content
   * @param {string} flagType - Type of flag (kyc, ssn, criminal)
   * @param {string} flagText - The flag text content
   * @returns {object} - Object with iconColor and messageColor
   */
  getFlagColors(flagType, flagText) {
    let iconColor = "slds-m-right_x-small flag-icon-grey";
    let messageColor = "neutral-flag";

    switch (flagType) {
      case "kyc":
        iconColor = this.determineKycFlagColor(flagText);
        break;
      case "ssn":
        iconColor = this.determineSsnFlagColor(flagText);
        break;
      case "criminal":
        iconColor = this.determineCriminalFlagColor(flagText);
        break;
    }

    // Map icon color to message color
    switch (iconColor) {
      case "flag-icon-green":
        messageColor = "success-flag";
        break;
      case "flag-icon-red":
        messageColor = "error-flag";
        break;
      case "flag-icon-yellow":
        messageColor = "warning-flag";
        break;
      default:
        messageColor = "neutral-flag";
    }

    return { iconColor, messageColor };
  }

  async handleStep4BirthDateVerification() {
    if (this.isLoading) return;

    // Check if SSN check failed - prevent Step 4 from running
    if (this.ssnCheckFailed) {
      this.showToast("Error", "Cannot proceed to Step 4 - SSN check failed in Step 3.", "error");
      return;
    }

    try {
      this.isLoading = true;
      this.inProgressStep = this.currentStep;

      // Check if this is a retry
      const isRetry =
        this.progress.Step_4_Status__c === "Completed" ||
        this.progress.Step_4_Status__c === "Error";

      const startMessage = isRetry
        ? "Retrying Birth Date Verification..."
        : "Starting Birth Date Verification...";

      // Mark step as in progress with timestamp
      await this.updateStepWithTimestamp(this.currentStep, "In Progress", startMessage);

      // Check if we have the required vis_unique_id from Step 3
      if (!this.leadData?.fields?.[VIS_UNIQUE_ID_FIELD.fieldApiName]?.value) {
        throw new Error(
          "Missing required vis_unique_id from Step 3. Please complete Step 3 first."
        );
      }

      // First check if this is an OBO case by checking the Lead fields directly
      const callingForField = this.leadData?.fields?.Calling_for_yourself_or_someone_else__c?.value;
      const dateDeceasedField = this.leadData?.fields?.Date_Deceased__c?.value;

      const isPotentiallyObo =
        dateDeceasedField ||
        (callingForField && ["someone else", "loved one"].includes(callingForField.toLowerCase()));

      console.log("Potential OBO case detected from fields:", isPotentiallyObo);

      // Call the birth date reconciliation method
      console.log("Calling reconcileBirthDatesUI for Step 4...");
      const result = await reconcileBirthDatesUI({ leadId: this.recordId });

      console.log("Birth date reconciliation result:", result);

      // Get OBO status from result
      const isOboCase = result.is_obo === true;
      console.log("OBO case confirmed from API:", isOboCase);
      this.isOboCase = isOboCase;

      // Store error details for modal display
      this.dateErrorDetails = result;

      // Handle different result statuses
      switch (result.status) {
        case "SUCCESS":
          // Update step to completed with timestamp
          await this.updateStepWithTimestamp(
            this.currentStep,
            "Completed",
            `Birth Date Verification completed successfully. ${isOboCase ? "(OBO Case)" : ""}`
          );
          this.showToast(
            "Success",
            `Successfully verified the birthdates. ${isOboCase ? "(OBO Case)" : ""}`,
            "success"
          );
          break;

        case "MISSING_FIELDS":
        case "MISMATCH":
        case "VIS_MISMATCH":
          // Set the appropriate modal flag based on error type
          if (result.status === "MISSING_FIELDS") {
            this.showDateMissingModal = true;
          } else if (result.status === "MISMATCH") {
            this.showDateMismatchModal = true;
          } else {
            this.showVisDateMismatchModal = true;
          }

          // Update step to Error
          await this.updateStepWithTimestamp(
            this.currentStep,
            "Error",
            `Birth date verification failed: ${result.message} ${isOboCase ? "(OBO Case)" : ""}`
          );

          // Show error toast
          this.showToast(
            "Error",
            `Birth date verification failed: ${result.message} ${isOboCase ? "(OBO Case)" : ""}`,
            "error"
          );

          // Setup and show the birthdate editing modal
          this.objectApiName = "Lead";
          this.section = "Birth Dates";

          // Fetch fields before showing the modal
          await this.fetchFieldsStep4();

          // Show the modal with fields for editing
          this.isModalOpen3 = true;
          break;

        default:
          throw new Error(`Unexpected result status: ${result.status}`);
      }

      // Refresh record data
      getRecordNotifyChange([{ recordId: this.recordId }]);
      await this.loadProgress();
    } catch (error) {
      console.error("Error in Step 4:", error);
      await this.updateStepWithTimestamp(
        this.currentStep,
        "Error",
        `Birth Date Verification failed: ${this.reduceErrors(error)}`
      );
      this.showToast(
        "Error",
        `Birth Date Verification failed: ${this.reduceErrors(error)}`,
        "error"
      );

      // Also show the modal for unexpected errors
      this.objectApiName = "Lead";
      this.section = "Birth Dates";

      try {
        await this.fetchFieldsStep4();
        this.isModalOpen3 = true;
      } catch (modalError) {
        console.error("Error showing birthdate modal:", modalError);
      }

      await this.loadProgress();
    } finally {
      this.isLoading = false;
      this.inProgressStep = null;
    }
  }

  /**
   * Handle critical failure status updates separately from message preparation
   * Call this AFTER loadProgress but BEFORE prepareStepMessages
   */
  async handleCriticalFailures() {
    let needsReload = false;

    // DETECT and CHECK SSN failure in one step
    if (this.progress?.ssn_check_flags__c) {
      const ssnFlags = this.progress.ssn_check_flags__c.split(",");
      const hasSSNFailure = ssnFlags.some((flag) =>
        flag.trim().toLowerCase().includes("status: fail")
      );

      if (hasSSNFailure) {
        this.ssnCheckFailed = true; // Set the flag
        console.log("SSN Check Failed detected - setting flag to true");
        // Only update if status isn't Error yet
        if (this.progress.Step_3_Status__c !== "Error") {
          try {
            console.log("Updating Step 3 status to Error due to SSN failure");
            await this.updateStepWithTimestamp(
              this.currentStep,
              "Error",
              "SSN check failed - Process stopped."
            );
            this.showToast("Error", "SSN check failed. Process stopped.", "error");
            needsReload = true;
          } catch (error) {
            console.error("Error updating SSN failure status:", error);
          }
        }
      }
    }

    // DETECT and CHECK Criminal DQ failure in one step
    if (this.progress?.criminal_check_flags__c) {
      const criminalFlags = this.progress.criminal_check_flags__c.split(",");
      const hasCriminalDQ = criminalFlags.some((flag) =>
        flag.trim().toLowerCase().includes("criminal record dq: true")
      );

      if (hasCriminalDQ) {
        this.criminalCheckFailed = true; // Set the flag
        console.log("Criminal DQ detected - setting flag to true");

        // Only update if status isn't Error yet
        if (this.progress.Step_5_Status__c !== "Error") {
          try {
            console.log("Updating Step 5 status to Error due to Criminal DQ");
            await this.updateStepWithTimestamp(
              this.currentStep,
              "Error",
              "Criminal Record DQ flagged - Process stopped."
            );
            this.showToast("Error", "Criminal Record DQ flagged. Process stopped.", "error");
            needsReload = true;
          } catch (error) {
            console.error("Error updating Criminal DQ failure status:", error);
          }
        }
      }
    }

    // Only reload if we actually made changes
    if (needsReload) {
      const result = await getExistingProgress({ recordId: this.recordId });
      this.progress = JSON.parse(JSON.stringify(result));
    }
  }

  // Add this method to your class
  scrollToLatestMessage() {
    try {
      const scrollContainer = this.template.querySelector(".endless-scroll-log");
      if (scrollContainer) {
        // Scroll to the bottom of the container
        scrollContainer.scrollTop = scrollContainer.scrollHeight;
      }
    } catch (error) {
      console.error("Error scrolling to latest message:", error);
    }
  }

  /**
   * Get CSS class for flag message text
   */
  get flagMessageClass() {
    return "slds-col flag-message";
  }

  // Add this getter method to check if current record is a Client
  get isClientRecord() {
    // Check if objectApiName is directly 'Client'
    if (this.objectApiName === "Client") {
      return true;
    }

    // Also check recordObjectName which gets set during loadProgress()
    if (this.recordObjectName === "Client") {
      return true;
    }

    return false;
  }
}