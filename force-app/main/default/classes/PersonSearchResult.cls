/**
 * ==============================================================================
 * @Project Name: Idverify Progress Bar STEP 3
 * @File Name: PersonSearchResult.cls
 * @Description: Class to Handle making a call to the Person Search API
 *               for Idverify system.
 * @author: Alejandro Bernal
 * @modified By: Alejandro Bernal
 * @modification counter: 3
 * @Last Modified On: September 28, 2025
 * @Modification Log: Adding OBO logic handler for Birthdate checks.
 *==============================================================================
 *    Date    |      Author      |  Version
 *==============================================================================
 * 09/12/2025 | Alejandro Bernal |  Initial Version 1.0
 *==============================================================================
 **/
public class PersonSearchResult implements Queueable, Database.AllowsCallouts {
  private String endpoint;
  private String authToken;
  private Map<String, Object> postData;
  private Id leadId;

  // Constructor
  public PersonSearchResult(Map<String, Object> postData, Id leadId, Lead leadRecord) {
    this.endpoint = buildEndpointWithQueryParams(leadRecord);
    this.authToken = System.Label.ID_Verify_Auth_Token;
    this.postData = postData;
    this.leadId = leadId;
  }

  // Helper method to build endpoint with conditional query parameters
  private String buildEndpointWithQueryParams(Lead leadRecord) {
    String baseEndpoint = System.Label.Person_Search_API;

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

  // The execute method to call the Person Search API
  public void execute(QueueableContext context) {
    System.debug('DEBUG_PSR: 1. Execute method started.');
    try {
      // Debug the payload before sending
      System.debug('Person Search API Payload: ' + JSON.serializePretty(postData));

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

      System.debug('Person Search API Response Status: ' + response.getStatusCode());
      System.debug('Person Search API Response Body: ' + response.getBody());

      // Process the response and update Lead record if successful
      if (response.getStatusCode() == 200 && leadId != null) {
        processResponseAndUpdateLead(response.getBody());
      } else {
        System.debug('Person Search API failed with status: ' + response.getStatusCode());
        // Update Progress to Error status
        updateProgressStatus(
          'Error',
          'Person Search API failed with status: ' + response.getStatusCode()
        );
      }
    } catch (Exception e) {
      System.debug('Person Search API callout failed: ' + e.getMessage());
      // Update Progress to Error status
      updateProgressStatus('Error', 'Person Search API callout failed: ' + e.getMessage());
    }
  }

  // Static method to enqueue the job with data from a Lead record
  public static void startFromLeadRecord(Id leadId) {
    try {
      // Query the Lead record with required fields
      /*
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
          mongo_compliance_id__c,
          //Deceased Checks
          Date_Deceased__c,
          Calling_for_yourself_or_someone_else__c,
          //OBO Fields below
          OBO_First_Name__c,
          OBO_Middle_Name__c,
          OBO_Last_Name__c,
          OBO_Birth_Date__c,
          OBO_Gender__c,
          OBO_Street__c,
          OBO_City__c,
          OBO_State__c,
          Deceased_State__c,
          OBO_Zip_Code__c,
          OBO_Phone__c,
          OBO_Social_Security__c
        FROM Lead
        WHERE Id = :leadId
        LIMIT 1
      ];
      */
      Lead leadRecord = new LeadDataSelector().getLeadWithSensitiveData(leadId);


      // Build the postData map using Lead record fields
      Map<String, Object> postData = buildPayloadFromLead(leadRecord);

      // Enqueue the job with Lead ID and Lead record for query parameter building
      System.enqueueJob(new PersonSearchResult(postData, leadId, leadRecord));
    } catch (Exception e) {
      System.debug('Error starting Person Search from Lead record: ' + e.getMessage());
    }
  }

  // Helper method to build payload from Lead record
  private static Map<String, Object> buildPayloadFromLead(Lead leadRecord) {
    //OBO Logic Start
    // Determine if we need to use the OBO (On Behalf Of) data
    Boolean useOboData = false;

    if (String.isNotBlank(leadRecord.Date_Deceased__c)) {
      // First condition: The person is deceased, deciding with date deceased field
      useOboData = true;
    } else if (String.isNotBlank(leadRecord.Calling_for_yourself_or_someone_else__c)) {
      // Second condition: The person is calling on behalf of someone else,deciding with Calling_for_yourself_or_someone_else__c field
      String callingFor = leadRecord.Calling_for_yourself_or_someone_else__c.toLowerCase();
      if (callingFor == 'someone else' || callingFor == 'loved one') {
        useOboData = true;
      }
    }

    // Conditionally assigning variables based on the OBO check
    String firstName = useOboData ? leadRecord.OBO_First_Name__c : leadRecord.First_Name__c;
    String middleName = useOboData ? leadRecord.OBO_Middle_Name__c : leadRecord.Middle_Name__c;
    String lastName = useOboData ? leadRecord.OBO_Last_Name__c : leadRecord.Last_Name__c;
    String birthDate = useOboData ? leadRecord.OBO_Birth_Date__c : leadRecord.Birth_Date__c; // check
    String ssn = useOboData ? leadRecord.OBO_Social_Security__c : leadRecord.Social_Security__c; // check
    String street = useOboData ? leadRecord.OBO_Street__c : leadRecord.Street__c;
    String city = useOboData ? leadRecord.OBO_City__c : leadRecord.City__c;
    //String state = useOboData ? leadRecord.Deceased_State__c : leadRecord.State__c;
    String state = useOboData ? leadRecord.OBO_State__c : leadRecord.State__c;
    String zip = useOboData ? leadRecord.OBO_Zip_Code__c : leadRecord.Zip_Code__c; // check
    String phone = useOboData ? leadRecord.OBO_Phone__c : leadRecord.Phone; // check
    // OBO Logic End

    // Parse birth date to extract year, month, day
    Map<String, Object> dobMap = parseBirthDate(birthDate);

    // Get last 4 digits of SSN
    String ssnLast4 = '';
    if (String.isNotBlank(ssn) && ssn.length() >= 4) {
      ssnLast4 = ssn.substring(ssn.length() - 4);
    }

    // The payload construction here uses the variables defined by the OBO logic above
    Map<String, Object> postData = new Map<String, Object>{
      'RollupPersonSearchRequest' => new Map<String, Object>{
        'Options' => new Map<String, Object>{
          'ReturnCount' => 1,
          'StartingRecord' => 0,
          'ScoreThreshold' => 0,
          'IncludeFullHistory' => true,
          'IncludeRelativeNames' => true
        },
        'SearchBy' => new Map<String, Object>{
          'Name' => new Map<String, Object>{
            'First' => firstName,
            'Middle' => middleName != null ? middleName : '',
            'Last' => lastName,
            'Suffix' => ''
          },
          'Address' => new Map<String, Object>{
            'StreetAddress1' => street,
            'StreetAddress2' => '',
            'City' => city,
            'State' => state,
            'Zip5' => zip
          },
          'Phone10' => phone,
          'DOB' => dobMap,
          'SSNLast4' => ssnLast4
        },
        'User' => new Map<String, Object>{
          'GLBPurpose' => '5',
          'DLPurpose' => '3',
          'MaxWaitSeconds' => 0
        }
      }
    };

    return postData;
  }

  // Helper method to parse birth date string and return Map with Year, Month, Day
  @TestVisible
  private static Map<String, Object> parseBirthDate(String birthDate) {
    Map<String, Object> dobMap = new Map<String, Object>{
      'Year' => null,
      'Month' => null,
      'Day' => null
    };

    if (String.isBlank(birthDate)) {
      return dobMap;
    }

    try {
      // Parse the date string (assuming MM/DD/YYYY format)
      Date parsedDate = Date.parse(birthDate);

      dobMap.put('Year', parsedDate.year());
      dobMap.put('Month', parsedDate.month());
      dobMap.put('Day', parsedDate.day());
    } catch (Exception e) {
      System.debug('Error parsing birth date: ' + birthDate + ', Error: ' + e.getMessage());
    }

    return dobMap;
  }

  // Method to process API response and update Lead record
  private void processResponseAndUpdateLead(String responseBody) {
    System.debug('DEBUG_PSR: 2. Processing response.');
    try {
      // Querying the full lead record again to make OBO fields available for response parsing
      Lead fullLeadRecord = [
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
          Birth_Date__c,
          Phone,
          Date_Deceased__c,
          Calling_for_yourself_or_someone_else__c,
          OBO_First_Name__c,
          OBO_Middle_Name__c,
          OBO_Last_Name__c,
          OBO_Birth_Date__c,
          OBO_Gender__c,
          OBO_Social_Security__c,
          OBO_Street__c,
          OBO_City__c,
          Deceased_State__c,
          OBO_Zip_Code__c,
          OBO_Phone__c
        FROM Lead
        WHERE Id = :this.leadId
        LIMIT 1
      ];

      // Check if this is an OBO case - use same logic as in buildPayloadFromLead
      Boolean isOboCase = false;
      if (String.isNotBlank(fullLeadRecord.Date_Deceased__c)) {
        isOboCase = true;
        System.debug('DEBUG_PSR: OBO case detected (deceased person)');
      } else if (String.isNotBlank(fullLeadRecord.Calling_for_yourself_or_someone_else__c)) {
        String callingFor = fullLeadRecord.Calling_for_yourself_or_someone_else__c.toLowerCase();
        if (callingFor == 'someone else' || callingFor == 'loved one') {
          isOboCase = true;
          System.debug('DEBUG_PSR: OBO case detected (calling for ' + callingFor + ')');
        }
      }

      // Parsing the JSON response
      Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(
        responseBody
      );
      System.debug('DEBUG_PSR: Response data keys: ' + responseData.keySet());

      // UPDATED: Check for subject_count at both top-level and in person_search
      Object subjectCountObj = null;

      // First check if subject_count exists at the top level
      if (responseData.containsKey('subject_count')) {
        subjectCountObj = responseData.get('subject_count');
        System.debug('DEBUG_PSR: Found subject_count at top level: ' + subjectCountObj);
      } else {
        // Navigate to person_search.raw_response.RollupPersonSearchResponseEx
        Map<String, Object> personSearch = (Map<String, Object>) responseData.get('person_search');
        if (personSearch == null) {
          System.debug(
            'DEBUG_PSR: No person_search found in response for ' +
              (isOboCase ? 'OBO' : 'standard') +
              ' case'
          );
          updateProgressStatus('In Progress', 'No person_search found in API response');
          return;
        }

        // Then check within person_search object as fallback
        if (personSearch.containsKey('subject_count')) {
          subjectCountObj = personSearch.get('subject_count');
          System.debug('DEBUG_PSR: Found subject_count in person_search: ' + subjectCountObj);
        }
      }

      // Handle case where subject_count is null or not found
      if (subjectCountObj == null) {
        String countMessage = 'Background Search returned invalid data, please notify admin for assistance.';
        System.debug(
          'DEBUG_PSR: subject_count is null or not found for ' +
            (isOboCase ? 'OBO' : 'standard') +
            ' case'
        );

        // Update Lead Status to Background Check Pending
        updateLeadStatus('Background Check Pending', countMessage);

        // Set Progress Status to In Progress instead of Error
        updateProgressStatus(
          'In Progress',
          countMessage + ' for ' + (isOboCase ? 'OBO' : 'standard') + ' case'
        );
        return;
      }

      Integer subjectCount = Integer.valueOf(subjectCountObj);
      System.debug(
        'DEBUG_PSR: subject_count = ' +
          subjectCount +
          ' for ' +
          (isOboCase ? 'OBO' : 'standard') +
          ' case'
      );

      if (subjectCount == 0) {
        String countMessage = 'Background Search did not find a result for the lead, please retry or let admin team know.';

        System.debug(
          'DEBUG_PSR: ' + countMessage + ' for ' + (isOboCase ? 'OBO' : 'standard') + ' case'
        );

        // Update Lead Status to Background Check Pending
        updateLeadStatus('Background Check Pending', countMessage);

        // Set Progress Status to In Progress instead of Error
        updateProgressStatus(
          'In Progress',
          countMessage + ' for ' + (isOboCase ? 'OBO' : 'standard') + ' case'
        );
        return;
      }

      // Handle case where multiple subjects are found
      if (subjectCount > 1) {
        String countMessage =
          'Background Search returned multiple results (' +
          subjectCount +
          '), using first record.';

        System.debug(
          'DEBUG_PSR: ' + countMessage + ' for ' + (isOboCase ? 'OBO' : 'standard') + ' case'
        );

        // Update MongoDB status message to indicate multiple subjects were found
        responseData.put(
          'mongo_db_multi_subject_note',
          'Multiple subjects found: using first matching record'
        );

        // We'll continue processing using the first record instead of returning early
        System.debug('DEBUG_PSR: Continuing with first record of ' + subjectCount + ' subjects');
      } // Continue with existing code

      Map<String, Object> personSearch = (Map<String, Object>) responseData.get('person_search');

      Map<String, Object> rawResponse = (Map<String, Object>) personSearch.get('raw_response');
      if (rawResponse == null) {
        System.debug(
          'DEBUG_PSR: No raw_response found in person_search for ' +
            (isOboCase ? 'OBO' : 'standard') +
            ' case'
        );
        updateLeadStatus(
          'Background Check Pending',
          'Missing raw response data - requires admin review'
        );
        updateProgressStatus('Error', 'No raw_response found in person_search');
        return;
      }

      Map<String, Object> rollupResponse = (Map<String, Object>) rawResponse.get(
        'RollupPersonSearchResponseEx'
      );
      if (rollupResponse == null) {
        System.debug(
          'DEBUG_PSR: No RollupPersonSearchResponseEx found for ' +
            (isOboCase ? 'OBO' : 'standard') +
            ' case'
        );
        updateLeadStatus(
          'Background Check Pending',
          'Missing rollup response data - requires admin review'
        );
        updateProgressStatus('Error', 'No RollupPersonSearchResponseEx found in raw_response');
        return;
      }

      // Get unique_id from response
      String uniqueId = (String) responseData.get('unique_id');

      // Extract MongoDB message from response
      String mongoMessage = extractMongoMessage(responseData);

      // Extract record data
      Map<String, Object> record = parsePersonSearchResponse(rollupResponse);
      if (record == null) {
        System.debug(
          'DEBUG_PSR: No record data found in response for ' +
            (isOboCase ? 'OBO' : 'standard') +
            ' case'
        );
        updateLeadStatus('Background Check Pending', 'Missing record data - requires admin review');
        updateProgressStatus('Error', 'No record data found in response');
        return;
      }

      // Update Lead with extracted data
      Boolean updateSuccess = updateLeadRecord(fullLeadRecord, record, uniqueId, mongoMessage);

      if (updateSuccess) {
        System.debug(
          'Lead record updated successfully with Person Search data for ' +
            (isOboCase ? 'OBO' : 'standard') +
            ' case'
        );

        // FIRST: Save SSN flags to Progress record
        System.debug('Saving SSN flags to Progress record');
        saveSsnCheckFlags(responseBody);

        // THEN: Update Progress Step_3_Status__c to Completed
        updateProgressStatus(
          'Completed',
          'Person Search completed successfully, Required VIS Fields have been updated for ' +
            (isOboCase ? 'OBO' : 'standard') +
            ' case'
        );
      } else {
        System.debug(
          'Failed to update Lead record for ' + (isOboCase ? 'OBO' : 'standard') + ' case'
        );
        updateProgressStatus('Error', 'Failed to update Lead record with Person Search data');
      }
    } catch (Exception e) {
      System.debug(
        'Error processing Person Search response: ' +
          e.getMessage() +
          '\n' +
          e.getStackTraceString()
      );
      updateProgressStatus('Error', 'Exception during Person Search processing: ' + e.getMessage());
    }
  }

  // Parse and validate JSON response structure
  private static Map<String, Object> parsePersonSearchResponse(Map<String, Object> rollupResponse) {
    System.debug('DEBUG_PSR: Parsing person search response');

    if (rollupResponse == null || !rollupResponse.containsKey('response')) {
      System.debug('DEBUG_PSR: Invalid response format or empty response');
      return null;
    }

    Map<String, Object> response = (Map<String, Object>) rollupResponse.get('response');

    if (response == null || !response.containsKey('Records')) {
      System.debug('DEBUG_PSR: No records found in response');
      return null;
    }

    Map<String, Object> records = (Map<String, Object>) response.get('Records');
    List<Object> recordList = (List<Object>) records.get('Record');

    if (recordList == null || recordList.isEmpty()) {
      System.debug('DEBUG_PSR: No record data found');
      return null;
    }

    Integer recordCount = recordList.size();
    System.debug('DEBUG_PSR: Found ' + recordCount + ' records in response, using first record');

    if (recordCount > 1) {
      System.debug('DEBUG_PSR: Multiple records found (' + recordCount + '), using first record');
      // We could add additional logic here to pick the best record if needed
    }

    return (Map<String, Object>) recordList[0];
  }

  // Extract name and gender data with Lead fallback
  private static Map<String, String> extractNameAndGender(
    Lead leadRecord,
    Map<String, Object> record
  ) {
    // OBO Logic Start
    Boolean useOboData =
      String.isNotBlank(leadRecord.Date_Deceased__c) ||
      ('someone else'.equalsIgnoreCase(leadRecord.Calling_for_yourself_or_someone_else__c) ||
      'loved one'.equalsIgnoreCase(leadRecord.Calling_for_yourself_or_someone_else__c));

    String fallbackFirstName = useOboData ? leadRecord.OBO_First_Name__c : leadRecord.First_Name__c;
    String fallbackLastName = useOboData ? leadRecord.OBO_Last_Name__c : leadRecord.Last_Name__c;
    // Using conditional ternary operator for handling gender: Non-OBO and OBO Cases
    String fallbackGender = useOboData ? leadRecord.OBO_Gender__c : leadRecord.Gender__c;
    // OBO Logic End

    Map<String, String> nameData = new Map<String, String>{
      'firstName' => fallbackFirstName,
      'lastName' => fallbackLastName,
      'gender' => fallbackGender
    };

    // The method continues to parse the API response instead of returning early
    if (record == null || !record.containsKey('Names')) {
      System.debug('No Names found in record, using fallback Lead data');
      return nameData;
    }

    Map<String, Object> names = (Map<String, Object>) record.get('Names');
    if (names == null || !names.containsKey('NameEx')) {
      System.debug('No NameEx found in Names Object, using fallback Lead data');
      return nameData;
    }

    Object nameExObject = names.get('NameEx');
    List<Object> nameExList = (nameExObject instanceof List<Object>)
      ? (List<Object>) nameExObject
      : new List<Object>{ nameExObject };

    for (Object nameExObj : nameExList) {
      Map<String, Object> nameEx = (Map<String, Object>) nameExObj;
      Map<String, Object> name = (Map<String, Object>) nameEx.get('Name');

      if (name != null) {
        String firstName = (String) name.get('First');
        String lastName = (String) name.get('Last');

        // Compare against the correct fallback name below
        if (firstName == fallbackFirstName && lastName == fallbackLastName) {
          System.debug('Found matching name in API response');
          nameData.put('firstName', firstName);
          nameData.put('lastName', lastName);

          if (nameEx.containsKey('Gender')) {
            nameData.put('gender', (String) nameEx.get('Gender'));
            System.debug('Found matching gender: ' + nameData.get('gender'));
          }
          break;
        }
      }
    }

    System.debug('Final name and gender data: ' + nameData);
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

  // Extract date of birth with Lead fallback
  private static String extractDateOfBirth(Lead leadRecord, Map<String, Object> record) {
    // OBO Logic Start
    Boolean useOboData =
      String.isNotBlank(leadRecord.Date_Deceased__c) ||
      ('someone else'.equalsIgnoreCase(leadRecord.Calling_for_yourself_or_someone_else__c) ||
      'loved one'.equalsIgnoreCase(leadRecord.Calling_for_yourself_or_someone_else__c));

    String fallbackDobString = useOboData ? leadRecord.OBO_Birth_Date__c : leadRecord.Birth_Date__c;
    // OBO Logic End

    // Get Lead DOB for fallback
    Integer fallbackYear;
    Integer fallbackDay;
    Integer fallbackMonth;

    System.debug('Current Fallback Birthdate from Lead: ' + fallbackDobString);
    // Parse Lead DOB for fallback (MM/DD/YYYY format)
    if (!String.isBlank(fallbackDobString)) {
      try {
        Date parsedDate = Date.parse(fallbackDobString);
        fallbackYear = parsedDate.year();
        fallbackMonth = parsedDate.month();
        fallbackDay = parsedDate.day();
      } catch (Exception e) {
        System.debug('Error parsing Lead DOB: ' + e.getMessage());
      }
    }

    // If DOBs section is missing, return fallback like before
    if (!record.containsKey('DOBs')) {
      System.debug('No DOBs found, returning fallback date');
      if (fallbackYear != null && fallbackMonth != null && fallbackDay != null) {
        return String.valueOf(fallbackYear) +
          '-' +
          String.valueOf(fallbackMonth).leftPad(2, '0') +
          '-' +
          String.valueOf(fallbackDay).leftPad(2, '0');
      }
      return 'No DOBs found';
    }

    Map<String, Object> dobsSection = (Map<String, Object>) record.get('DOBs');
    if (!dobsSection.containsKey('DOBInfo')) {
      System.debug('No DOBInfo found, returning fallback date');
      if (fallbackYear != null && fallbackMonth != null && fallbackDay != null) {
        return String.valueOf(fallbackYear) +
          '-' +
          String.valueOf(fallbackMonth).leftPad(2, '0') +
          '-' +
          String.valueOf(fallbackDay).leftPad(2, '0');
      }
      return 'No DOBInfo found';
    }

    List<Object> dobInfoList = (List<Object>) dobsSection.get('DOBInfo');
    System.debug('[Birthdate Pulled from API] dobInfoList: ' + dobInfoList);

    if (dobInfoList.isEmpty()) {
      System.debug('No DOBInfo entries found, returning fallback date');
      if (fallbackYear != null && fallbackMonth != null && fallbackDay != null) {
        return String.valueOf(fallbackYear) +
          '-' +
          String.valueOf(fallbackMonth).leftPad(2, '0') +
          '-' +
          String.valueOf(fallbackDay).leftPad(2, '0');
      }
      return 'No DOBInfo entries found';
    }

    Map<String, Object> dobInfo = (Map<String, Object>) dobInfoList[0];
    Map<String, Object> dobData = (Map<String, Object>) dobInfo.get('DOB');

    System.debug('[Birthdate Pulled from API] dobData: ' + dobData);

    if (dobData == null || (!dobData.containsKey('Year') && !dobData.containsKey('Month'))) {
      System.debug('No DOB data found, returning fallback date');
      if (fallbackYear != null && fallbackMonth != null && fallbackDay != null) {
        return String.valueOf(fallbackYear) +
          '-' +
          String.valueOf(fallbackMonth).leftPad(2, '0') +
          '-' +
          String.valueOf(fallbackDay).leftPad(2, '0');
      }
      return 'No DOB data found';
    }

    Integer year = dobData.containsKey('Year') ? (Integer) dobData.get('Year') : fallbackYear;
    Integer month = dobData.containsKey('Month') ? (Integer) dobData.get('Month') : fallbackMonth;
    Integer day = dobData.containsKey('Day') ? (Integer) dobData.get('Day') : fallbackDay;

    // If year or month is still null, return fallback
    if (year == null || month == null) {
      System.debug('No valid Year/Month found in DOB Info or Lead, returning fallback date');
      if (fallbackYear != null && fallbackMonth != null && fallbackDay != null) {
        return String.valueOf(fallbackYear) +
          '-' +
          String.valueOf(fallbackMonth).leftPad(2, '0') +
          '-' +
          String.valueOf(fallbackDay).leftPad(2, '0');
      }
      return 'No valid Year/Month found in DOB Info or Lead';
    }

    // Default day to 1 if not provided
    if (day == null) {
      day = 1;
    }

    System.debug('DOB We will be using: ' + year + '-' + month + '-' + day);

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

  // Extract MongoDB message from response
  private static String extractMongoMessage(Map<String, Object> responseData) {
    if (responseData == null) {
      System.debug('Response data is null');
      return '';
    }

    String message = '';

    // Check if there's a multi-subject note first
    if (responseData.containsKey('mongo_db_multi_subject_note')) {
      message = (String) responseData.get('mongo_db_multi_subject_note') + '. ';
      System.debug('Found multi-subject note: ' + message);
    }

    // Then check for normal mongo_db message
    if (responseData.containsKey('mongo_db')) {
      Map<String, Object> mongoDb = (Map<String, Object>) responseData.get('mongo_db');
      if (mongoDb != null && mongoDb.containsKey('message')) {
        String mongoMessage = (String) mongoDb.get('message');
        if (mongoMessage != null) {
          message += mongoMessage;
        }
      }
    } else {
      System.debug('No mongo_db found in response');
    }

    System.debug('Final MongoDB message: ' + message);
    return message;
  }

  // Get Lead data by ID
  private static Lead getLeadDataById(Id leadId) {
    return [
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
        mongo_compliance_id__c,
        mongo_status_message__c
      FROM Lead
      WHERE Id = :leadId
      LIMIT 1
    ];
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
    String uniqueId,
    String mongoMessage
  ) {
    String zipCodeList = String.join(new List<String>(zipCodes), ',');

    return new Lead(
      Id = leadId,
      vis_first_name__c = firstName,
      vis_last_name__c = lastName,
      vis_date_of_birth__c = dob,
      plaid_birthdate__c = dob, // Field for Step 4 birth date reconciliation
      vis_gender__c = gender,
      vis_zip_code_list__c = zipCodeList,
      vis_ssn__c = ssn,
      vis_unique_id__c = uniqueId,
      mongo_status_message__c = mongoMessage
    );
  }

  // Update Lead record with Person Search data
  private static Boolean updateLeadRecord(
    //Id leadId,
    Lead leadRecord, // Passing the full Lead record
    Map<String, Object> record,
    String uniqueId,
    String mongoMessage
  ) {
    System.debug('DEBUG_PSR: 4. Preparing to update Lead.');

    // Determine if this is an OBO case for debugging
    Boolean isOboCase =
      String.isNotBlank(leadRecord.Date_Deceased__c) ||
      ('someone else'.equalsIgnoreCase(leadRecord.Calling_for_yourself_or_someone_else__c) ||
      'loved one'.equalsIgnoreCase(leadRecord.Calling_for_yourself_or_someone_else__c));

    System.debug(
      'DEBUG_PSR: Processing ' +
        (isOboCase ? 'OBO' : 'standard') +
        ' case with mongoMessage: ' +
        mongoMessage
    );

    try {
      // Pass the full lead record to the helper methods
      Map<String, String> nameData = extractNameAndGender(leadRecord, record);
      Set<String> zipCodes = extractZipCodes(record);
      String dob = extractDateOfBirth(leadRecord, record);
      String apiSSN = extractSSN(record);

      // Determine which SSN to use for combining
      boolean useOboData =
        String.isNotBlank(leadRecord.Date_Deceased__c) ||
        ('someone else'.equalsIgnoreCase(leadRecord.Calling_for_yourself_or_someone_else__c) ||
        'loved one'.equalsIgnoreCase(leadRecord.Calling_for_yourself_or_someone_else__c));

      String leadSsn = useOboData
        ? leadRecord.OBO_Social_Security__c
        : leadRecord.Social_Security__c;
      String leadLast4 = '';
      if (String.isNotBlank(leadSsn) && leadSsn.length() >= 4) {
        leadLast4 = leadSsn.substring(leadSsn.length() - 4);
      }

      // Now, combine the API SSN with only the last 4 digits.
      String completeSSN = combineSSN(apiSSN, leadLast4);

      Lead leadToUpdate = buildLeadUpdate(
        leadRecord.Id,
        nameData.get('firstName'),
        nameData.get('lastName'),
        nameData.get('gender'),
        dob,
        completeSSN,
        zipCodes,
        uniqueId,
        mongoMessage
      );
      System.debug('DEBUG_PSR: 5. FINAL OBJECT TO UPDATE: ' + leadToUpdate);
      update leadToUpdate;

      System.debug('Updated Lead ' + leadRecord.Id + ' with Person Search data');
      return true;
    } catch (Exception e) {
      System.debug('Error updating Lead record with Person Search data: ' + e.getMessage());
      return false;
    }
  }

  // Update Lead status when validation fails
  private void updateLeadStatus(String status, String notes) {
    try {
      // Convert KYC Pending to Background Check Pending if needed
      if (status == 'KYC Pending') {
        status = 'Background Check Pending';
      }

      Lead leadToUpdate = new Lead(Id = leadId, Status = status);
      update leadToUpdate;
      System.debug('Updated Lead status to: ' + status + ', Notes: ' + notes);
    } catch (Exception e) {
      System.debug('Error updating Lead status: ' + e.getMessage());
    }
  }

  // Save the ssn check compliance flags to Progress record
  private void saveSsnCheckFlags(String responseBody) {
    try {
      System.debug('=== SAVING SSN CHECK FLAGS ===');

      // Get Progress ID from Lead
      Lead currentLead = [
        SELECT Id, progress_bar_id__c
        FROM Lead
        WHERE Id = :leadId
        LIMIT 1
      ];

      if (currentLead.progress_bar_id__c == null) {
        System.debug('No Progress record associated with Lead: ' + leadId);
        return;
      }

      Id progressId = currentLead.progress_bar_id__c;
      System.debug('Progress ID: ' + progressId);

      Map<String, Object> responseData = (Map<String, Object>) JSON.deserializeUntyped(
        responseBody
      );

      System.debug('Response Data Keys: ' + responseData.keySet());

      // Check if ssn_check exists in the response
      Map<String, Object> ssnCheck = (Map<String, Object>) responseData.get('ssn_check');

      if (ssnCheck == null) {
        System.debug('WARNING: No ssn_check object found in response');
        System.debug('Available keys in response: ' + responseData.keySet());

        // Try alternative locations where SSN data might be
        Map<String, Object> personSearch = (Map<String, Object>) responseData.get('person_search');
        if (personSearch != null) {
          ssnCheck = (Map<String, Object>) personSearch.get('ssn_check');
          if (ssnCheck != null) {
            System.debug('Found ssn_check in person_search object');
          }
        }

        if (ssnCheck == null) {
          System.debug('No SSN check data found in response - skipping flag save');
          return;
        }
      }

      System.debug('SSN Check Object: ' + ssnCheck);

      // Build SSN flags string
      List<String> flagsList = new List<String>();

      String status = (String) ssnCheck.get('status');
      if (String.isNotBlank(status)) {
        flagsList.add('Status: ' + status);
      }

      Object ssnCountObj = ssnCheck.get('ssn_count');
      if (ssnCountObj != null) {
        flagsList.add('SSN Count: ' + String.valueOf(ssnCountObj));
      }

      String message = (String) ssnCheck.get('message');
      if (String.isNotBlank(message)) {
        flagsList.add('Message: ' + message);
      }

      String ssnFlags = String.join(flagsList, ', ');
      System.debug('SSN Flags to save: ' + ssnFlags);

      // Update Progress record
      Progress__c progress = [
        SELECT Id, ssn_check_flags__c
        FROM Progress__c
        WHERE Id = :progressId
        LIMIT 1
      ];

      System.debug('Current SSN flags in Progress: ' + progress.ssn_check_flags__c);

      progress.ssn_check_flags__c = ssnFlags;
      update progress;

      System.debug('SSN flags saved successfully: ' + ssnFlags);
    } catch (Exception e) {
      System.debug('Error saving SSN check flags to Progress: ' + e.getMessage());
      System.debug('Stack trace: ' + e.getStackTraceString());
    }
  }

  private void updateProgressStatus(String status, String notes) {
    try {
      // Get Progress ID from Lead
      Lead currentLead = [
        SELECT Id, progress_bar_id__c
        FROM Lead
        WHERE Id = :leadId
        LIMIT 1
      ];

      if (currentLead.progress_bar_id__c == null) {
        System.debug('No Progress record associated with Lead: ' + leadId);
        return;
      }

      // Use the existing updateProgressStepStatus method
      updateProgressStepStatus(currentLead.progress_bar_id__c, status, notes);
    } catch (Exception e) {
      System.debug('Error getting Progress ID for status update: ' + e.getMessage());
    }
  }

  // Update Progress__c Step 3 status
  private void updateProgressStepStatus(Id progressId, String status, String notes) {
    try {
      // Add timestamp to notes
      DateTime now = DateTime.now();
      String timestamp = now.format('MM/dd/yyyy HH:mm:ss');
      String timestampedNotes = notes + ' [' + timestamp + ']';

      Progress__c progress = [
        SELECT Id, Step_3_Status__c, Step_3_Notes__c
        FROM Progress__c
        WHERE Id = :progressId
        LIMIT 1
      ];

      progress.Step_3_Status__c = status;
      progress.Step_3_Notes__c = timestampedNotes;
      update progress;

      System.debug('Updated Progress Step 3 status to: ' + status + ', Notes: ' + timestampedNotes);
    } catch (Exception e) {
      System.debug('Error updating Progress Step 3 status: ' + e.getMessage());
    }
  }

  /**
   * Reconciles birth dates from different sources for both standard and OBO (On Behalf Of) cases
   * This method checks consistency between birth dates and updates vis_date_of_birth__c accordingly
   *
   * @param leadId The ID of the Lead record to reconcile birth dates for
   * @return Map<String, Object> containing status, messages, and reconciliation results
   */
  @AuraEnabled
  public static Map<String, Object> reconcileBirthDatesUI(Id leadId) {
    Map<String, Object> result = new Map<String, Object>();

    try {
      // Query the Lead with all relevant fields for both standard and OBO cases
      Lead lead = [
        SELECT
          Id,
          Birth_Date__c,
          plaid_birthdate__c,
          vis_date_of_birth__c,
          Date_Deceased__c,
          Calling_for_yourself_or_someone_else__c,
          OBO_Birth_Date__c
        FROM Lead
        WHERE Id = :leadId
        LIMIT 1
      ];

      // Determine if we need to use the OBO (On Behalf Of) data
      Boolean useOboData = false;
      if (String.isNotBlank(lead.Date_Deceased__c)) {
        // First condition: The person is deceased, use OBO data
        useOboData = true;
      } else if (String.isNotBlank(lead.Calling_for_yourself_or_someone_else__c)) {
        // Second condition: The person is calling on behalf of someone else
        String callingFor = lead.Calling_for_yourself_or_someone_else__c.toLowerCase();
        if (callingFor == 'someone else' || callingFor == 'loved one') {
          useOboData = true;
        }
      }

      // Use appropriate birthdate field based on OBO status
      String birthDateField = useOboData ? lead.OBO_Birth_Date__c : lead.Birth_Date__c;
      String birthDateSource = useOboData ? 'OBO_Birth_Date__c' : 'Birth_Date__c';

      // Check if the primary birth date field is present
      if (String.isBlank(birthDateField)) {
        result.put('status', 'MISSING_FIELDS');
        result.put('message', (useOboData ? 'OBO birth date' : 'Birth date') + ' is missing');
        return result;
      }

      // For non-OBO cases, we also check plaid_birthdate__c
      if (!useOboData && String.isBlank(lead.plaid_birthdate__c)) {
        result.put('status', 'MISSING_FIELDS');
        result.put('message', 'Plaid birth date is missing');
        return result;
      }

      // Convert birthDateField from MM/DD/YYYY to YYYY-MM-DD for comparison
      String formattedBirthDate = null;
      try {
        List<String> parts = birthDateField.split('/');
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
          result.put('message', birthDateSource + ' is not in valid MM/DD/YYYY format');
          return result;
        }
      } catch (Exception e) {
        result.put('status', 'FORMAT_ERROR');
        result.put('message', 'Error parsing ' + birthDateSource + ': ' + e.getMessage());
        return result;
      }

      // For non-OBO cases only: check if Birth_Date__c and plaid_birthdate__c match
      if (!useOboData && formattedBirthDate != lead.plaid_birthdate__c) {
        result.put('status', 'MISMATCH');
        result.put('message', 'Birth date fields do not match');
        result.put('birthDate', birthDateField);
        result.put('plaidBirthDate', lead.plaid_birthdate__c);
        result.put('formattedBirthDate', formattedBirthDate);
        return result;
      }

      // If vis_date_of_birth__c exists, check if year and month match with the appropriate source
      if (!String.isBlank(lead.vis_date_of_birth__c)) {
        String visYear = lead.vis_date_of_birth__c.substring(0, 4);
        String visMonth = lead.vis_date_of_birth__c.substring(5, 7);

        // Source to compare depends on whether it's OBO or not
        String compareYear, compareMonth;
        if (!useOboData) {
          // For non-OBO, compare with plaid_birthdate__c
          compareYear = lead.plaid_birthdate__c.substring(0, 4);
          compareMonth = lead.plaid_birthdate__c.substring(5, 7);
        } else {
          // For OBO, compare with formatted OBO birth date
          compareYear = formattedBirthDate.substring(0, 4);
          compareMonth = formattedBirthDate.substring(5, 7);
        }

        if (visYear != compareYear || visMonth != compareMonth) {
          result.put('status', 'VIS_MISMATCH');
          result.put(
            'message',
            'Verification birth date month/year does not match ' +
              (useOboData ? 'OBO' : 'lead') +
              ' data'
          );
          result.put('visYear', visYear);
          result.put('visMonth', visMonth);
          result.put('compareYear', compareYear);
          result.put('compareMonth', compareMonth);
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
      result.put('is_obo', useOboData);
    } catch (Exception e) {
      result.put('status', 'ERROR');
      result.put('message', 'Error: ' + e.getMessage());
      result.put('stack_trace', e.getStackTraceString());
    }

    return result;
  }
    
private without sharing class LeadDataSelector {
    Lead getLeadWithSensitiveData(Id leadId) {
        return [
            SELECT
                Id, First_Name__c, Middle_Name__c, Last_Name__c, Gender__c, Street__c, City__c,
                State__c, Zip_Code__c, Social_Security__c, Email, Birth_Date__c, Phone,
                mongo_id__c, mongo_compliance_id__c, Date_Deceased__c, Calling_for_yourself_or_someone_else__c,
                OBO_First_Name__c, OBO_Middle_Name__c, OBO_Last_Name__c, OBO_Birth_Date__c, OBO_Gender__c,
                OBO_Street__c, OBO_City__c, OBO_State__c, Deceased_State__c, OBO_Zip_Code__c, OBO_Phone__c,
                OBO_Social_Security__c
            FROM Lead
            WHERE Id = :leadId
            LIMIT 1
        ];
    }
}
}