/**
 * ==============================================================================
 * @Project Name: Idverify Progress Bar STEP 2
 * @File Name: KycVerification.cls
 * @Description: Class to Handle making a call to the KYC Verification Service
 *               for Idverify system.
 * @author: Alejandro Bernal
 * @modified By: Alejandro Bernal
 * @modification counter: 1
 * @Last Modified On: September 19, 2025
 * @Modification Log: Added the save KYC checks to Progress Bar notes.
 *==============================================================================
 *    Date    |      Author      |  Version
 *==============================================================================
 * 09/12/2025 | Alejandro Bernal |  Initial Version 1.0
 *==============================================================================
 **/
public with sharing class KycVerification implements Queueable, Database.AllowsCallouts {
  private String endpoint;
  private String authToken;
  private String orgId;
  private String apiKey;
  private Map<String, Object> postData;
  private Id leadId;

  // Constructor
  public KycVerification(Map<String, Object> postData, Id leadId, Lead leadRecord) {
    this.endpoint = buildEndpointWithQueryParams(leadRecord);
    this.authToken = System.Label.ID_Verify_Auth_Token;
    // this.orgId = System.Label.Org_Id_Test;
    // Prod: this.orgId = System.Label.DDP_OORG_ID_PROD;
    // this.apiKey = System.Label.DDP_API_KEY_Test;
    // PROD: this.apiKey = System.Label.DDP_API_KEY_PROD;
    this.postData = postData;
    this.leadId = leadId;
  }

  // Helper method to build endpoint with conditional query parameters
  private String buildEndpointWithQueryParams(Lead leadRecord) {
    String baseEndpoint = System.Label.Kyc_Verification_API;

    // Check if both MongoDB IDs exist and are not null
    if (
      String.isNotBlank(leadRecord.mongo_id__c) &&
      String.isNotBlank(leadRecord.mongo_compliance_id__c)
    ) {
      baseEndpoint +=
        '?raw_response_id=' +
        leadRecord.mongo_id__c +
        '&compliance_checks_id=' +
        leadRecord.mongo_compliance_id__c;
    }

    return baseEndpoint;
  }

  // The execute method to call the KYC Verification Service
  public void execute(QueueableContext context) {
    try {
      Http http = new Http();
      HttpRequest request = new HttpRequest();
      request.setEndpoint(endpoint);
      request.setMethod('POST');
      request.setHeader('Content-Type', 'application/json');
      request.setHeader('Authorization', 'Bearer ' + authToken);
      request.setTimeout(120000);

      // Serialize the postData map to JSON
      request.setBody(JSON.serialize(postData));

      HttpResponse response = http.send(request);

      System.debug('KYC API Response Status: ' + response.getStatusCode());
      System.debug('KYC API Response Body: ' + response.getBody());

      // Process the response and update Lead record if successful
      if (response.getStatusCode() == 200 && leadId != null) {
        processResponseAndUpdateLead(response.getBody());
      }
    } catch (Exception e) {
      System.debug('KYC Verification callout failed: ' + e.getMessage());
    }
  }

  // Method to process API response and update Lead record
  private void processResponseAndUpdateLead(String responseBody) {
    try {
      // Parse the JSON response
      Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(
        responseBody
      );

      // Extract MongoDB details
      Map<String, Object> mongoDetails = (Map<String, Object>) responseData.get('mongodb_details');

      if (mongoDetails != null) {
        String rawResponseId = (String) mongoDetails.get('raw_response_id');
        String complianceChecksId = (String) mongoDetails.get('compliance_checks_id');
        String message = (String) mongoDetails.get('message');

        // Update the Lead record
        updateLeadRecord(rawResponseId, complianceChecksId, message);

        // get progress id from lead
        Lead leadRecord = [SELECT progress_bar_id__c FROM Lead WHERE Id = :leadId LIMIT 1];
        if (leadRecord != null) {
          Id progressId = leadRecord.progress_bar_id__c;
          saveKycFlags(responseBody, progressId);
        }
      }
    } catch (Exception e) {
      System.debug('Error processing KYC response: ' + e.getMessage());
    }
  }

  // Method to update Lead record with MongoDB details
  private void updateLeadRecord(
    String mongoId,
    String mongoComplianceId,
    String mongoStatusMessage
  ) {
    try {
      Lead leadToUpdate = new Lead(
        Id = leadId,
        mongo_id__c = mongoId,
        mongo_compliance_id__c = mongoComplianceId,
        mongo_status_message__c = mongoStatusMessage
      );

      update leadToUpdate;
      System.debug('Lead record updated successfully with MongoDB details');
    } catch (Exception e) {
      System.debug('Error updating Lead record: ' + e.getMessage());
    }
  }

  // Static method to enqueue the job with data from a Lead record
  public static void startFromLeadRecord(Id leadId) {
    try {
      // Query the Lead record with required fields
      Lead leadRecord = [
        SELECT
          Id,
          First_Name__c,
          Middle_Name__c,
          Last_Name__c,
          Gender__c,
          Street__c,
          City__c,
          State__c,
          Zip_Code__c,
          Social_Security__c,
          Email,
          Birth_Date__c,
          Phone,
          mongo_id__c,
          mongo_compliance_id__c
        FROM Lead
        WHERE Id = :leadId
        LIMIT 1
      ];

      // Build the postData map using Lead record fields
      Map<String, Object> postData = buildPayloadFromLead(
        leadRecord,
        System.Label.Org_Id_Test,
        System.Label.DDP_API_KEY_Test
      );
      // Enqueue the job with Lead ID and Lead record for query parameter building
      System.enqueueJob(new KycVerification(postData, leadId, leadRecord));
    } catch (Exception e) {
      System.debug('Error starting KYC verification from Lead record: ' + e.getMessage());
    }
  }

  // Helper method to build payload from Lead record
  private static Map<String, Object> buildPayloadFromLead(
    Lead leadRecord,
    String orgId,
    String apiKey
  ) {
    Map<String, Object> postData = new Map<String, Object>{
      'org_id' => orgId,
      'api_key' => apiKey,
      'account_first_name' => leadRecord.First_Name__c,
      'account_last_name' => leadRecord.Last_Name__c,
      'account_address_street1' => leadRecord.Street__c,
      'account_address_city' => leadRecord.City__c,
      'account_address_state' => leadRecord.State__c,
      'account_address_zip' => leadRecord.Zip_Code__c,
      'national_id_type' => 'US_SSN',
      'account_telephone' => leadRecord.Phone,
      'account_date_of_birth' => formatDateForAPI(leadRecord.Birth_Date__c),
      'account_email' => leadRecord.Email,
      'policy' => '',
      'service_type' => 'basic',
      'input_ip_address' => '192.168.2.32',
      'output_format' => 'json'
    };

    // Only add Social Security if it exists and is not null
    if (String.isNotBlank(leadRecord.Social_Security__c)) {
      postData.put('national_id_number', leadRecord.Social_Security__c);
    }

    return postData;
  }

  // Helper method to convert date from MM/DD/YYYY to YYYYMMDD format
  @TestVisible
  private static String formatDateForAPI(String birthDate) {
    if (String.isBlank(birthDate)) {
      return '';
    }

    try {
      // Parse the date string (assuming MM/DD/YYYY format)
      Date parsedDate = Date.parse(birthDate);

      return String.valueOf(parsedDate.year()) +
        String.valueOf(parsedDate.month()).leftPad(2, '0') +
        String.valueOf(parsedDate.day()).leftPad(2, '0');
    } catch (Exception e) {
      System.debug('Error parsing date: ' + birthDate + ', Error: ' + e.getMessage());
      return '';
    }
  }

  // add kyc checks to the progress object
  private void saveKycFlags(String responseBody, Id progressId) {
    try {
      Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(
        responseBody
      );

      // Extract main checks
      Map<String, Object> instantId = (Map<String, Object>) responseData.get('instant_id');
      Map<String, Object> phoneFinder = (Map<String, Object>) responseData.get('phone_finder');
      Map<String, Object> emailAge = (Map<String, Object>) responseData.get('email_age');
      Map<String, Object> phoneEmailChecks = (Map<String, Object>) responseData.get(
        'phone_email_checks'
      );

      String kycChecks =
        'Instant Id Status: ' +
        (String) instantId.get('review_status') +
        ' Risk Rating: ' +
        (String) instantId.get('risk_rating') +
        ',' +
        ' phone finder Status: ' +
        (String) phoneFinder.get('review_status') +
        ' Risk Rating: ' +
        (String) phoneFinder.get('risk_rating') +
        ',' +
        ' email age Status: ' +
        (String) emailAge.get('review_status') +
        ' Risk Rating: ' +
        (String) emailAge.get('risk_rating') +
        ',' +
        ' Valid Phone: ' +
        String.valueOf(phoneEmailChecks.get('is_phone_valid')) +
        ',' +
        ' Total Phones Seen in the last year: ' +
        String.valueOf(phoneEmailChecks.get('num_phone_seen_in_last_year')) +
        ',' +
        ' Primary Phone is Less than 6 Months Old: ' +
        String.valueOf(phoneEmailChecks.get('is_phone_less_than_6_months_old')) +
        ',' +
        ' Email is Valid: ' +
        String.valueOf(phoneEmailChecks.get('is_email_valid')) +
        ',' +
        ' Email less than 6 months: ' +
        String.valueOf(phoneEmailChecks.get('is_email_less_than_6_months_old'));

      // Update Progress__c record
      Progress__c progress = [
        SELECT Id, kyc_check_flags__c
        FROM Progress__c
        WHERE Id = :progressId
        LIMIT 1
      ];
      progress.kyc_check_flags__c = kycChecks;
      update progress;
    } catch (Exception e) {
      System.debug('Error saving KYC checks to Progress: ' + e.getMessage());
    }
  }
}