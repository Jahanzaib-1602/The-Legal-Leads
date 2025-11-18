/**
 * ==============================================================================
 * @Project Name: Idverify Progress Bar STEP 5
 * @File Name: IdFraudAndCriminalVerification.cls
 * @Description: Class to Handle making a call to the ID Fraud and Criminal Verification API
 *               for Idverify system.
 * @author: Alejandro Bernal
 * @modified By: Alejandro Bernal
 * @modification counter: 3
 * @Last Modified On: September 29, 2025
 * @Modification Log: Adding SSN Check Flags save to progress bar. Adding handle for OBO cases
 *                    Adding new enhanced Logic to check for OBO cases.
 *==============================================================================
 *    Date    |      Author      |  Version
 *==============================================================================
 * 09/12/2025 | Alejandro Bernal |  Initial Version 1.0
 *==============================================================================
 **/
public with sharing class IdFraudAndCriminalVerification implements Queueable, Database.AllowsCallouts {
  private String endpoint;
  private String authToken;
  private Map<String, Object> postData;
  private Id leadId;

  // Constructor
  public IdFraudAndCriminalVerification(Map<String, Object> postData, Id leadId, Lead leadRecord) {
    this.endpoint = buildEndpointWithQueryParams(leadRecord);
    this.authToken = System.Label.ID_Verify_Auth_Token;
    this.postData = postData;
    this.leadId = leadId;
  }

  // Helper method to build endpoint with conditional query parameters
  // Helper method to build endpoint with conditional query parameters
  private String buildEndpointWithQueryParams(Lead leadRecord) {
    // Determine if this is an OBO case
    Boolean isObo = isOboCase(leadRecord);
    // Select the appropriate base endpoint
    String baseEndpoint = isObo
      ? System.Label.Id_Fraud_and_Criminal_Search_OBO_API
      : System.Label.Id_Fraud_and_Criminal_Search_API;

    System.debug('Using ' + (isObo ? 'OBO' : 'standard') + ' endpoint: ' + baseEndpoint);

    // Add query parameters if MongoDB IDs exist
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

  // The execute method to call the ID Fraud and Criminal Verification API
  public void execute(QueueableContext context) {
    try {
      // Debug the payload before sending
      System.debug('ID Fraud and Criminal API Payload: ' + JSON.serializePretty(postData));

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

      System.debug('ID Fraud and Criminal API Response Status: ' + response.getStatusCode());
      System.debug('ID Fraud and Criminal API Response Body: ' + response.getBody());

      // Process the response and update Lead record if successful
      if (response.getStatusCode() == 200 && leadId != null) {
        processResponseAndUpdateLead(response.getBody());
        // Lookup Progress__c record related to this Lead
        Id progressId = null;
        try {
          Lead currentProgress = [
            SELECT Id, progress_bar_id__c
            FROM Lead
            WHERE Id = :leadId
            LIMIT 1
          ];
          progressId = currentProgress.progress_bar_id__c;
        } catch (Exception e) {
          System.debug('No Progress__c record found for Lead: ' + leadId);
        }
        if (progressId != null) {
          saveCriminalCheckFlags(response.getBody(), progressId);
        } else {
          System.debug('Progress__c Id not found, skipping criminal check flag save.');
        }
      }
    } catch (Exception e) {
      System.debug('ID Fraud and Criminal API callout failed: ' + e.getMessage());
    }
  }

  // Static method to enqueue the job with data from a Lead record
  public static void startFromLeadRecord(Id leadId) {
    try {
      // Query the Lead record with required fields including standard contact info
      
        
        Lead leadRecord = new LeadDataSelector().getLeadWithSensitiveData(leadId);
        /*
        Lead leadRecord = [
        SELECT
          Id,
          // Standard contact information - needed for both OBO and regular cases
          First_Name__c,
          Middle_Name__c,
          Last_Name__c,
          Birth_Date__c,
          Gender__c,
          Street__c,
          City__c,
          State__c,
          Zip_Code__c,
          Phone,
          Email,
          Social_Security__c,
          // API response IDs
          vis_unique_id__c,
          mongo_id__c,
          mongo_compliance_id__c,
          mongo_status_message__c,
          // OBO detection fields - only needed for detecting OBO status
          Date_Deceased__c,
          Calling_for_yourself_or_someone_else__c
        FROM Lead
        WHERE Id = :leadId
        LIMIT 1
      ];
        */
        

      // Build the postData map using Lead record fields
      Map<String, Object> postData = buildPayloadFromLead(leadRecord);

      // Enqueue the job with Lead ID and Lead record for query parameter building
      System.enqueueJob(new IdFraudAndCriminalVerification(postData, leadId, leadRecord));
    } catch (Exception e) {
      System.debug(
        'Error starting ID Fraud and Criminal Verification from Lead record: ' + e.getMessage()
      );
    }
  }

  // Helper method to build payload from Lead record
  private static Map<String, Object> buildPayloadFromLead(Lead leadRecord) {
    // Determine if this is an OBO case
    Boolean isObo = isOboCase(leadRecord);
    System.debug('Building payload for ' + (isObo ? 'OBO' : 'standard') + ' case');

    Map<String, Object> postData = new Map<String, Object>();

    if (!isObo) {
      // Regular case: Use vis_unique_id__c if it exists
      if (String.isNotBlank(leadRecord.vis_unique_id__c)) {
        postData.put('unique_id', leadRecord.vis_unique_id__c);
        System.debug('Using vis_unique_id__c from Lead: ' + leadRecord.vis_unique_id__c);
      } else {
        System.debug('No vis_unique_id__c found');
      }
    } else {
      // OBO case: Build full payload with LEAD CONTACT INFORMATION (not OBO fields)
      // This checks the identity of the person making the call
      System.debug('Building full payload for OBO case using caller information');

      // Extract caller data from lead record
      String firstName = leadRecord.First_Name__c;
      String middleName = leadRecord.Middle_Name__c;
      String lastName = leadRecord.Last_Name__c;
      String birthDateStr = leadRecord.Birth_Date__c;
      String street = leadRecord.Street__c;
      String city = leadRecord.City__c;
      String state = leadRecord.State__c;
      String zipCode = leadRecord.Zip_Code__c;
      String phone = leadRecord.Phone;

      // Parse date components
      Map<String, Integer> dobComponents = parseDateString(birthDateStr);
      Integer year = dobComponents.containsKey('Year') ? dobComponents.get('Year') : null;
      Integer month = dobComponents.containsKey('Month') ? dobComponents.get('Month') : null;
      Integer day = dobComponents.containsKey('Day') ? dobComponents.get('Day') : null;

      // Build DOB map if date components are available
      Map<String, Object> dobMap = new Map<String, Object>();
      if (year != null && month != null && day != null) {
        dobMap.put('Year', year);
        dobMap.put('Month', month);
        dobMap.put('Day', day);
      }

      // Build ID Fraud payload
      Map<String, Object> idFraudPayload = new Map<String, Object>{
        'IdentityFraudReportRequest' => new Map<String, Object>{
          'User' => new Map<String, Object>{
            'GLBPurpose' => '5',
            'DLPurpose' => '3',
            'MaxWaitSeconds' => 0
          },
          'ReportBy' => new Map<String, Object>{
            'Name' => new Map<String, Object>{ 'First' => firstName, 'Last' => lastName },
            'Address' => new Map<String, Object>{
              'StreetAddress1' => street,
              'City' => city,
              'State' => state,
              'Zip5' => zipCode
            },
            'Phone10' => phone,
            'DOB' => dobMap
          },
          'Options' => new Map<String, Object>{
            'IncludePhonesPlus' => false,
            'IncludeIdentityRisklevel' => false,
            'IncludeSourceRisklevel' => false,
            'IncludeVelocityRisklevel' => false
          }
        }
      };

      // Build Criminal Search payload
      Map<String, Object> criminalSearchPayload = new Map<String, Object>{
        'CrimSearchRequest' => new Map<String, Object>{
          'User' => new Map<String, Object>{
            'GLBPurpose' => '5',
            'DLPurpose' => '3',
            'MaxWaitSeconds' => 0
          },
          'SearchBy' => new Map<String, Object>{
            'Name' => new Map<String, Object>{ 'First' => firstName, 'Last' => lastName },
            'Address' => new Map<String, Object>{
              'StreetAddress1' => street,
              'City' => city,
              'State' => state,
              'Zip5' => zipCode
            },
            'DOB' => dobMap
          },
          'Options' => new Map<String, Object>{
            'StrictMatch' => false,
            'UseNicknames' => false,
            'IncludeAlsoFound' => true,
            'UsePhonetics' => false,
            'ReturnCount' => 20,
            'StartingRecord' => 0,
            // All the existing options remain the same...
            'ConvictionsOnly' => false
          }
        }
      };

      // Combine both payloads
      postData.put('id_fraud_payload', idFraudPayload);
      postData.put('criminal_search_payload', criminalSearchPayload);
    }

    return postData;
  }

  // Method to process API response and update Lead record
  private void processResponseAndUpdateLead(String responseBody) {
    try {
      // First log the raw response to see what we're getting
      System.debug('=== RAW RESPONSE BODY ===');
      System.debug('Length: ' + responseBody.length());
      System.debug('First 500 chars: ' + responseBody.left(500));

      if (responseBody.length() > 1000) {
        System.debug('Last 500 chars: ' + responseBody.right(500));
      }

      // Log the full response for OBO debugging
      if (
        responseBody.contains('"status":"complete"') &&
        responseBody.contains('"mongodb_details":null')
      ) {
        System.debug('⚠️ DETECTED OBO RESPONSE WITH NULL MONGODB_DETAILS ⚠️');
        System.debug(
          'This is an OBO case response but mongodb_details is null, will use message directly'
        );
      }

      // Enhanced debugging for mongodb_details extraction
      if (responseBody.contains('"mongodb_details"')) {
        System.debug('⚠️ FOUND mongodb_details IN RESPONSE ⚠️');
        // Extract just the mongodb_details section for debugging
        Integer startIndex = responseBody.indexOf('"mongodb_details"');
        Integer endIndex = responseBody.indexOf('}', startIndex) + 1;
        if (endIndex > startIndex) {
          String mongoDetailsSection = responseBody.substring(startIndex, endIndex);
          System.debug('MongoDB Details Section: ' + mongoDetailsSection);
        }
      } else {
        System.debug('⚠️ NO mongodb_details FOUND IN RESPONSE ⚠️');
      }

      // Parse the JSON response
      Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(
        responseBody
      );

      System.debug('🔍 PARSED RESPONSE STRUCTURE ANALYSIS:');
      System.debug('Response Keys: ' + responseData.keySet());

      // Check specifically for OBO response indicators
      if (responseData.containsKey('status')) {
        System.debug('🎯 Status field value: ' + responseData.get('status'));
      }
      if (responseData.containsKey('message')) {
        System.debug('🎯 Message field value: ' + responseData.get('message'));
      }
      if (responseData.containsKey('mongodb_details')) {
        System.debug('🎯 MongoDB Details field present: ' + responseData.get('mongodb_details'));
      } else {
        System.debug('🚨 NO mongodb_details field found in parsed response!');
      }
      if (responseData.containsKey('compliance_result')) {
        System.debug('🎯 Compliance Result field present: YES');
      }
      if (responseData.containsKey('id_criminal_check')) {
        System.debug('🎯 ID Criminal Check field present: YES');
      }

      // Enhanced OBO case detection - check for multiple indicators
      // Boolean isOboCase =
      //   responseData.containsKey('mongodb_details') ||
      //   (responseData.containsKey('compliance_result') &&
      //   !responseData.containsKey('id_criminal_check')) ||
      //   responseData.containsKey('_id') ||
      //   (responseData.containsKey('message') && !responseData.containsKey('messages')) ||
      //   (responseData.containsKey('status') &&
      //   String.valueOf(responseData.get('status')).equalsIgnoreCase('complete')) ||
      //   (responseData.containsKey('obo_case') &&
      //   Boolean.valueOf(String.valueOf(responseData.get('obo_case'))));
      Lead currentLead = [
        SELECT Id, Calling_for_yourself_or_someone_else__c, Date_Deceased__c
        FROM Lead
        WHERE Id = :leadId
        LIMIT 1
      ];
      Boolean isOboCase = isOboCase(currentLead);

      System.debug('OBO case detected by response structure: ' + isOboCase);

      // Check specifically for null mongodb_details in OBO response
      Boolean isOboWithNullMongoDetails =
        isOboCase &&
        responseData.containsKey('mongodb_details') &&
        responseData.get('mongodb_details') == null;

      if (isOboWithNullMongoDetails) {
        System.debug('⚠️ OBO case detected with null mongodb_details - using direct message flow');
      }

      // Log the status key specifically - crucial for OBO case detection
      if (responseData.containsKey('status')) {
        System.debug('Response status: ' + responseData.get('status'));
      }

      // Log if this is directly from the OBO API endpoint
      if (responseData.containsKey('message') && !responseData.containsKey('messages')) {
        System.debug(
          'Direct OBO API response detected with message: ' + responseData.get('message')
        );
      }

      // For OBO cases, the compliance data is in 'compliance_result'
      // For regular cases, it's in 'id_criminal_check'
      Map<String, Object> complianceData = new Map<String, Object>();

      if (isOboCase && responseData.containsKey('compliance_result')) {
        // OBO case structure
        Object complianceObj = responseData.get('compliance_result');
        if (complianceObj instanceof Map<String, Object>) {
          complianceData = (Map<String, Object>) complianceObj;
          System.debug('OBO Case: Using compliance_result for criminal check data');
        } else {
          System.debug('compliance_result exists but is not a Map: ' + complianceObj);
        }
      } else if (responseData.containsKey('id_criminal_check')) {
        // Regular case structure
        Object criminalCheckObj = responseData.get('id_criminal_check');
        if (criminalCheckObj instanceof Map<String, Object>) {
          complianceData = (Map<String, Object>) criminalCheckObj;
          System.debug('Regular Case: Using id_criminal_check for criminal check data');
        } else {
          System.debug('id_criminal_check exists but is not a Map: ' + criminalCheckObj);
        }
      } else {
        System.debug('Standard compliance data paths not found, searching deeper...');

        // Try to find criminal_check data at other locations
        if (responseData.containsKey('criminal_check')) {
          complianceData = responseData; // Use root if criminal_check is directly at root
          System.debug('Found criminal_check at root level');
        } else {
          // Look for criminal_check in any top-level object
          for (String key : responseData.keySet()) {
            Object value = responseData.get(key);
            if (value instanceof Map<String, Object>) {
              Map<String, Object> valueMap = (Map<String, Object>) value;
              System.debug('Checking ' + key + ' for criminal_check, keys: ' + valueMap.keySet());
              if (valueMap.containsKey('criminal_check')) {
                complianceData = valueMap;
                System.debug('Found criminal_check in ' + key);
                break;
              }
            }
          }
        }
      }

      // Log the compliance check data if we found it
      if (!complianceData.isEmpty()) {
        System.debug('Compliance Check Data Keys: ' + complianceData.keySet());
      } else {
        System.debug('No compliance data found in any expected location');
      }

      // Check for criminal check data - handle both structures with safer extraction
      if (complianceData.containsKey('criminal_check')) {
        Object criminalCheckObj = complianceData.get('criminal_check');
        if (criminalCheckObj instanceof Map<String, Object>) {
          Map<String, Object> criminalCheck = (Map<String, Object>) criminalCheckObj;
          System.debug('Criminal Check Details Keys: ' + criminalCheck.keySet());

          // Safely extract criminal record data with type checking
          Boolean criminalFound = false;
          if (criminalCheck.containsKey('criminal_record_found_in_dq_list')) {
            Object foundObj = criminalCheck.get('criminal_record_found_in_dq_list');
            if (foundObj instanceof Boolean) {
              criminalFound = (Boolean) foundObj;
            } else if (foundObj instanceof String) {
              // Handle string representations of booleans
              String foundStr = ((String) foundObj).toLowerCase();
              criminalFound = foundStr == 'true' || foundStr == 'yes' || foundStr == '1';
            } else if (foundObj instanceof Integer) {
              criminalFound = ((Integer) foundObj) > 0;
            }
            System.debug('Criminal Record Found in DQ List: ' + criminalFound);
          }

          Integer criminalRecords = 0;
          if (criminalCheck.containsKey('num_of_crim_records_within_10_years')) {
            Object recordsObj = criminalCheck.get('num_of_crim_records_within_10_years');
            if (recordsObj instanceof Integer) {
              criminalRecords = (Integer) recordsObj;
            } else if (recordsObj instanceof String) {
              // Handle string representations of numbers
              try {
                criminalRecords = Integer.valueOf((String) recordsObj);
              } catch (Exception e) {
                System.debug('Could not parse record count: ' + recordsObj);
              }
            } else if (recordsObj instanceof Decimal) {
              criminalRecords = ((Decimal) recordsObj).intValue();
            }
            System.debug('Number of Criminal Records (10 years): ' + criminalRecords);
          }

          List<Object> categories = new List<Object>();
          if (criminalCheck.containsKey('record_category')) {
            Object categoriesObj = criminalCheck.get('record_category');
            if (categoriesObj instanceof List<Object>) {
              categories = (List<Object>) categoriesObj;
            } else if (categoriesObj instanceof String) {
              // Handle single category as string
              categories.add(categoriesObj);
            }
            System.debug('Record Categories: ' + categories);
          }
        }
      }

      // Extract MongoDB message from response with enhanced extraction
      String mongoMessage = extractMongoMessage(responseData, currentLead);
      System.debug('🎯 FINAL EXTRACTED MongoDB message: "' + mongoMessage + '"');
      System.debug('🎯 Message extraction successful: ' + (String.isNotBlank(mongoMessage)));
      if (String.isBlank(mongoMessage)) {
        System.debug('🚨 MongoDB message extraction FAILED - will use fallback');
      }

      // Update Lead with MongoDB message (enhanced to ensure we always have a message)
      if (String.isNotBlank(mongoMessage)) {
        // For OBO cases, ensure the message indicates it's an OBO case
        if (isOboCase && !mongoMessage.toLowerCase().contains('obo')) {
          mongoMessage = mongoMessage + ' (OBO)';
          System.debug('Added OBO indicator to message: ' + mongoMessage);
        }
        updateLeadMongoMessage(leadId, mongoMessage);
      } else {
        System.debug('No MongoDB message extracted, using fallback message');
        // Provide a fallback message for OBO cases
        String fallbackMsg = isOboCase
          ? 'ID Fraud and Criminal checks completed (OBO)'
          : 'ID Fraud and Criminal checks completed';
        updateLeadMongoMessage(leadId, fallbackMsg);
      }
    } catch (Exception e) {
      System.debug(
        'Error processing ID Fraud and Criminal response: ' +
          e.getMessage() +
          '\n' +
          e.getStackTraceString()
      );

      // Even if we have an error, try to update the lead with an error status
      try {
        updateLeadMongoMessage(leadId, 'Verification processed with error');
      } catch (Exception ex) {
        System.debug('Failed to update lead with error message: ' + ex.getMessage());
      }
    }
  }

  // Extract MongoDB message from response - handles both OBO and non-OBO cases
  private static String extractMongoMessage(Map<String, Object> responseData, Lead leadRecord) {
    try {
      if (responseData == null) {
        System.debug('Response data is null');
        return '';
      }

      // Enhanced logging to understand response structure
      System.debug('Response keys: ' + responseData.keySet());

      // Determine if this is an OBO case by checking response structure
      // Check for mongodb_details, compliance_result, message or status fields which indicate OBO case
      Boolean isOboCase = isOboCase(leadRecord);
      // Boolean isOboCase =
      //   responseData.containsKey('mongodb_details') ||
      //   (responseData.containsKey('compliance_result') &&
      //   !responseData.containsKey('id_criminal_check')) ||
      //   responseData.containsKey('_id') ||
      //   (responseData.containsKey('message') && !responseData.containsKey('messages')) ||
      //   (responseData.containsKey('status') &&
      //   String.valueOf(responseData.get('status')).equalsIgnoreCase('complete')) ||
      //   (responseData.containsKey('obo_case') &&
      //   Boolean.valueOf(String.valueOf(responseData.get('obo_case'))));

      System.debug('Response structure indicates OBO case: ' + isOboCase);
      System.debug('Response top level keys: ' + responseData.keySet());

      if (isOboCase) {
        // OBO case: Extract from various potential locations in priority order

        // First check for direct message field - this is from OBO endpoint (/id-fraud-and-criminal-check-obo)
        if (responseData.containsKey('message')) {
          String message = String.valueOf(responseData.get('message'));
          if (String.isNotBlank(message)) {
            // Add OBO marker to make detection clearer if not already present
            if (!message.toLowerCase().contains('obo')) {
              message += ' (OBO)';
            }
            System.debug('Extracted message directly from OBO response: ' + message);
            return message;
          }
        }

        // Special case: OBO response with status complete but null mongodb_details
        if (
          responseData.containsKey('status') &&
          String.valueOf(responseData.get('status')).equalsIgnoreCase('complete') &&
          responseData.containsKey('mongodb_details') &&
          responseData.get('mongodb_details') == null
        ) {
          System.debug('OBO case with status complete but null mongodb_details detected');
          return 'ID Fraud and Criminal checks completed (OBO)';
        }

        // Then check mongodb_details.message
        if (responseData.containsKey('mongodb_details')) {
          Object mongoDetailsObj = responseData.get('mongodb_details');
          // Apex does not support getClass().getName(), so log type by instanceof checks
          if (mongoDetailsObj == null) {
            System.debug('🔍 OBO MongoDB Details is null');
          } else if (mongoDetailsObj instanceof Map<String, Object>) {
            System.debug('🔍 OBO MongoDB Details is a Map<String, Object>');
          } else if (mongoDetailsObj instanceof String) {
            System.debug('🔍 OBO MongoDB Details is a String');
          } else {
            System.debug(
              '🔍 OBO MongoDB Details is of unknown type: ' + String.valueOf(mongoDetailsObj)
            );
          }
          System.debug('🔍 OBO MongoDB Details Raw Value: ' + mongoDetailsObj);

          if (mongoDetailsObj == null) {
            System.debug('mongodb_details is null - this is the issue!');
          } else if (mongoDetailsObj instanceof Map<String, Object>) {
            Map<String, Object> mongoDetails = (Map<String, Object>) mongoDetailsObj;
            System.debug('mongodb_details keys: ' + mongoDetails.keySet());
            System.debug('mongodb_details full content: ' + mongoDetails);

            if (mongoDetails.containsKey('message')) {
              String message = String.valueOf(mongoDetails.get('message'));
              System.debug('🔍 Found message in mongodb_details: "' + message + '"');
              if (String.isNotBlank(message)) {
                // Add OBO marker if not already present
                if (!message.toLowerCase().contains('obo')) {
                  message += ' (OBO)';
                }
                System.debug(
                  'Extracted OBO MongoDB message from mongodb_details.message: ' + message
                );
                return message;
              }
            } else {
              System.debug(
                '🔍 No "message" key found in mongodb_details. Available keys: ' +
                mongoDetails.keySet()
              );
            }
          } else if (mongoDetailsObj instanceof String) {
            String message = (String) mongoDetailsObj;
            System.debug('🔍 MongoDB details is a string: "' + message + '"');
            if (String.isNotBlank(message)) {
              // Add OBO marker if not already present
              if (!message.toLowerCase().contains('obo')) {
                message += ' (OBO)';
              }
              System.debug(
                'Extracted OBO MongoDB message from mongodb_details as string: ' + message
              );
              return message;
            }
          } else {
            System.debug(
              '🔍 MongoDB details is unexpected type: ' + String.valueOf(mongoDetailsObj)
            );
          }
        } else {
          System.debug('🔍 OBO response does NOT contain mongodb_details key!');
          System.debug('🔍 Available response keys: ' + responseData.keySet());
        }

        // Try status_message as a fallback
        if (responseData.containsKey('status_message')) {
          String message = String.valueOf(responseData.get('status_message'));
          if (String.isNotBlank(message)) {
            // Add OBO marker if not already present
            if (!message.toLowerCase().contains('obo')) {
              message += ' (OBO)';
            }
            System.debug('Extracted OBO MongoDB message from status_message: ' + message);
            return message;
          }
        }

        // If we reach here, try to build a message from compliance_result if available
        if (responseData.containsKey('compliance_result')) {
          Map<String, Object> complianceResult;
          Object complianceObj = responseData.get('compliance_result');

          if (complianceObj instanceof Map<String, Object>) {
            complianceResult = (Map<String, Object>) complianceObj;

            // Try to extract compliance data
            List<String> messageParts = new List<String>();

            // Check for email count
            if (complianceResult.containsKey('email_count_in_the_last_year')) {
              Object emailCountObj = complianceResult.get('email_count_in_the_last_year');
              if (emailCountObj != null) {
                messageParts.add('Email count: ' + String.valueOf(emailCountObj));
              }
            }

            // Check for criminal check data
            if (complianceResult.containsKey('criminal_check')) {
              Object criminalObj = complianceResult.get('criminal_check');
              if (criminalObj instanceof Map<String, Object>) {
                Map<String, Object> criminalCheck = (Map<String, Object>) criminalObj;

                if (criminalCheck.containsKey('num_of_crim_records_within_10_years')) {
                  messageParts.add(
                    'Criminal records: ' +
                    String.valueOf(criminalCheck.get('num_of_crim_records_within_10_years'))
                  );
                }

                if (criminalCheck.containsKey('criminal_record_found_in_dq_list')) {
                  messageParts.add(
                    'DQ List: ' +
                    String.valueOf(criminalCheck.get('criminal_record_found_in_dq_list'))
                  );
                }
              }
            }

            if (!messageParts.isEmpty()) {
              String constructedMessage =
                'ID Fraud and Criminal checks completed (OBO). ' + String.join(messageParts, ', ');
              System.debug('Constructed OBO message from compliance data: ' + constructedMessage);
              return constructedMessage;
            }
          }
        }

        // Last resort default message for OBO case
        System.debug('Using default OBO message');
        return 'ID Fraud and Criminal checks completed (OBO)';
      } else {
        // Non-OBO case: Construct message from messages.id_fraud and messages.criminal
        if (!responseData.containsKey('messages')) {
          // Try to use status_message if messages is not found
          if (responseData.containsKey('status_message')) {
            return (String) responseData.get('status_message');
          }

          System.debug('Non-OBO case but no messages found');
          return 'Verification processed'; // Default message for non-OBO cases
        }

        Map<String, Object> messages;
        Object messagesObj = responseData.get('messages');

        if (messagesObj instanceof Map<String, Object>) {
          messages = (Map<String, Object>) messagesObj;

          String idFraudMsg = messages.containsKey('id_fraud') && messages.get('id_fraud') != null
            ? String.valueOf(messages.get('id_fraud'))
            : '';
          String criminalMsg = messages.containsKey('criminal') && messages.get('criminal') != null
            ? String.valueOf(messages.get('criminal'))
            : '';

          // Construct combined message
          String combinedMessage = '';
          if (String.isNotBlank(idFraudMsg)) {
            combinedMessage += idFraudMsg;
          }
          if (String.isNotBlank(criminalMsg)) {
            if (String.isNotBlank(combinedMessage)) {
              combinedMessage += '. ';
            }
            combinedMessage += criminalMsg;
          }

          System.debug('Extracted Non-OBO combined message: ' + combinedMessage);
          return String.isNotBlank(combinedMessage) ? combinedMessage : 'Verification processed';
        } else {
          System.debug('Messages is not a Map: ' + messagesObj);
          return 'Verification processed';
        }
      }
    } catch (Exception e) {
      System.debug(
        'ERROR in extractMongoMessage: ' + e.getMessage() + '\n' + e.getStackTraceString()
      );
      // Return a default message instead of empty string to ensure something gets saved
      return 'Verification process completed with exception';
    }
  }

  // Update Lead record with MongoDB message
  private static void updateLeadMongoMessage(Id leadId, String mongoMessage) {
    try {
      // Ensure we have a valid message - never save empty messages
      if (String.isBlank(mongoMessage)) {
        System.debug('MongoDB message is blank, using default message');
        mongoMessage = 'Verification processing completed';
      }

      // Detect if this is an OBO case from the message
      Boolean isOboCase = mongoMessage.toLowerCase().contains('obo');

      // Ensure OBO cases are properly marked in the message if they came from an OBO case
      // This is a safety check to ensure consistent formatting for reporting
      Lead leadRecord = [
        SELECT Id, Calling_for_yourself_or_someone_else__c, Date_Deceased__c
        FROM Lead
        WHERE Id = :leadId
        LIMIT 1
      ];
      Boolean shouldBeOboCase = isOboCase(leadRecord);

      // If our Lead record indicates this should be an OBO case but the message doesn't contain OBO, add it
      if (shouldBeOboCase && !isOboCase) {
        mongoMessage += ' (OBO)';
        System.debug(
          'Added missing OBO indicator to message based on Lead record: ' + mongoMessage
        );
        isOboCase = true;
      }

      // If Lead indicates it should NOT be an OBO case but message has OBO, remove it
      if (!shouldBeOboCase && isOboCase) {
        mongoMessage = mongoMessage.replace(' (OBO)', '').replace(' (OBO Case)', '');
        System.debug('Removed OBO indicator from message: ' + mongoMessage);
        isOboCase = false;
      }

      // Log the message before updating
      System.debug('Updating Lead ' + leadId + ' with MongoDB message: "' + mongoMessage + '"');
      System.debug('Message is for OBO case: ' + isOboCase);

      // Create the lead record to update
      Lead leadToUpdate = new Lead(Id = leadId, mongo_status_message__c = mongoMessage);

      // Perform the update
      update leadToUpdate;

      // Log successful update
      System.debug(
        'Successfully updated Lead ' + leadId + ' with MongoDB message: "' + mongoMessage + '"'
      );
    } catch (Exception e) {
      // Log the error in detail
      System.debug('Error updating Lead with MongoDB message: ' + e.getMessage());
      System.debug('Error stack trace: ' + e.getStackTraceString());
    }
  }

  // Static method to enqueue the job with hardcoded values (kept for backward compatibility)
  public static void startIdFraudAndCriminalVerification() {
    Map<String, Object> postData = new Map<String, Object>{ 'unique_id' => '001073608622' };
    // Note: This method now requires Lead record, so we'll create a minimal constructor for backward compatibility
    System.debug(
      'Warning: Using deprecated method. Consider using startFromLeadRecord(Id leadId) instead.'
    );

    // Create a minimal Lead record for backward compatibility
    Lead dummyLead = new Lead(mongo_id__c = '', mongo_compliance_id__c = '');
    System.enqueueJob(new IdFraudAndCriminalVerification(postData, null, dummyLead));
  }

  // Save the criminal check compliance flags to Progress__c record
  private void saveCriminalCheckFlags(String responseBody, Id progressId) {
    try {
      Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(
        responseBody
      );

      // Enhanced detection for OBO cases
      Lead leadRecord = [
        SELECT Id, Calling_for_yourself_or_someone_else__c, Date_Deceased__c
        FROM Lead
        WHERE Id = :leadId // You need to make leadId accessible in this method
        LIMIT 1
      ];

      Boolean isOboCase = isOboCase(leadRecord);

      System.debug(
        'OBO case detected in saveCriminalCheckFlags: ' +
          isOboCase +
          ' (keys: ' +
          responseData.keySet() +
          ')'
      );

      // Get the right data source based on case type
      Map<String, Object> complianceData;
      if (isOboCase && responseData.containsKey('compliance_result')) {
        complianceData = (Map<String, Object>) responseData.get('compliance_result');
        System.debug('Using compliance_result for OBO case');
      } else if (responseData.containsKey('id_criminal_check')) {
        complianceData = (Map<String, Object>) responseData.get('id_criminal_check');
        System.debug('Using id_criminal_check for standard case');
      } else {
        System.debug('No standard compliance data paths found, searching deeper...');

        // Try to find criminal_check data at other locations
        if (responseData.containsKey('criminal_check')) {
          complianceData = responseData; // Use root if criminal_check is directly at root
          System.debug('Found criminal_check at root level');
        } else {
          // Look for criminal_check in any top-level object
          for (String key : responseData.keySet()) {
            Object value = responseData.get(key);
            if (value instanceof Map<String, Object>) {
              Map<String, Object> valueMap = (Map<String, Object>) value;
              if (valueMap.containsKey('criminal_check')) {
                complianceData = valueMap;
                System.debug('Found criminal_check in ' + key);
                break;
              }
            }
          }

          if (complianceData == null) {
            System.debug('No compliance data found in response after deep search');
            System.debug('Available keys at root: ' + responseData.keySet());
            return;
          }
        }
      }

      // The rest of the structure should be identical regardless of case type
      if (!complianceData.containsKey('criminal_check')) {
        System.debug('No criminal_check found in compliance data');
        System.debug('Available keys in compliance data: ' + complianceData.keySet());
        return;
      }

      Map<String, Object> criminalCheck = (Map<String, Object>) complianceData.get(
        'criminal_check'
      );

      // Safely extract values with null checks
      Integer numCrimRecords = 0;
      if (criminalCheck.containsKey('num_of_crim_records_within_10_years')) {
        Object recordsObj = criminalCheck.get('num_of_crim_records_within_10_years');
        if (recordsObj instanceof Integer) {
          numCrimRecords = (Integer) recordsObj;
        } else if (recordsObj instanceof String) {
          // Handle string representations of numbers
          try {
            numCrimRecords = Integer.valueOf((String) recordsObj);
          } catch (Exception e) {
            System.debug('Could not parse record count: ' + recordsObj);
          }
        } else if (recordsObj instanceof Decimal) {
          numCrimRecords = ((Decimal) recordsObj).intValue();
        }
      }

      Boolean dqFound = false;
      if (criminalCheck.containsKey('criminal_record_found_in_dq_list')) {
        Object dqObj = criminalCheck.get('criminal_record_found_in_dq_list');
        if (dqObj instanceof Boolean) {
          dqFound = (Boolean) dqObj;
        } else if (dqObj instanceof String) {
          // Handle string representations of booleans
          String dqStr = ((String) dqObj).toLowerCase();
          dqFound = dqStr == 'true' || dqStr == 'yes' || dqStr == '1';
        } else if (dqObj instanceof Integer) {
          dqFound = ((Integer) dqObj) > 0;
        }
      }

      List<Object> recordCategories = new List<Object>();
      if (criminalCheck.containsKey('record_category')) {
        Object categoriesObj = criminalCheck.get('record_category');
        if (categoriesObj instanceof List<Object>) {
          recordCategories = (List<Object>) categoriesObj;
        } else if (categoriesObj instanceof String) {
          // Handle single category as string
          recordCategories.add(categoriesObj);
        }
      }

      String categoriesStr = '';
      if (recordCategories != null && !recordCategories.isEmpty()) {
        List<String> catStrList = new List<String>();
        for (Object cat : recordCategories) {
          catStrList.add(String.valueOf(cat));
        }
        categoriesStr = String.join(catStrList, ',');
      }

      String flags =
        'Criminal Records in the last 10 Years: ' +
        String.valueOf(numCrimRecords) +
        ',' +
        ' Criminal Record DQ: ' +
        String.valueOf(dqFound) +
        ',' +
        ' Criminal Records Found: ' +
        categoriesStr;

      // Add OBO indicator to the flags if applicable
      if (isOboCase) {
        flags += ' (OBO Case)';
      }

      Progress__c progress = [
        SELECT Id, criminal_check_flags__c
        FROM Progress__c
        WHERE Id = :progressId
        LIMIT 1
      ];
      progress.criminal_check_flags__c = flags;
      update progress;
      System.debug('Updated Progress record with criminal check flags: ' + flags);
    } catch (Exception e) {
      System.debug(
        'Error saving criminal check flags to Progress: ' +
          e.getMessage() +
          '\n' +
          e.getStackTraceString()
      );
    }
  }

  // Helper method to determine if this is an OBO case
  private static Boolean isOboCase(Lead leadRecord) {
    // First condition: The person is deceased
    if (String.isNotBlank(leadRecord.Date_Deceased__c)) {
      return true;
    }
    // Second condition: The person is calling on behalf of someone else
    else if (String.isNotBlank(leadRecord.Calling_for_yourself_or_someone_else__c)) {
      String callingFor = leadRecord.Calling_for_yourself_or_someone_else__c.toLowerCase();
      if (callingFor == 'someone else' || callingFor == 'loved one') {
        return true;
      }
    }
    return false;
  }

  // Helper method to parse date string and extract year, month, day as integers
  private static Map<String, Integer> parseDateString(String dateStr) {
    Map<String, Integer> result = new Map<String, Integer>();

    if (String.isBlank(dateStr)) {
      return result;
    }

    try {
      // Check if format is YYYY-MM-DD
      if (dateStr.contains('-')) {
        List<String> parts = dateStr.split('-');
        if (parts.size() == 3) {
          result.put('Year', Integer.valueOf(parts[0]));
          result.put('Month', Integer.valueOf(parts[1]));
          result.put('Day', Integer.valueOf(parts[2]));
          return result;
        }
      }

      // Check if format is MM/DD/YYYY
      if (dateStr.contains('/')) {
        List<String> parts = dateStr.split('/');
        if (parts.size() == 3) {
          result.put('Month', Integer.valueOf(parts[0]));
          result.put('Day', Integer.valueOf(parts[1]));
          result.put('Year', Integer.valueOf(parts[2]));
          return result;
        }
      }

      // If we reach here, try to parse as a Date object
      Date parsedDate = Date.parse(dateStr);
      result.put('Year', parsedDate.year());
      result.put('Month', parsedDate.month());
      result.put('Day', parsedDate.day());
      return result;
    } catch (Exception e) {
      System.debug('Error parsing date string: ' + dateStr + ' - ' + e.getMessage());
      return new Map<String, Integer>();
    }
  }
    
    
    private without sharing class LeadDataSelector {
        Lead getLeadWithSensitiveData(Id leadId) {
            return [
                SELECT
                    Id, First_Name__c, Middle_Name__c, Last_Name__c, Birth_Date__c,
                    Gender__c, Street__c, City__c, State__c, Zip_Code__c, Phone, Email,
                    Social_Security__c, vis_unique_id__c, mongo_id__c, mongo_compliance_id__c,
                    mongo_status_message__c, Date_Deceased__c, Calling_for_yourself_or_someone_else__c
                FROM Lead
                WHERE Id = :leadId
                LIMIT 1
            ];
        }
    }
    
}