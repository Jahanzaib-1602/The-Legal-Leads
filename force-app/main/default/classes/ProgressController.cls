public with sharing class ProgressController {
  /**
   * Retrieves the existing Progress__c record for a given Lead or Client record.
   */
  @AuraEnabled
  public static Progress__c getExistingProgress(Id recordId) {
    List<Progress__c> records = [
      SELECT
        Id,
        Prospect__c,
        Client__c,
        Step_1_Status__c,
        Step_1_Notes__c,
        Step_2_Status__c,
        Step_2_Notes__c,
        Step_3_Status__c,
        Step_3_Notes__c,
        Step_4_Status__c,
        Step_4_Notes__c,
        Step_5_Status__c,
        Step_5_Notes__c,
        Step_6_Status__c,
        Step_6_Notes__c,
        Step_7_Status__c,
        Step_7_Notes__c,
        Step_8_Status__c,
        Step_8_Notes__c,
        kyc_check_flags__c,
        ssn_check_flags__c,
        criminal_check_flags__c
      FROM Progress__c
      WHERE Prospect__c = :recordId OR Client__c = :recordId
      LIMIT 1
    ];

    return records.isEmpty() ? null : records[0];
  }

  /**
   * Handle updating the Progress Bar Id on Lead record
   * when a Progress__c record is created for the first time.
   */
  @AuraEnabled
  public static void updateProgressBarIdOnLead(Id leadId, Id progressId) {
    Lead leadRecord = [SELECT Id, progress_bar_id__c FROM Lead WHERE Id = :leadId LIMIT 1];
    leadRecord.progress_bar_id__c = progressId;
    update leadRecord;
  }

  /**
   * Step 1: Verify that Lead PII
   * Section Name: Lead Contact Information needs to be verified manually by agent
   * while they are on the phone with the lead.
   *
   * 1- When they click, pop up will advise them to verify the Lead Contact Information
   * 2- When they click 'Acknowledge', it will create a Progress__c record Step_1_Status__c = 'in progress'
   * 3- LWC anchor will scroll into view the Lead Contact Information section [NOT WORKING YET, Salesforce limitation]
   * 4- Once the agent verifies the Lead Contact Information, they will click 'Complete' to move to Step 2
   *
   * This step will always pass, but its on the agents to verify the Lead Contact Information during call,
   * Training will be provided to agents to ensure they understand the importance of this step.
   */
  @AuraEnabled
  public static Map<String, Object> verifyLeadContactInformation(Id recordId) {
    Map<String, Object> result = new Map<String, Object>();

    try {
      // Get the existing progress or create a new one
      Progress__c progress = getExistingProgress(recordId);
      if (progress == null) {
        progress = createProgressIfNeeded(recordId);
      }

      // Update the status to "In Progress"
      progress.Step_1_Status__c = 'In Progress';
      update progress;

      // Return the progress record and section to scroll to
      result.put('success', true);
      result.put('progress', progress);
      result.put('scrollToSection', 'leadContactSection');
      result.put('message', 'Please verify all Lead Contact Information fields.');
    } catch (Exception e) {
      result.put('success', false);
      result.put('error', e.getMessage());
    }

    return result;
  }

  /**
   * Step 2 - KYC Verification
   *
   * This method initiates the KYC verification process for a Lead record.
   * It calls the KycVerification.startFromLeadRecord() method and updates the progress status.
   *
   * @param recordId The ID of the Lead record to verify
   * @return Map<String, Object> containing success status, progress record, and any error messages
   */
  @AuraEnabled
  public static Map<String, Object> kycVerification(Id recordId) {
    Map<String, Object> result = new Map<String, Object>();

    try {
      // Get the existing progress or create a new one
      Progress__c progress = getExistingProgress(recordId);
      if (progress == null) {
        progress = createProgressIfNeeded(recordId);
      }

      // Update the status to "In Progress"
      progress.Step_2_Status__c = 'In Progress';
      progress.Step_2_Notes__c =
        'KYC verification initiated - ' + DateTime.now().format('MM/dd/yyyy HH:mm:ss');
      update progress;

      // Initiate the KYC verification process
      KycVerification.startFromLeadRecord(recordId);

      // Return success result
      result.put('success', true);
      result.put('progress', progress);
      result.put('message', 'KYC verification process initiated successfully.');
    } catch (Exception e) {
      result.put('success', false);
      result.put('error', e.getMessage());
      System.debug('Error in KYC verification: ' + e.getMessage());
    }

    return result;
  }

  /**
   * Step 3 - Background Verification - Person Search
   *
   * 1- When the the KYC button is clicked, person search will be initiated
   * 2- It will pull all Person Search and add them to vis_ fields that will be used by Med Verification
   * 3- Handles in place, will result in an in progress status: If 2 or more results are found,
   *       - TODO: Add a retry mechanism?
   * 4- If no results are found, it will return an error message and status will be failed. Allow continue for now.
   */
  @AuraEnabled
  public static Map<String, Object> personSearch(Id recordId) {
    Map<String, Object> result = new Map<String, Object>();

    try {
      // Get the existing progress or create a new one
      Progress__c progress = getExistingProgress(recordId);
      if (progress == null) {
        progress = createProgressIfNeeded(recordId);
      }

      // Update the status to "In Progress"
      progress.Step_3_Status__c = 'In Progress';
      progress.Step_3_Notes__c = 'Person Search initiated';
      update progress;

      // Initiate the Person Search process using PersonSearchResult
      PersonSearchResult.startFromLeadRecord(recordId);

      // Return success result
      result.put('success', true);
      result.put('progress', progress);
      result.put('message', 'Person Search process initiated successfully.');
    } catch (Exception e) {
      result.put('success', false);
      result.put('error', e.getMessage());
      System.debug('Error in Person Search: ' + e.getMessage());
    }

    return result;
  }

  /**
   * Step 5 ID Fraud and Criminal Check
   * This step will perform an Id Fraud check and Criminal Check
   * It will run the final Compliance checks before moving to Medical Records
   */
  @AuraEnabled
  public static Map<String, Object> idFraudAndCriminalVerification(Id recordId) {
    Map<String, Object> result = new Map<String, Object>();

    try {
      // Get the existing progress or create a new one
      Progress__c progress = getExistingProgress(recordId);
      if (progress == null) {
        progress = createProgressIfNeeded(recordId);
      }

      // Update the status to "In Progress"
      progress.Step_5_Status__c = 'In Progress';
      progress.Step_5_Notes__c = 'ID Fraud and Criminal verification initiated';
      update progress;

      // Initiate the ID Fraud and Criminal verification process
      IdFraudAndCriminalVerification.startFromLeadRecord(recordId);

      // Return success result
      result.put('success', true);
      result.put('progress', progress);
      result.put('message', 'ID Fraud and Criminal verification process initiated successfully.');
    } catch (Exception e) {
      result.put('success', false);
      result.put('error', e.getMessage());
      System.debug('Error in ID Fraud and Criminal verification: ' + e.getMessage());
    }

    return result;
  }

  /**
   * Step 6 - Patient Authorization
   * This step will verify the patient's authorization for medical record access.
   *
   * Send the HIPAA Form Via email from Salesforce Record for Signing
   */
  @AuraEnabled
  public static Map<String, Object> checkForSignedHIPAADoc(Id leadId, String docTitle) {
    Map<String, Object> result = new Map<String, Object>{ 'found' => false };

    try {
      // Query ContentDocumentLinks for this lead that match the document title pattern
      List<ContentDocumentLink> links = [
        SELECT Id, ContentDocument.Title
        FROM ContentDocumentLink
        WHERE LinkedEntityId = :leadId AND ContentDocument.Title LIKE :('%' + docTitle + '%')
        LIMIT 1
      ];

      if (!links.isEmpty()) {
        result.put('found', true);
        result.put('documentTitle', links[0].ContentDocument.Title);
      }
    } catch (Exception e) {
      result.put('error', e.getMessage());
    }

    return result;
  }
  @AuraEnabled
  public static Map<String, Object> checkForSignedHIPAAforBothDoc(Id leadId, String docTitle1,String docTitle2) {
    Map<String, Object> result = new Map<String, Object>{ 'found' => false };

    try {
      // Query ContentDocumentLinks for this lead that match the document title pattern
      List<ContentDocumentLink> links = [
        SELECT Id, ContentDocument.Title
        FROM ContentDocumentLink
        WHERE LinkedEntityId = :leadId AND (ContentDocument.Title LIKE :('%' + docTitle1 + '%') OR ContentDocument.Title LIKE :('%' + docTitle2 + '%'))
        LIMIT 2
      ];

      if (links.size() == 2) {
        result.put('found', true);
        result.put('documentTitle1', links[0].ContentDocument.Title);
        result.put('documentTitle2', links[1].ContentDocument.Title);
      }
      else if(links.size() == 1) {
        result.put('found', false);
        result.put('documentTitle1', links[0].ContentDocument.Title);
      }
    } catch (Exception e) {
      result.put('error', e.getMessage());
    }

    return result;
  }

  /**
   * Step 7 - Medical Record Verification
   *
   * 1- When Clicked, this final step will verify the Medical Records
   * 2- It will wait from an API response in order to give Green, Yellow, or Red status
   * 3- If the API returns a Green status, if medical records are found for the lead
   * 4- If the API returns a Yellow status, if some medical records are found but not all
   * 5- If the API returns a Red status, if no medical records are found for the lead
   */

  /**
   * ============================================
   * ============HELPER METHODS Start============
   * Separate methods into a new file for better
   * Readability and Maintainability
   * ============================================
   */
  /**
   * Lexis Nexis - Identity Fraud Report and Criminal Search Step 2
   * Will return the identity fraud report and criminal search results based on the provided parameters.
   */
  // @AuraEnabled
  // public static Map<String, Object> idFraudCriminalSearch(Id recordId) {
  //   return VerificationBackgroundSearch.idFraudCriminalSearch(recordId);
  // }

  @AuraEnabled
  public static Progress__c createProgressIfNeeded(Id recordId) {
    Progress__c progress = new Progress__c();
    Schema.SObjectType sObjType = recordId.getSObjectType();
    if (sObjType == Lead.SObjectType) {
      progress.Prospect__c = recordId;
    } else if (sObjType == Client__c.SObjectType) {
      progress.Client__c = recordId;
    }
    insert progress;
    return progress;
  }

  /**
   * Step 4 Helper - Check if HIPAA form PDF has been attached by webhook.
   * Returns TRUE if Patient Authorization Form exists on the Lead.
   */
  @AuraEnabled(cacheable=false)
  public static Boolean isHipaaFormAttached(Id leadId) {
    try {
      List<ContentDocumentLink> links = [
        SELECT Id, ContentDocument.Title
        FROM ContentDocumentLink
        WHERE
          LinkedEntityId = :leadId
          AND ContentDocument.Title LIKE 'Patient Authorization Form -%'
        LIMIT 1
      ];
      return !links.isEmpty();
    } catch (Exception e) {
      System.debug('Error checking HIPAA form: ' + e.getMessage());
      return false;
    }
  }

  @AuraEnabled
  public static Progress__c updateStepStatus(
    Id progressId,
    Integer stepNumber,
    String status,
    String note
  ) {
    Progress__c progress = [
      SELECT
        Id,
        Step_1_Status__c,
        Step_1_Notes__c,
        Step_2_Status__c,
        Step_2_Notes__c,
        Step_3_Status__c,
        Step_3_Notes__c,
        Step_4_Status__c,
        Step_4_Notes__c,
        Step_5_Notes__c,
        Step_5_Status__c,
        Step_6_Status__c,
        Step_6_Notes__c,
        Step_7_Status__c,
        Step_7_Notes__c,
        Step_8_Notes__c,
        Step_8_Status__c,
        Prospect__c,
        Client__c
      FROM Progress__c
      WHERE Id = :progressId
      LIMIT 1
    ];

    switch on stepNumber {
      when 1 {
        progress.Step_1_Status__c = status;
        progress.Step_1_Notes__c = note;
      }
      when 2 {
        progress.Step_2_Status__c = status;
        progress.Step_2_Notes__c = note;
      }
      when 3 {
        progress.Step_3_Status__c = status;
        progress.Step_3_Notes__c = note;
      }
      when 4 {
        progress.Step_4_Status__c = status;
        progress.Step_4_Notes__c = note;
      }
      when 5 {
        progress.Step_5_Status__c = status;
        progress.Step_5_Notes__c = note;
      }
      when 6 {
        progress.Step_6_Status__c = status;
        progress.Step_6_Notes__c = note;
      }
      when 7 {
        progress.Step_7_Status__c = status;
        progress.Step_7_Notes__c = note;
      }
      when 8 {
        progress.Step_8_Status__c = status;
        progress.Step_8_Notes__c = note;
      }
      when else {
        throw new AuraHandledException('Invalid step number: ' + stepNumber);
      }
    }

    update progress;

    //If Step 3 failed, send the failure email safely
    // if (stepNumber == 3 && status == 'Error') {
    //   try {
    //     Id leadId = progress.Prospect__c != null ? progress.Prospect__c : progress.Client__c;
    //     sendFailureEmail(leadId, note);
    //   } catch (Exception e) {
    //     System.debug('Failed to send error email: ' + e.getMessage());
    //   }
    // }

    return [
      SELECT
        Id,
        Step_1_Status__c,
        Step_1_Notes__c,
        Step_2_Status__c,
        Step_2_Notes__c,
        Step_3_Status__c,
        Step_3_Notes__c,
        Step_4_Status__c,
        Step_4_Notes__c,
        Step_5_Status__c,
        Step_5_Notes__c,
        Step_6_Status__c,
        Step_6_Notes__c,
        Step_7_Status__c,
        Step_7_Notes__c,
        Step_8_Notes__c,
        Step_8_Status__c,
        Prospect__c,
        Client__c
      FROM Progress__c
      WHERE Id = :progress.Id
    ];
  }

  public static void sendFailureEmail(Id recordId, String stepNote) {
    System.debug('Querying lead with ID: ' + recordId);
    Client__c leadRecord = [
      SELECT Id, Name, Email__c, Phone__c, Plaid_ID__c
      FROM Client__c
      WHERE Id = :recordId
      LIMIT 1
    ];

    System.debug('Lead found: ' + leadRecord.Name);
    String subject = 'Lead Progress Failed: ' + leadRecord.Name;

    URL orgUrl = System.URL.getOrgDomainUrl();
    String recordLink = orgUrl.toExternalForm() + '/' + leadRecord.Id;

    String body =
      '<div style="font-family:Arial; font-size:14px;">' +
      '<p>Hello,</p>' +
      '<p>The following lead failed during the progress workflow:</p>' +
      '<ul>' +
      '<li><strong>Name:</strong> ' +
      leadRecord.Name +
      '</li>' +
      '<li><strong>Email:</strong> ' +
      leadRecord.Email__c +
      '</li>' +
      '<li><strong>Phone:</strong> ' +
      leadRecord.Phone__c +
      '</li>';

    if (leadRecord.Plaid_ID__c != null) {
      body += '<li><strong>Plaid ID:</strong> ' + leadRecord.Plaid_ID__c + '</li>';
    }

    body +=
      '</ul>' +
      '<p><strong>Failure Reason:</strong></p>' +
      '<p>' +
      stepNote +
      '</p>' +
      '<p><a href="' +
      recordLink +
      '" ' +
      'style="padding: 10px 15px; background-color: #0070d2; color: white; text-decoration: none; border-radius: 5px;">' +
      'View Record in Salesforce</a></p>' +
      '<p>Thanks,<br/>Your Salesforce Bot</p></div>';

    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
    mail.setToAddresses(new List<String>{ 'bernal.a@thelegalleads.com' });
    mail.setSubject(subject);
    mail.setHtmlBody(body);

    Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ mail });
  }
}