/**
 * @File Name: MillimanPersonSearchDataService.cls
 * @Description: This class will run person search modify the data to extract, VIS fields.
 * @author: Alejandro Bernal
 * @modified By: Alejandro Bernal
 * @modification: 3
 * @Last Modified On: August 28, 2025
 * @Modification Log: Adding check to ensure no breaks happen during person search,
 *                    Birth Date check, if Month, fall back to Lead Contact Information Birthdate
 *                    Gender, if no gender gets returned, fall back to Lead Contact Information Gender
 *==============================================================================
 * Ver |   Date   |      Author      |  Version
 *==============================================================================
 * 1.1 | 03/13/25 | Alejandro Bernal |  1.1 Version
 **/
public with sharing class MillimanPersonSearchDataService {
  @invocableMethod(
    label='LexisNexis_Person_Search'
    description='Invocable method to search for a person using LexisNexis'
  )
  public static void runPersonSearch(List<Id> clientIds) {
    if (System.IsBatch() == false && System.isFuture() == false) {
      runPersonSearchFuture(clientIds);
    }
  }

  /**
   * Future Class,
   * This will have the logic necessary to trigger Person Search
   * Person Search will not run again if there is Existing vis fields that are not Null
   */
  @future(callout=true)
  public static void runPersonSearchFuture(List<Id> clientIds) {
    try {
      Id clientId = clientIds[0];

      // Check if required fields are already populated
      Lead lead = [
        SELECT
          vis_first_name__c,
          vis_last_name__c,
          vis_date_of_birth__c,
          vis_gender__c,
          vis_zip_code_list__c,
          vis_ssn__c
        FROM Lead
        WHERE Id = :clientId
        LIMIT 1
      ];

      // Only proceed if any of these fields are empty
      if (
        String.isNotBlank(lead.vis_first_name__c) &&
        String.isNotBlank(lead.vis_last_name__c) &&
        String.isNotBlank(lead.vis_date_of_birth__c) &&
        String.isNotBlank(lead.vis_gender__c) &&
        String.isNotBlank(lead.vis_zip_code_list__c) &&
        String.isNotBlank(lead.vis_ssn__c)
      ) {
        System.debug('Person search data already exists for Lead: ' + clientId);
        // Skip person search as data already exists
        return;
      }

      String result = personSearch(clientId);
      System.debug('Result is : ' + result);
    } catch (Exception e) {
      System.debug('Error in personSearch [LexisNexis Endpoint]: ' + e.getMessage());
    }
  }

  public static String personSearch(Id currentId) {
    list<Api_Log__c> apiLogs = new List<Api_Log__c>();

    // get the current lead
    Lead currentLead = getProspectDataById(currentId);

    if (currentLead == null) {
      System.debug('No Lead found with Id: ' + currentId);
      return 'Error: No Lead found with Id: ' + currentId;
    }

    // validate required fields
    Map<String, Object> validateFields = validateRequiredFields(currentLead, currentId);

    Boolean isValid = (Boolean) validateFields.get('isValid');
    List<String> emptyFields = (List<String>) validateFields.get('emptyFields');

    if (!isValid) {
      String errorMessage =
        'Error: Required fields are empty for Lead ' +
        currentId +
        ': ' +
        String.join(emptyFields, ', ');
      System.debug(errorMessage);
      return errorMessage;
    }

    // build payload
    Map<String, Object> payload = buildPayload(currentLead);
    String jsonBody = JSON.serialize(payload);

    // construct request
    String endpoint = Label.Lexis_Nexis_Endpoint;

    String username = Label.Lexis_Nexis_Username;

    String password = Label.Lexis_Nexis_Password;

    String contentType = 'application/json; charset=UTF-8';
    String method = 'POST';

    String authHeader = EncodingUtil.base64Encode(Blob.valueOf(username + ':' + password));
    // System.debug('Authorization Header: ' + authHeader);

    String responseBody;
    Integer statusCode;

    try {
      HttpRequest req = new HttpRequest();
      req.setEndpoint(endpoint);
      req.setMethod(method);
      req.setHeader('Content-Type', contentType);
      req.setHeader('Authorization', 'Basic ' + authHeader);
      req.setBody(jsonBody);

      Http http = new Http();
      HttpResponse res = http.send(req);
      responseBody = res.getBody();
      statusCode = res.getStatusCode();

      // Log
      Api_Log__c apiLogOk = new Api_Log__c();
      apiLogOk.Body__c = jsonBody;
      apiLogOk.Response_Body__c = responseBody;
      apiLogOk.Response_Code__c = String.valueOf(statusCode);
      apiLogOk.Method_Type__c = method;
      apiLogOk.Endpoint__c = endpoint;
      apiLogs.add(apiLogOk);

      System.debug('Response from Person Search API: ' + JSON.serializePretty(responseBody));
      // NEW: Check SubjectTotalCount before proceeding
      Integer subjectTotalCount = getSubjectTotalCount(responseBody);
      if (subjectTotalCount == 0) {
        // Update lead status to KYC Pending only when no results found
        currentLead.Status = 'KYC Pending';

        // Update Progress record
        String progressNote = 'Pending Admin Review, KYC did not return results';

        // NOW PERFORM DML AFTER CALLOUT
        update currentLead;

        // Find or create Progress record and update Step 2
        Progress__c progress = updateProgressRecord(currentId, 'In Progress', progressNote);

        if (progress != null) {
          System.debug('Progress record updated successfully');
        } else {
          System.debug('Failed to updated Progress record');
        }

        return 'KYC Pending: ' + progressNote;
      }

      // For subjectTotalCount >= 1, proceed with normal processing using first record (index 0)
      if (subjectTotalCount > 1) {
        System.debug(
          'Multiple results found (' + subjectTotalCount + '), using first record (index 0)'
        );

        try {
          if (statusCode == 200) {
            String uniqueId = '';
            Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(
              responseBody
            );

            // SAVE MULTIPLE RESULTS TO MONGODB for reference
            saveOrUpdateMongoDB(currentId, 'MultipleResults', responseMap);
            System.debug('Saved multiple Person Search results to MongoDB for reference.');
          }
        } catch (Exception e) {
          System.debug('Error saving multiple results to MongoDB: ' + e.getMessage());
        }
      }

      // Original Logic - now handles both single result (subjectTotalCount == 1) and multiple results (subjectTotalCount > 1)
      try {
        if (statusCode == 200) {
          String uniqueId = '';
          Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(
            responseBody
          );

          if (responseMap != null && responseMap.containsKey('RollupPersonSearchResponseEx')) {
            Map<String, Object> rollupResponse = (Map<String, Object>) responseMap.get(
              'RollupPersonSearchResponseEx'
            );
            Map<String, Object> response = (Map<String, Object>) rollupResponse.get('response');

            if (response != null && response.containsKey('Records')) {
              Map<String, Object> records = (Map<String, Object>) response.get('Records');
              List<Object> recordList = (List<Object>) records.get('Record');

              if (recordList != null && !recordList.isEmpty()) {
                // Always use the first record (index 0)
                Map<String, Object> record = (Map<String, Object>) recordList[0];
                if (record.containsKey('UniqueId')) {
                  uniqueId = (String) record.get('UniqueId');
                }
                System.debug('Using record at index 0 with UniqueId: ' + uniqueId);
              }
            }
          }

          // Save to MongoDB only if we haven't already saved multiple results
          if (subjectTotalCount == 1) {
            saveOrUpdateMongoDB(currentId, uniqueId, responseMap);
          }

          System.debug('Finished DB operations.');
        }
      } catch (Exception e) {
        System.debug('Error saving to MongoDB: ' + e.getMessage());
      }

      // Update Lead with response data (using first record)
      Boolean updateSuccess = updateLeadRecord(currentId, responseBody);
      if (updateSuccess) {
        return 'Success: RollUpPersonSearch completed and Lead updated successfully using first record.';
      } else {
        return 'Success: RollUpPersonSearch completed but Lead update failed.';
      }
    } catch (Exception e) {
      System.debug(
        'Error making Person search API call: ' + e.getMessage() + ' ' + e.getStackTraceString()
      );

      // Log the exception
      Api_Log__c apiLogErr = new Api_Log__c();
      apiLogErr.Body__c = jsonBody;
      apiLogErr.Response_Body__c = 'Exception: ' + e.getMessage();
      apiLogErr.Response_Code__c = '500';
      apiLogErr.Method_Type__c = 'POST';
      apiLogErr.Endpoint__c = endpoint;
      apiLogs.add(apiLogErr);

      return 'Error: ' + e.getMessage();
    } finally {
      // Insert API logs if they exist
      if (!apiLogs.isEmpty()) {
        insert apiLogs;
      }
    }
  }

  /**
   * ----------------------------------
   * ----------------------------------
   * Helper Functions for Person search
   * ----------------------------------
   * ----------------------------------
   */

  /**
   * Save or update MongoDB document with person search results
   * @param currentId Id of the current Lead record
   * @param uniqueId Unique ID of person search result
   * @param responseMap Map containing the response data from the person search API
   */
  private static void saveOrUpdateMongoDB(
    Id currentId,
    String uniqueId,
    Map<String, Object> responseMap
  ) {
    Lead currentLead = getProspectDataById(currentId);

    // check if Mongo ID exists
    if (currentLead != null && !String.isBlank(currentLead.mongo_id__c)) {
      Map<String, Object> mongoPayload = new Map<String, Object>{
        'rollup_person_search_report' => responseMap,
        'status_message' => 'Person Search Updated.'
      };
      // update Instead of Creating new Object
      System.debug('Updating existing MongoDB document for Lead');
      MongoController.updateRawReportById(currentLead.mongo_id__c, JSON.serialize(mongoPayload));
    } else {
      // Implementation for saving or updating the MongoDB document
      Map<String, Object> mongoPayload = new Map<String, Object>{
        'unique_id' => uniqueId,
        'irix_case_id' => null,
        'instant_id' => null,
        'email_age' => null,
        'phone_finder' => null,
        'rollup_person_search_report' => responseMap,
        'identity_fraud_report' => null,
        'criminal_search_report' => null,
        'relative_search_report' => null,
        'medical_search_report' => null,
        'status' => 'in_progress',
        'status_message' => 'Person Search Saved'
      };
      String payload = JSON.serialize(mongoPayload);
      System.debug('No MongoID exists for this lead, Saving to Mongo for First Time.');
      MongoController.saveRawReport(currentId, payload);
    }
  }

  /**
   * Reconciles birthdate values from different sources and ensures consistency
   * @param lead Lead record containing the three birthdate fields
   * @return Updated birth date in YYYY-MM-DD format if reconciled, or null if no reconciliation possible
   */
  private static String reconcileBirthDates(Lead lead) {
    System.debug('Starting birth date reconciliation for Lead: ' + lead.Id);
    System.debug('Birth_Date__c: ' + lead.Birth_Date__c);
    System.debug('plaid_birthdate__c: ' + lead.plaid_birthdate__c);
    System.debug('vis_date_of_birth__c: ' + lead.vis_date_of_birth__c);

    // If we have at least one date, use it (in order of preference)
    if (!String.isBlank(lead.Birth_Date__c)) {
      try {
        // Convert MM/DD/YYYY to YYYY-MM-DD
        List<String> parts = lead.Birth_Date__c.split('/');
        if (parts.size() == 3) {
          Integer month = Integer.valueOf(parts[0]);
          Integer day = Integer.valueOf(parts[1]);
          Integer year = Integer.valueOf(parts[2]);

          String formattedDate =
            String.valueOf(year) +
            '-' +
            String.valueOf(month).leftPad(2, '0') +
            '-' +
            String.valueOf(day).leftPad(2, '0');

          System.debug('Using Birth_Date__c: ' + formattedDate);
          return formattedDate;
        }
      } catch (Exception e) {
        System.debug('Error parsing Birth_Date__c: ' + e.getMessage());
      }
    }

    if (!String.isBlank(lead.plaid_birthdate__c)) {
      try {
        // Validate YYYY-MM-DD format
        Date d = Date.valueOf(lead.plaid_birthdate__c);
        System.debug('Using plaid_birthdate__c: ' + lead.plaid_birthdate__c);
        return lead.plaid_birthdate__c;
      } catch (Exception e) {
        System.debug('Error validating plaid_birthdate__c: ' + e.getMessage());
      }
    }

    if (!String.isBlank(lead.vis_date_of_birth__c)) {
      try {
        // Validate YYYY-MM-DD format
        Date d = Date.valueOf(lead.vis_date_of_birth__c);
        System.debug('Using vis_date_of_birth__c: ' + lead.vis_date_of_birth__c);
        return lead.vis_date_of_birth__c;
      } catch (Exception e) {
        System.debug('Error validating vis_date_of_birth__c: ' + e.getMessage());
      }
    }

    System.debug('No valid date format found in any field, returning null');
    return null; // No valid date found
  }

  /**
   * Retrieves Lead data by Id for person search
   * @param prospectId Id of the Lead to retrieve
   * @return Lead record containing required fields for person search
   */
  private static Lead getProspectDataById(Id prospectId) {
    // find lead we will be using
    // To run need to have PII:
    // First, Middle, Last, Suffix, Street, Street Address 1, City, State, Zip5, SSNLast4, DOB, Phone10
    // just check if the following fields are not null
    return [
      SELECT
        Id,
        First_Name__c,
        Middle_Name__c,
        Last_Name__c,
        Gender__c,
        Suffix__c,
        Street__c,
        City__c,
        State__c,
        Zip_Code__c,
        Social_Security__c,
        Birth_Date__c,
        plaid_birthdate__c,
        vis_date_of_birth__c,
        mongo_id__c,
        Phone
      FROM Lead
      WHERE Id = :prospectId
      LIMIT 1
    ];
  }

  /**
   * Validates required Lead fields and returns empty fields
   * @param currentLead Lead record to validate
   * @param currentId Id of the Lead for logging purposes
   * @return Map containing validation results and list of empty fields
   */
  private static Map<String, Object> validateRequiredFields(Lead currentLead, Id currentId) {
    Map<String, Object> validationResult = new Map<String, Object>();
    List<String> emptyFields = new List<String>();

    if (String.isBlank(currentLead.First_Name__c)) {
      emptyFields.add('First_Name__c');
    }
    // if (String.isBlank(currentLead.Middle_Name__c)) {
    //   emptyFields.add('Middle_Name__c');
    // }
    if (String.isBlank(currentLead.Last_Name__c)) {
      emptyFields.add('Last_Name__c');
    }
    // if (String.isBlank(currentLead.Suffix__c)) {
    //   emptyFields.add('Suffix__c');
    // }
    if (String.isBlank(currentLead.Street__c)) {
      emptyFields.add('Street__c');
    }
    if (String.isBlank(currentLead.City__c)) {
      emptyFields.add('City__c');
    }
    if (String.isBlank(currentLead.State__c)) {
      emptyFields.add('State__c');
    }
    if (String.isBlank(currentLead.Zip_Code__c)) {
      emptyFields.add('Zip_Code__c');
    }
    if (String.isBlank(currentLead.Social_Security__c)) {
      emptyFields.add('Social_Security__c');
    }
    if (String.isBlank(currentLead.Birth_Date__c)) {
      emptyFields.add('Birth_Date__c');
    }
    if (String.isBlank(currentLead.Phone)) {
      emptyFields.add('Phone');
    }

    // Log specific empty fields
    if (!emptyFields.isEmpty()) {
      System.debug(
        'Empty/null fields for Lead ' + currentId + ': ' + String.join(emptyFields, ', ')
      );
    }

    // Check if ALL fields are empty
    Boolean isValid = emptyFields.size() != 11;
    if (!isValid) {
      System.debug('All required fields are empty for Lead: ' + currentId);
    }

    validationResult.put('isValid', isValid);
    validationResult.put('emptyFields', emptyFields);

    return validationResult;
  }

  /**
   * Builds the Payload for Person Search API
   * @param currentLead Lead record containing required fields for person search
   * @return Map containing the payload for the API request
   */
  private static Map<String, Object> buildPayload(Lead currentLead) {
    Map<String, Object> payload = new Map<String, Object>();

    // check that the following fields are not null
    String firstName = currentLead.First_Name__c != null ? currentLead.First_Name__c : '';
    String middleName = currentLead.Middle_Name__c != null ? currentLead.Middle_Name__c : '';
    String lastName = currentLead.Last_Name__c != null ? currentLead.Last_Name__c : '';
    String suffix = currentLead.Suffix__c != null ? currentLead.Suffix__c : '';
    String street = currentLead.Street__c != null ? currentLead.Street__c : '';
    String city = currentLead.City__c != null ? currentLead.City__c : '';
    String state = currentLead.State__c != null ? currentLead.State__c : '';
    String zip = currentLead.Zip_Code__c != null ? currentLead.Zip_Code__c : '';
    String ssn = currentLead.Social_Security__c != null ? currentLead.Social_Security__c : '';
    String dob = currentLead.Birth_Date__c != null ? currentLead.Birth_Date__c : '';
    String phone = currentLead.Phone != null ? currentLead.Phone : '';
    // required by api
    String glbPurpose = '5';
    String dlPurpose = '3';

    // Build User Object
    Map<String, Object> userObj = new Map<String, Object>();
    userObj.put('GLBPurpose', glbPurpose);
    userObj.put('DLPurpose', dlPurpose);
    userObj.put('MaxWaitSeconds', 0);
    // Build Options Object
    Map<String, Object> optionsObj = new Map<String, Object>();
    optionsObj.put('ReturnCount', 1);
    optionsObj.put('StartingRecord', 0);
    optionsObj.put('ScoreThreshold', 0);
    optionsObj.put('IncludeFullHistory', true);
    optionsObj.put('IncludeRelativeNames', true);
    // Build SearchBy Object
    Map<String, Object> searchByNameObj = new Map<String, Object>();
    searchByNameObj.put('First', firstName);
    searchByNameObj.put('Middle', middleName);
    searchByNameObj.put('Last', lastName);
    searchByNameObj.put('Suffix', suffix);
    Map<String, Object> searchByAddressObj = new Map<String, Object>();
    searchByAddressObj.put('StreetAddress1', street);
    searchByAddressObj.put('StreetAddress2', '');
    searchByAddressObj.put('City', city);
    searchByAddressObj.put('State', state);
    searchByAddressObj.put('Zip5', zip);
    // DOB object
    Map<String, Object> dobSection = dobPayload(dob);
    // Search By is made up smaller objects
    Map<String, Object> searchByObj = new Map<String, Object>();
    searchByObj.put('Name', searchByNameObj);
    searchByObj.put('Address', searchByAddressObj);
    searchByObj.put('Phone10', phone);
    searchByObj.put('DOB', dobSection);
    searchByObj.put('SSNLast4', ssn);

    // Putting it all together
    payload.put(
      'RollupPersonSearchRequest',
      new Map<String, Object>{
        'User' => userObj,
        'Options' => optionsObj,
        'SearchBy' => searchByObj
      }
    );

    System.debug('Payload JSON: ' + JSON.serializePretty(payload));
    return payload;
  }

  /**
   * Handles Putting the Birthdate in format required by Person Search Api
   * @param dob Date of Birth in MM/DD/YYYY or YYYY-MM-DD format
   * @return Map containing Year, Month, and Day components of the date
   */
  private static Map<String, Object> dobPayload(String dob) {
    Map<String, Object> dobSection = new Map<String, Object>();
    try {
      // Handle MM/DD/YYYY format
      if (dob.contains('/')) {
        List<String> dateParts = dob.split('/');
        if (dateParts.size() == 3) {
          Integer month = Integer.valueOf(dateParts[0]);
          Integer day = Integer.valueOf(dateParts[1]);
          Integer year = Integer.valueOf(dateParts[2]);

          dobSection.put('Year', year);
          dobSection.put('Month', month);
          dobSection.put('Day', day);
        }
      } else {
        // Handle YYYY-MM-DD format
        Date birthDate = Date.valueOf(dob);
        dobSection.put('Year', birthDate.year());
        dobSection.put('Month', birthDate.month());
        dobSection.put('Day', birthDate.day());
      }
    } catch (Exception e) {
      System.debug(
        LoggingLevel.WARN,
        'Invalid date format for DOB: ' + dob + '. Error: ' + e.getMessage()
      );
      // Leave dobSection empty if date parsing fails
    }
    return dobSection;
  }

  /**
   * Update Lead with new Person Search Data
   */
  // Parse and validate JSON response structure
  private static Map<String, Object> parsePersonSearchResponse(String responseBody) {
    Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(responseBody);

    if (responseMap == null || !responseMap.containsKey('RollupPersonSearchResponseEx')) {
      System.debug('Invalid response format or empty response');
      return null;
    }

    Map<String, Object> rollupResponse = (Map<String, Object>) responseMap.get(
      'RollupPersonSearchResponseEx'
    );
    Map<String, Object> response = (Map<String, Object>) rollupResponse.get('response');

    if (response == null || !response.containsKey('Records')) {
      System.debug('No records found in response');
      return null;
    }

    Map<String, Object> records = (Map<String, Object>) response.get('Records');
    List<Object> recordList = (List<Object>) records.get('Record');

    if (recordList == null || recordList.isEmpty()) {
      System.debug('No record data found');
      return null;
    }

    return (Map<String, Object>) recordList[0];
  }

  // Extract name and gender data
  public static Map<String, String> extractNameAndGender(Id leadId, Map<String, Object> record) {
    Lead currentLead = getProspectDataById(leadId);

    String leadName = currentLead.First_Name__c;
    String leadLastName = currentLead.Last_Name__c;
    String leadGender = currentLead.Gender__c;

    Map<String, String> nameData = new Map<String, String>{
      'firstName' => '',
      'lastName' => '',
      'gender' => ''
    };

    if (!record.containsKey('Names')) {
      System.debug('No Names found in record, checking Rollperson Name Object');
      return nameData;
    }

    Map<String, Object> names = (Map<String, Object>) record.get('Names');
    if (!names.containsKey('NameEx')) {
      System.debug('No NameEx found in Names Object');
      return nameData;
    }

    List<Object> nameExList = (List<Object>) names.get('NameEx');
    System.debug('nameExList: ' + nameExList);

    Boolean foundMatch = false;
    String matchedGender = '';

    System.debug('Checking for matches in Name Array for Lead Name and Gender...');
    for (Object nameExObj : nameExList) {
      Map<String, Object> nameEx = (Map<String, Object>) nameExObj;
      Map<String, Object> name = (Map<String, Object>) nameEx.get('Name');

      String firstName = (String) name.get('First');
      String lastName = (String) name.get('Last');

      if (firstName == leadName && lastName == leadLastName) {
        System.debug('Found matching name');

        nameData.put('firstName', firstName);
        nameData.put('lastName', lastName);
        foundMatch = true;

        // Check gender match
        if (nameEx.containsKey('Gender')) {
          System.debug('Checking for gender match');
          String gender = (String) nameEx.get('Gender');
          if (gender != null && gender.equalsIgnoreCase(leadGender)) {
            System.debug('Found Matching Gender: ' + gender);
            matchedGender = gender;
          } else {
            System.debug('No Gender match found, using Lead Gender: ' + leadGender);
            matchedGender = leadGender;
          }
        } else {
          matchedGender = leadGender;
        }
        break;
      }
    }

    if (!foundMatch) {
      System.debug('No matching names found in LIST');
      nameData.put('firstName', leadName);
      nameData.put('lastName', leadLastName);
      matchedGender = leadGender;
    }

    nameData.put('gender', matchedGender);

    System.debug('Payload for name and gender: ' + nameData);

    return nameData;
  }

  // Extract zip codes from addresses
  private static Set<String> extractZipCodes(Map<String, Object> record) {
    Set<String> zipCodes = new Set<String>();

    if (!record.containsKey('AddressesWithPhones'))
      return zipCodes;

    Map<String, Object> addressesWithPhones = (Map<String, Object>) record.get(
      'AddressesWithPhones'
    );
    if (!addressesWithPhones.containsKey('AddressWithPhones'))
      return zipCodes;

    List<Object> addressList = (List<Object>) addressesWithPhones.get('AddressWithPhones');

    for (Object addrObj : addressList) {
      Map<String, Object> addressWithPhone = (Map<String, Object>) addrObj;

      if (!addressWithPhone.containsKey('EnhancedAddress'))
        continue;

      Map<String, Object> enhancedAddress = (Map<String, Object>) addressWithPhone.get(
        'EnhancedAddress'
      );
      if (!enhancedAddress.containsKey('Address'))
        continue;

      Map<String, Object> address = (Map<String, Object>) enhancedAddress.get('Address');
      if (!address.containsKey('Zip5'))
        continue;

      String zip5 = (String) address.get('Zip5');
      if (!String.isBlank(zip5)) {
        zipCodes.add(zip5);
      }
    }

    return zipCodes;
  }

  // Extract date of birth
  private static String extractDateOfBirth(Id leadId, Map<String, Object> record) {
    // Get Lead DOB for fallback
    Lead currentLead = getProspectDataById(leadId);
    String leadDob = currentLead.Birth_Date__c;
    Integer fallbackYear;
    Integer fallBackDay;
    Integer fallbackMonth;

    System.debug('Current Lead Birthdate: ' + leadDob);
    // Parse Lead DOB for fallback (MM/DD/YYYY or YYYY-MM-DD)
    if (!String.isBlank(leadDob)) {
      System.debug('Parsing Lead DOB: ' + leadDob);
      if (leadDob.contains('/')) {
        List<String> parts = leadDob.split('/');
        if (parts.size() == 3) {
          fallbackMonth = Integer.valueOf(parts[0]);
          fallBackDay = Integer.valueOf(parts[1]);
          fallbackYear = Integer.valueOf(parts[2]);
        }
      } else if (leadDob.contains('-')) {
        List<String> parts = leadDob.split('-');
        if (parts.size() == 3) {
          fallbackYear = Integer.valueOf(parts[0]);
          fallbackMonth = Integer.valueOf(parts[1]);
          fallBackDay = Integer.valueOf(parts[2]);
        }
      }
    }

    // If DOBs section is missing, return fallback
    if (!record.containsKey('DOBs')) {
      System.debug('No DOBs found, returning fallback date');
      if (fallbackYear != null && fallbackMonth != null) {
        return String.valueOf(fallbackYear) +
          '-' +
          String.valueOf(fallbackMonth).leftPad(2, '0') +
          '-' +
          String.valueOf(fallBackDay).leftPad(2, '0');
      }
      return 'No DOBs found';
    }
    Map<String, Object> dobsSection = (Map<String, Object>) record.get('DOBs');
    if (!dobsSection.containsKey('DOBInfo')) {
      System.debug('No DOBInfo found, returning fallback date');
      if (fallbackYear != null && fallbackMonth != null) {
        return String.valueOf(fallbackYear) +
          '-' +
          String.valueOf(fallbackMonth).leftPad(2, '0') +
          '-' +
          String.valueOf(fallBackDay).leftPad(2, '0');
      }
      return 'No DOBInfo found';
    }

    List<Object> dobInfoList = (List<Object>) dobsSection.get('DOBInfo');
    System.debug('[Birthdate Pulled from API]dobInfoList: ' + dobInfoList);

    if (dobInfoList.isEmpty()) {
      System.debug('No DOBInfo entries found, returning fallback date');
      if (fallbackYear != null && fallbackMonth != null) {
        return String.valueOf(fallbackYear) +
          '-' +
          String.valueOf(fallbackMonth).leftPad(2, '0') +
          '-' +
          String.valueOf(fallBackDay).leftPad(2, '0');
      }
      return 'No DOBInfo entries found';
    }

    Map<String, Object> dobInfo = (Map<String, Object>) dobInfoList[0];
    Map<String, Object> dobData = (Map<String, Object>) dobInfo.get('DOB');

    System.debug('[Birthdate Pulled from API]dobData: ' + dobData);

    if (dobData == null || (!dobData.containsKey('Year') && !dobData.containsKey('Month'))) {
      System.debug('No DOB data found, returning fallback date');
      if (fallbackYear != null && fallbackMonth != null) {
        return String.valueOf(fallbackYear) +
          '-' +
          String.valueOf(fallbackMonth).leftPad(2, '0') +
          '-' +
          String.valueOf(fallBackDay).leftPad(2, '0');
      }
      return 'No DOB data found';
    }

    Integer year = dobData.containsKey('Year') ? (Integer) dobData.get('Year') : fallbackYear;
    Integer month = dobData.containsKey('Month') ? (Integer) dobData.get('Month') : fallbackMonth;
    Integer day = dobData.containsKey('Day') ? (Integer) dobData.get('Day') : fallBackDay;

    // If year or month is still null, return fallback
    if (year == null || month == null) {
      System.debug('No valid Year/Month found in DOB Info or Lead, returning fallback date');
      if (fallbackYear != null && fallbackMonth != null) {
        return String.valueOf(fallbackYear) +
          '-' +
          String.valueOf(fallbackMonth).leftPad(2, '0') +
          '-' +
          String.valueOf(fallBackDay).leftPad(2, '0');
      }
      return 'No valid Year/Month found in DOB Info or Lead';
    }

    System.debug(
      'DOB We will be using: ' +
        String.valueOf(year) +
        '-' +
        String.valueOf(month).leftPad(2, '0') +
        '-' +
        String.valueOf(day).leftPad(2, '0')
    );

    return String.valueOf(year) +
      '-' +
      String.valueOf(month).leftPad(2, '0') +
      '-' +
      String.valueOf(day).leftPad(2, '0');
  }

  // Extract SSN from Response
  private static String extractSSN(Map<String, Object> record) {
    if (!record.containsKey('SSNs'))
      return '';

    Map<String, Object> ssnsSection = (Map<String, Object>) record.get('SSNs');
    if (!ssnsSection.containsKey('EnhancedSSNInfo'))
      return '';

    List<Object> ssnInfoList = (List<Object>) ssnsSection.get('EnhancedSSNInfo');
    if (ssnInfoList.isEmpty())
      return '';

    Map<String, Object> ssnInfo = (Map<String, Object>) ssnInfoList[0];
    return ssnInfo.containsKey('SSN') ? (String) ssnInfo.get('SSN') : '';
  }

  // Combine SSN from API (first 5 digits + xxxx) with Lead's last 4 digits
  private static String combineSSN(String apiSSN, String leadLast4) {
    if (String.isBlank(apiSSN) || String.isBlank(leadLast4)) {
      return apiSSN; // Return original if either is missing
    }

    // API SSN format: "12345xxxx" - replace xxxx with actual last 4
    if (apiSSN.length() >= 9 && apiSSN.endsWith('xxxx')) {
      String first5 = apiSSN.substring(0, 5);
      return first5 + leadLast4;
    }

    return apiSSN; // Return original if format doesn't match expected
  }

  // Build Lead update object
  private static Lead buildLeadUpdate(
    Id leadId,
    String firstName,
    String lastName,
    String gender,
    String dob,
    String ssn,
    Set<String> zipCodes,
    String uniqueId
  ) {
    String zipCodeList = String.join(new List<String>(zipCodes), ',');

    return new Lead(
      Id = leadId,
      vis_first_name__c = firstName,
      vis_last_name__c = lastName,
      vis_date_of_birth__c = dob,
      vis_gender__c = gender,
      vis_zip_code_list__c = zipCodeList,
      vis_ssn__c = ssn,
      vis_unique_id__c = uniqueId
    );
  }

  // Refactored updateLeadRecord method
  private static Boolean updateLeadRecord(Id leadId, String responseBody) {
    try {
      // Get current Lead data for Social Security last 4 digits
      Lead currentLead = getProspectDataById(leadId);
      if (currentLead == null) {
        System.debug('Lead not found for update: ' + leadId);
        return false;
      }

      Map<String, Object> record = parsePersonSearchResponse(responseBody);
      if (record == null)
        return false;

      // Extract vis_unique_id if present
      String uniqueId = '';
      if (record.containsKey('UniqueId')) {
        uniqueId = (String) record.get('UniqueId');
      }

      Map<String, String> nameData = extractNameAndGender(leadId, record);
      Set<String> zipCodes = extractZipCodes(record);
      String dob = extractDateOfBirth(leadId, record);
      String apiSSN = extractSSN(record);

      // Combine API SSN with Lead's last 4 digits
      String completeSSN = combineSSN(apiSSN, currentLead.Social_Security__c);

      // Reconcile birth dates if possible - use the reconciled date if available
      System.debug('Attempting to reconcile birth dates for Lead: ' + leadId);
      String reconciledDOB = reconcileBirthDates(currentLead);
      System.debug('Reconciliation result: ' + (reconciledDOB != null ? reconciledDOB : 'null'));
      if (reconciledDOB != null) {
        dob = reconciledDOB;
        System.debug('Using reconciled birth date: ' + reconciledDOB);
      }

      Lead leadToUpdate = buildLeadUpdate(
        leadId,
        nameData.get('firstName'),
        nameData.get('lastName'),
        nameData.get('gender'),
        dob,
        completeSSN,
        zipCodes,
        uniqueId
      );

      update leadToUpdate;

      System.debug('Updated Lead ' + leadId + ' with Person Search data');
      return true;
    } catch (Exception e) {
      System.debug(
        LoggingLevel.ERROR,
        'Error updating Lead: ' + e.getMessage() + ' ' + e.getStackTraceString()
      );
      return false;
    }
  }

  // new Birthdate reconciliation method
  @AuraEnabled
  public static Map<String, Object> reconcileBirthDatesUI(Id leadId) {
    Map<String, Object> result = new Map<String, Object>();

    try {
      Lead lead = [
        SELECT Id, Birth_Date__c, plaid_birthdate__c, vis_date_of_birth__c
        FROM Lead
        WHERE Id = :leadId
        LIMIT 1
      ];

      // Check if fields are present
      if (String.isBlank(lead.Birth_Date__c) || String.isBlank(lead.plaid_birthdate__c)) {
        result.put('status', 'MISSING_FIELDS');
        result.put('message', 'One or more birth date fields are missing');
        return result;
      }

      // Convert Birth_Date__c from MM/DD/YYYY to YYYY-MM-DD for comparison
      String formattedBirthDate = null;
      try {
        List<String> parts = lead.Birth_Date__c.split('/');
        if (parts.size() == 3) {
          Integer month = Integer.valueOf(parts[0]);
          Integer day = Integer.valueOf(parts[1]);
          Integer year = Integer.valueOf(parts[2]);
          formattedBirthDate =
            String.valueOf(year) +
            '-' +
            String.valueOf(month).leftPad(2, '0') +
            '-' +
            String.valueOf(day).leftPad(2, '0');
        } else {
          result.put('status', 'FORMAT_ERROR');
          result.put('message', 'Birth_Date__c is not in valid MM/DD/YYYY format');
          return result;
        }
      } catch (Exception e) {
        result.put('status', 'FORMAT_ERROR');
        result.put('message', 'Birth_Date__c is not in valid MM/DD/YYYY format');
        return result;
      }

      // Check if Birth_Date__c and plaid_birthdate__c match
      if (formattedBirthDate != lead.plaid_birthdate__c) {
        result.put('status', 'MISMATCH');
        result.put('message', 'Birth date fields do not match');
        result.put('birthDate', lead.Birth_Date__c);
        result.put('plaidBirthDate', lead.plaid_birthdate__c);
        return result;
      }

      // If vis_date_of_birth__c exists, check if year and month match
      if (!String.isBlank(lead.vis_date_of_birth__c)) {
        String visYear = lead.vis_date_of_birth__c.substring(0, 4);
        String visMonth = lead.vis_date_of_birth__c.substring(5, 7);
        String plaidYear = lead.plaid_birthdate__c.substring(0, 4);
        String plaidMonth = lead.plaid_birthdate__c.substring(5, 7);

        if (visYear != plaidYear || visMonth != plaidMonth) {
          result.put('status', 'VIS_MISMATCH');
          result.put('message', 'Verification birth date month/year does not match lead data');
          return result;
        }
      }

      // All checks passed, update vis_date_of_birth__c if needed
      if (
        String.isBlank(lead.vis_date_of_birth__c) || lead.vis_date_of_birth__c != formattedBirthDate
      ) {
        lead.vis_date_of_birth__c = formattedBirthDate;
        update lead;
      }

      result.put('status', 'SUCCESS');
      result.put('message', 'Birth dates reconciled successfully');
      result.put('reconciled_date', formattedBirthDate);
    } catch (Exception e) {
      result.put('status', 'ERROR');
      result.put('message', 'Error: ' + e.getMessage());
    }

    return result;
  }

  /**
   * Extract SubjectTotalCount from API response
   * @param responseBody The JSON response body from person search API
   * @return The SubjectTotalCount value, defaults to 0 if not found
   */
  @TestVisible
  private static Integer getSubjectTotalCount(String responseBody) {
    try {
      Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(responseBody);

      if (responseMap != null && responseMap.containsKey('RollupPersonSearchResponseEx')) {
        Map<String, Object> rollupResponse = (Map<String, Object>) responseMap.get(
          'RollupPersonSearchResponseEx'
        );
        Map<String, Object> response = (Map<String, Object>) rollupResponse.get('response');

        if (response != null && response.containsKey('SubjectTotalCount')) {
          return Integer.valueOf(response.get('SubjectTotalCount'));
        }
      }
      return 0; // Default if not found
    } catch (Exception e) {
      System.debug('Error extracting SubjectTotalCount: ' + e.getMessage());
      return 0;
    }
  }

  /**
   * Update Progress__c record with specified status and notes for Step 2
   * @param recordId Lead record ID
   * @param status Status to set for Step 2
   * @param notes Notes to set for Step 2
   * @return Updated Progress__c record
   */
  @TestVisible
  private static Progress__c updateProgressRecord(Id recordId, String status, String notes) {
    try {
      // Query for existing Progress record
      List<Progress__c> progressList = [
        SELECT Id, Step_2_Status__c, Step_2_Notes__c, Prospect__c
        FROM Progress__c
        WHERE Prospect__c = :recordId
        ORDER BY CreatedDate DESC
        LIMIT 1
      ];

      Progress__c progress;
      if (!progressList.isEmpty()) {
        progress = progressList[0];
        System.debug('Found Existing Progress record: ' + progress.Id);
      } else {
        System.debug('No Existing Progress record found, creating new one');
        // Create a new Progress record if one doesn't exist
        progress = new Progress__c(
          Prospect__c = recordId,
          Step_1_Status__c = 'Completed' // Assume Step 1 is completed since we're at Step 2
        );
        insert progress;
      }

      // Add timestamp to the notes
      String timestamp = System.now().format('MM/dd/yyyy hh:mm:ss a');
      String notesWithTimestamp = notes + ' [' + timestamp + ']';

      // Update Step 2 status and notes
      progress.Step_2_Status__c = status;
      progress.Step_2_Notes__c = notesWithTimestamp;
      update progress;

      System.debug('Updated Progress record: ' + progress.Id + ' with Step 2 status: ' + status);

      return progress;
    } catch (Exception e) {
      System.debug('Error updating Progress record: ' + e.getMessage());
      return null;
    }
  }
}