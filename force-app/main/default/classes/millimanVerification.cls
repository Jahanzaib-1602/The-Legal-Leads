public with sharing class millimanVerification {
  private static final String OAUTH_URL = Label.Milliman_OAuth_URL;
  private static final String CLIENT_ID = Label.Milliman_Client_ID;
  private static final String CLIENT_SECRET = Label.Milliman_Client_Secret;

  private static final String CREATE_CASE_URL = Label.Milliman_Create_Case_URL;
  private static final String GET_CASE_URL = Label.Milliman_Get_Case_URL;
  private static final String Account_Name = Label.Milliman_Account_Name;

  private static String accessToken;
  private static Long tokenExpiry;

  //Authentication:
  private static void authenticate() {
    if (accessToken != null && tokenExpiry != null && tokenExpiry > DateTime.now().getTime()) {
      return; // Reuse valid token
    }

    // Construct Basic Auth header
    String credentials = CLIENT_ID + ':' + CLIENT_SECRET;
    String encodedCreds = EncodingUtil.base64Encode(Blob.valueOf(credentials));

    HttpRequest req = new HttpRequest();
    req.setEndpoint(OAUTH_URL);
    req.setMethod('POST');
    req.setHeader('Authorization', 'Basic ' + encodedCreds);
    req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
    req.setBody('grant_type=client_credentials');

    Http http = new Http();
    HttpResponse res = http.send(req);

    if (res.getStatusCode() == 200) {
      Map<String, Object> response = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
      accessToken = (String) response.get('access_token');
      Integer expiresIn = (Integer) response.get('expires_in');
      tokenExpiry = DateTime.now().addSeconds(expiresIn - 60).getTime(); // Buffer time
    } else {
      throw new AuraHandledException('OAuth error: ' + res.getStatus() + ' - ' + res.getBody());
    }
  }

  /**
   * This will run person search for the ID provided.
   * Populates needed data for Milliman API to create a case.
   * @param leadId The ID of the Lead record to run the person search for.
   *
   */
  @AuraEnabled
  public static void pullPersonSearchData(String leadId) {
    if (String.isNotBlank(leadId)) {
      List<Id> leadIds = new List<Id>{ leadId };
      MillimanPersonSearchDataService.runPersonSearch(leadIds);
    }
  }

  /**
   * Checks brithdates to make the vis_date_of_birth__c field more accurate.
   */
  @AuraEnabled
  public static String reconcileBirthDates(String leadId) {
    if (String.isBlank(leadId)) {
      return 'Error: No lead ID provided';
    }

    try {
      // Get the Lead record with birth date fields
      Lead lead = [
        SELECT Id, Birth_Date__c, plaid_birthdate__c, vis_date_of_birth__c
        FROM Lead
        WHERE Id = :leadId
        LIMIT 1
      ];

      // Create a list to pass to the person search service
      List<Id> leadIds = new List<Id>{ leadId };

      // This will run the person search which includes birth date reconciliation
      MillimanPersonSearchDataService.runPersonSearch(leadIds);

      // Return success message
      return 'Birth date reconciliation process initiated. The record will be updated shortly.';
    } catch (Exception e) {
      return 'Error reconciling birth dates: ' + e.getMessage();
    }
  }

  //V2 - Utility Function for Zip Codes Handling
  public static List<String> getZipCodes(Lead lead) {
    Set<String> zipSet = new Set<String>();
    List<String> result = new List<String>();

      
       Boolean isOboCase = false;
      if (String.isNotBlank(lead.Date_Deceased__c)) {
        isOboCase = true;
        System.debug('DEBUG: OBO case detected (deceased person)');
      } else if (String.isNotBlank(lead.Calling_for_yourself_or_someone_else__c)) {
        String callingFor = lead.Calling_for_yourself_or_someone_else__c.toLowerCase();
        if (callingFor == 'someone else' || callingFor == 'loved one') {
          isOboCase = true;
          System.debug('DEBUG: OBO case detected (calling for ' + callingFor + ')');
        }
      }
      
    // Add the main zip if not blank
    // Non OBO Case
    if (isOboCase == false) {
    if (String.isNotBlank(lead.Zip_Code__c)) {
      String cleanedZip = lead.Zip_Code__c.trim();
      zipSet.add(cleanedZip);
      result.add(cleanedZip);
    }
  }
      //OBO Case
    else if (isOboCase == true) {
      if (String.isNotBlank(lead.OBO_Zip_Code__c)) {
      String cleanedZip = lead.OBO_Zip_Code__c.trim();
      zipSet.add(cleanedZip);
      result.add(cleanedZip);
  	}
  }

    // Add vis zip codes
    if (String.isNotBlank(lead.vis_zip_code_list__c)) {
      for (String rawZip : lead.vis_zip_code_list__c.split(',')) {
        String cleanedZip = rawZip.trim();
        if (!zipSet.contains(cleanedZip)) {
          zipSet.add(cleanedZip);
          result.add(cleanedZip);
        }
      }
    }

    return result;
  }

  @AuraEnabled
  public static String createCaseViaApi(Id recordId) {
    authenticate();

      String MM_SSN ='';
    // Query Salesforce Lead object
    Lead lead = [
      SELECT
        Id,
        vis_first_name__c,
        vis_last_name__c,
        vis_date_of_birth__c,
        Campaign_Type__c,
        vis_gender__c,
        vis_zip_code_list__c,
        Zip_Code__c,
        IRIX_Case_ID__c,
        vis_ssn__c,
        Calling_for_yourself_or_someone_else__c,
        OBO_Zip_Code__c,
        Date_Deceased__c
      FROM Lead
      WHERE Id = :recordId
      LIMIT 1
    ];

    // Return if case already exists
    if (String.isNotBlank(lead.IRIX_Case_ID__c)) {
      return lead.IRIX_Case_ID__c;
    }

    //Gender Handling for API
    String genderVal;
    String genderInput = lead.vis_gender__c != null ? lead.vis_gender__c.trim().toLowerCase() : '';

    if (genderInput == 'male') {
      genderVal = 'M';
    } else if (genderInput == 'female') {
      genderVal = 'F';
    } else {
      throw new AuraHandledException('Invalid gender on lead. Must be Male or Female.');
    }

    //Individual Field Checks for API
    if (
      String.isBlank(lead.vis_first_name__c) ||
      String.isBlank(lead.vis_last_name__c) ||
      String.isBlank(lead.vis_gender__c) ||
      String.isBlank(lead.Campaign_Type__c) ||
      (String.isBlank(lead.Zip_Code__c) && String.isBlank(lead.vis_zip_code_list__c))
    ) {
      throw new AuraHandledException(
        'Missing required field(s). Please ensure all key fields (First Name, Last Name, DOB, Gender, Zipcode or vis-zip list, Campaign Type) are filled.'
      );
    }

    //Uses Utility function listed above createCaseAPI
    List<String> zipList = getZipCodes(lead);
    System.debug('Final Zip List: ' + zipList);
    String zip1 = zipList.size() > 0 ? zipList[0] : '';
    String zip2 = zipList.size() > 1 ? zipList[1] : '';
    String zip3 = zipList.size() > 2 ? zipList[2] : '';
    String zip4 = zipList.size() > 3 ? zipList[3] : '';
      
    
        Boolean isOboCase = false;
      if (String.isNotBlank(lead.Date_Deceased__c)) {
        isOboCase = true;
        System.debug('DEBUG: OBO case detected (deceased person)');
      } else if (String.isNotBlank(lead.Calling_for_yourself_or_someone_else__c)) {
        String callingFor = lead.Calling_for_yourself_or_someone_else__c.toLowerCase();
        if (callingFor == 'someone else' || callingFor == 'loved one') {
          isOboCase = true;
          System.debug('DEBUG: OBO case detected (calling for ' + callingFor + ')');
        }
      }
      
      if (isOboCase == false) {
          if ((String.isBlank(lead.vis_ssn__c) || lead.vis_ssn__c.toLowerCase().contains('x') || lead.vis_ssn__c.toLowerCase().contains('*'))) {
           MM_SSN = '';   
          }
          else {
              MM_SSN = lead.vis_ssn__c;
          }
      }
      else if (isOboCase == true)	{
          MM_SSN = '';
      }
    

    // Build request and make API Call
    HttpRequest req = new HttpRequest();
    req.setEndpoint(CREATE_CASE_URL);
    req.setMethod('POST');
    req.setHeader('Authorization', 'Bearer ' + accessToken);
    req.setHeader('Content-Type', 'text/json');

    req.setBody(
      JSON.serialize(
        new Map<String, Object>{
          'criteriaSetName' => lead.Campaign_Type__c == 'Depo Birth Control'
            ? 'Depo-Provera'
            : lead.Campaign_Type__c,
          'accountName' => Account_Name,
          'orderReference' => string.ValueOf(lead.Id).right(15),
          'person' => new Map<String, Object>{
            'firstName' => lead.vis_first_name__c,
            'lastName' => lead.vis_last_name__c,
            'dateOfBirth' => lead.vis_date_of_birth__c,
            'gender' => genderVal,
            'zipCode1' => zip1,
            // 'zipCode1'    => lead.Zip_Code__c,
            'zipCode2' => zip2,
            'zipCode3' => zip3,
            'zipCode4' => zip4,
            //'ssn'         => lead.vis_ssn__c
            //'ssn'          => (String.isBlank(lead.vis_ssn__c) || lead.vis_ssn__c.toLowerCase().contains('x') || lead.vis_ssn__c.toLowerCase().contains('*')) ? '' : lead.vis_ssn__c
            'ssn'      => MM_SSN
            //'ssn'         => (lead.vis_ssn__c.toLowerCase().contains('x')) ? '' : lead.vis_ssn__c
            //'ssn' => '993797701' //( With Round up this is a MATCH SSN -> GREEN)
            //'ssn'         => '994332294' // (Ex:  With Round up, this is a PARTIAL MATCH SSN -> YELLOW)
            //'ssn'         => '994005363' // (Ex: With Depo, this is a NO MATCH SSN -> GREY)
            //'ssn'  => '050110340'
          }
        }
      )
    );

    System.debug('Sending body: ' + req.getBody());
    System.debug('Headers: ' + req.getHeader('Content-Type'));

    Http http = new Http();
    HttpResponse res = http.send(req);

    if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
      //Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
      Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
      // check the Payload Response
      System.debug('<<:::[createCaseViaApi] SEE THE RESPONSE HERE:::>>' + body);
      if (body == null || !body.containsKey('orderTrackingId')) {
        throw new AuraHandledException('Missing orderTrackingId in response: ' + res.getBody());
      }

      String orderTrackingId = (String) body.get('orderTrackingId');
      // Step 4: Save orderTrackingId on Lead record
      lead.IRIX_Case_ID__c = orderTrackingId;
      update lead;

      System.debug('Order Tracking ID: ' + orderTrackingId);
      return orderTrackingId;
    } else {
      String rawBody = res.getBody();
      try {
        Map<String, Object> errorObj = (Map<String, Object>) JSON.deserializeUntyped(rawBody);

        String errorMessage = '';
        if (errorObj.containsKey('errorMessage')) {
          errorMessage = (String) errorObj.get('errorMessage');
        } else if (errorObj.containsKey('message')) {
          errorMessage = (String) errorObj.get('message');
        } else {
          errorMessage = 'Unknown error';
        }

        String errorCode = errorObj.containsKey('errorCode')
          ? String.valueOf(errorObj.get('errorCode'))
          : 'N/A';
        String trackingId = (String) errorObj.get('errorTrackingId');

        throw new AuraHandledException(
          'API Error [' +
            errorCode +
            ']: ' +
            errorMessage +
            (String.isNotBlank(trackingId) ? ' (Tracking ID: ' + trackingId + ')' : '')
        );
      } catch (Exception parseEx) {
        throw new AuraHandledException('Create Case error: ' + res.getStatus() + ' - ' + rawBody);
      }
    }

    /*        } else {
            throw new AuraHandledException('Create Case error: ' + res.getStatus() + ' - ' + res.getBody());
        }   */
  }

  @AuraEnabled
  public static String getCaseStatus(String orderTrackingId, Id leadId) {
    authenticate();

    HttpRequest req = new HttpRequest();
    req.setEndpoint(GET_CASE_URL + EncodingUtil.urlEncode(orderTrackingId, 'UTF-8'));
    req.setMethod('GET');
    req.setHeader('Authorization', 'Bearer ' + accessToken);
    req.setTimeout(20000);

    Http http = new Http();
    HttpResponse res = http.send(req);

    if (res.getStatusCode() == 200) {
      Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
      Map<String, Object> order = (Map<String, Object>) body.get('order');

      // View the full body here
      System.debug('<<:::[getCaseStatus] SEE THE RESPONSE HERE:::>>' + JSON.serializePretty(body));

      // Save medical report
      // saveRawMedicalReportToMongo(leadId, body);

      if (order != null && order.containsKey('criteriaResult')) {
        List<Object> criteriaResult = (List<Object>) order.get('criteriaResult');

        Set<String> allMatchNames = new Set<String>();
        Set<String> allMatchDescriptions = new Set<String>();
        Set<String> allCriteriaTypes = new Set<String>();
        Set<String> uniqueMedDescs = new Set<String>(); // Collect unique medical descriptions from ALL relevant criteria, both Green (Full Match) and Yellow (Partial) Matches
        Set<String> uniquePresDescs = new Set<String>(); //Collect unique Prescription Description from ALL relevant Criteria, both Green (Full Match) and Yellow (Partial) Matches

        Boolean greenMatchFound = false;

        System.debug('Starting criteriaResult loop. Total items: ' + criteriaResult.size());

        for (Object itemObj : criteriaResult) {
          Map<String, Object> item = (Map<String, Object>) itemObj;
          System.debug('--- Processing new criteriaResult item ---');
          System.debug('Full Item JSON: ' + JSON.serializePretty(item));

          String result = (String) item.get('result');
          Integer resultValue = (item.containsKey('resultValue') && item.get('resultValue') != null)
            ? Integer.valueOf(String.valueOf(item.get('resultValue')))
            : 0;

          String itemName = (String) item.get('name');
          String itemDesc = (String) item.get('description');
          String itemCriteriaType = (String) item.get('criteriaType');
          String normalizedCriteria = itemCriteriaType != null
            ? itemCriteriaType.trim().toLowerCase()
            : '';

          System.debug(
            'Extracted values - Name: ' +
              itemName +
              ', ResultValue: ' +
              resultValue +
              ', Result: ' +
              result +
              ', CriteriaType: ' +
              normalizedCriteria
          );

          // Check for Green match criteria
          if (
            resultValue == 1 &&
            result == 'Green' &&
            (normalizedCriteria == 'proof of use/injury' ||
            normalizedCriteria == 'proof of injury' ||
            normalizedCriteria == 'proof of exposure' ||
            normalizedCriteria == 'condition' ||
            normalizedCriteria == 'parkinson flag')
          ) {
            greenMatchFound = true; // Set flag if any Green match is found (Major Priority)
            allMatchNames.add(itemName);
            allMatchDescriptions.add(itemDesc);
            allCriteriaTypes.add(itemCriteriaType);

            System.debug('GREEN MATCH CONDITIONS MET for item: ' + itemName);

            // Collect medical data for this Green match
            if (item.containsKey('medicalData') && item.get('medicalData') != null) {
              List<Object> itemMedicalData = (List<Object>) item.get('medicalData');
              System.debug('  Green match has Medical Data. Count: ' + itemMedicalData.size());
              for (Object medItemObj : itemMedicalData) {
                Map<String, Object> medItem = (Map<String, Object>) medItemObj;
                String description = (String) medItem.get('description');
                String codeValue = (String) medItem.get('code');

                if (String.isNotBlank(description) && String.isNotBlank(codeValue)) {
                  uniqueMedDescs.add(description + ' (' + codeValue + ')');
                  System.debug(
                    '    Added Green medical description: ' + description + ' (' + codeValue + ')'
                  );
                } else if (String.isNotBlank(description)) {
                  uniqueMedDescs.add(description);
                  System.debug('    Added Green medical description (no code): ' + description);
                } else {
                  System.debug('    Skipped empty Green medical description.');
                }
              }
            } else {
              System.debug('  Green match has NO Medical Data.');
            }
            System.debug('Current state of collections after Green match processing:');
            System.debug('  allMatchNames: ' + allMatchNames);
            System.debug('  allMatchDescriptions: ' + allMatchDescriptions);
            System.debug('  allCriteriaTypes: ' + allCriteriaTypes);
            System.debug('  uniqueMedDescs: ' + uniqueMedDescs);

            //Collect Prescription Data for this particular Green Match
            if (item.containsKey('prescriptionData') && item.get('prescriptionData') != null) {
              List<Object> itemPrescriptionData = (List<Object>) item.get('prescriptionData');
              System.debug(
                '  Green match has Prescription Data. Count: ' + itemPrescriptionData.size()
              );
              for (Object presItemObj : itemPrescriptionData) {
                Map<String, Object> presItem = (Map<String, Object>) presItemObj;
                String drugGenericNameAndDosage = (String) presItem.get('drugGenericNameAndDosage');
                String codeValue = (String) presItem.get('code');
                if (String.isNotBlank(drugGenericNameAndDosage) && String.isNotBlank(codeValue)) {
                  uniquePresDescs.add(drugGenericNameAndDosage + ' (' + codeValue + ')');
                  System.debug(
                    '    Added Green Prescription description: ' +
                      drugGenericNameAndDosage +
                      ' (' +
                      codeValue +
                      ')'
                  );
                } else if (String.isNotBlank(drugGenericNameAndDosage)) {
                  uniquePresDescs.add(drugGenericNameAndDosage);
                  System.debug(
                    '    Added Green Prescription description (no code): ' +
                    drugGenericNameAndDosage
                  );
                } else {
                  System.debug('    Skipped empty Green Prescription description.');
                }
              }
            } else {
              System.debug('  Green match has NO Prescription Data.');
            }
            System.debug('Current state of collections after Green match processing:');
            System.debug('  allMatchNames: ' + allMatchNames);
            System.debug('  allMatchDescriptions: ' + allMatchDescriptions);
            System.debug('  allCriteriaTypes: ' + allCriteriaTypes);
            System.debug('  uniquePresDescs: ' + uniquePresDescs);
          }
          // Check for Yellow match criteria (even if a Green match was found, we still will collect other Yellow details, noting down all partial macthes as well, for analysis)
          else if (
            (resultValue == 1 ||
            resultValue == 0) &&
            (result == 'Yellow' ||
            result == 'Orange' ||
            result == 'Blue') &&
            (normalizedCriteria == 'proof of use/injury' ||
            normalizedCriteria == 'proof of injury' ||
            normalizedCriteria == 'proof of exposure' ||
            normalizedCriteria == 'condition' ||
            normalizedCriteria == 'exclusion' ||
            normalizedCriteria == 'other disorders' ||
            normalizedCriteria == 'maternal conditions' ||
            normalizedCriteria == 'set b' ||
            normalizedCriteria == 'cancer flag' ||
            normalizedCriteria == 'other flags' ||
            normalizedCriteria == 'flag')
          ) {
            System.debug('YELLOW PARTIAL MATCH CONDITIONS MET for item: ' + itemName);
            allMatchNames.add(itemName);
            allMatchDescriptions.add(itemDesc);
            allCriteriaTypes.add(itemCriteriaType);

            // Collect medical data for this Yellow match
            if (item.containsKey('medicalData') && item.get('medicalData') != null) {
              List<Object> itemMedicalData = (List<Object>) item.get('medicalData');
              System.debug('  Yellow match has Medical Data. Count: ' + itemMedicalData.size());
              for (Object medItemObj : itemMedicalData) {
                Map<String, Object> medItem = (Map<String, Object>) medItemObj;
                String description = (String) medItem.get('description');
                String codeValue = (String) medItem.get('code');

                if (String.isNotBlank(description) && String.isNotBlank(codeValue)) {
                  uniqueMedDescs.add(description + ' (' + codeValue + ')');
                  System.debug(
                    '    Added Yellow medical description: ' + description + ' (' + codeValue + ')'
                  );
                } else if (String.isNotBlank(description)) {
                  uniqueMedDescs.add(description);
                  System.debug('    Added Yellow medical description (no code): ' + description);
                } else {
                  System.debug('    Skipped empty Yellow medical description.');
                }
              }
            } else {
              System.debug('  Yellow match has NO Medical Data.');
            }
            System.debug('Current state of collections after Yellow partial match processing:');
            System.debug('  allMatchNames: ' + allMatchNames);
            System.debug('  allMatchDescriptions: ' + allMatchDescriptions);
            System.debug('  allCriteriaTypes: ' + allCriteriaTypes);
            System.debug('  uniqueMedDescs: ' + uniqueMedDescs);

            // Collect Prescription Data from this Yellow Match
            if (item.containsKey('prescriptionData') && item.get('prescriptionData') != null) {
              List<Object> itemPrescriptionData = (List<Object>) item.get('prescriptionData');
              System.debug(
                '  Yellow match has Prescription Data. Count: ' + itemPrescriptionData.size()
              );
              for (Object presItemObj : itemPrescriptionData) {
                Map<String, Object> presItem = (Map<String, Object>) presItemObj;
                String drugGenericNameAndDosage = (String) presItem.get('drugGenericNameAndDosage');
                String codeValue = (String) presItem.get('code');
                if (String.isNotBlank(drugGenericNameAndDosage) && String.isNotBlank(codeValue)) {
                  uniquePresDescs.add(drugGenericNameAndDosage + ' (' + codeValue + ')');
                  System.debug(
                    '    Added Yellow Prescription description: ' +
                      drugGenericNameAndDosage +
                      ' (' +
                      codeValue +
                      ')'
                  );
                } else if (String.isNotBlank(drugGenericNameAndDosage)) {
                  uniquePresDescs.add(drugGenericNameAndDosage);
                  System.debug(
                    '    Added Yellow Prescription description (no code): ' +
                    drugGenericNameAndDosage
                  );
                } else {
                  System.debug('    Skipped empty Yellow Prescription description.');
                }
              }
            } else {
              System.debug('  Yellow match has NO Prescription Data.');
            }
            System.debug('Current state of collections after Yellow match processing:');
            System.debug('  allMatchNames: ' + allMatchNames);
            System.debug('  allMatchDescriptions: ' + allMatchDescriptions);
            System.debug('  allCriteriaTypes: ' + allCriteriaTypes);
            System.debug('  uniquePresDescs: ' + uniquePresDescs);
          } else {
            System.debug('Criteria did NOT match Green or Yellow conditions for item: ' + itemName);
          }
        }

        System.debug('--- Final Collection State Before Joining ---');
        System.debug('Final Collected Names: ' + allMatchNames);
        System.debug('Final Collected Descriptions: ' + allMatchDescriptions);
        System.debug('Final Collected Criteria Types: ' + allCriteriaTypes);
        System.debug('Final Collected Medical Descriptions (Unique): ' + uniqueMedDescs);
        System.debug('Final Collected Prescription Descriptions (Unique): ' + uniquePresDescs);

        // Determine the final overall matchingResult
        String matchingResult = 'No Match';
        if (greenMatchFound) {
          matchingResult = 'Match (GREEN)';
        } else if (!allMatchNames.isEmpty()) {
          // If no green, but some yellow were collected
          matchingResult = 'Partial Match (YELLOW)';
        }

        // Format all collected details for final display in Salesforce UI
        String finalMatchName = allMatchNames.isEmpty()
          ? 'N/A'
          : String.join(new List<String>(allMatchNames), ' | ');
        String finalMatchDesc = allMatchDescriptions.isEmpty()
          ? 'N/A'
          : String.join(new List<String>(allMatchDescriptions), ' | ');
        String finalCriteriaType = allCriteriaTypes.isEmpty()
          ? 'N/A'
          : String.join(new List<String>(allCriteriaTypes), ' | ');
        String finalMedDesc = uniqueMedDescs.isEmpty()
          ? 'None'
          : String.join(new List<String>(uniqueMedDescs), ' | ');
        String finalPresDesc = uniquePresDescs.isEmpty()
          ? 'None'
          : String.join(new List<String>(uniquePresDescs), ' | ');

        String finalResult =
          'Case Result is - ' +
          matchingResult +
          '\nMatch Name: ' +
          finalMatchName +
          '\nDescription: ' +
          finalMatchDesc +
          '\nCriteria Type: ' +
          finalCriteriaType +
          '\nMedical Descriptions: ' +
          finalMedDesc +
          '\nPrescription Descriptions: ' +
          finalPresDesc;

        System.debug('--- Final Result Output ---');
        System.debug(finalResult);

        try {
          Lead leadToUpdate = [
            SELECT
              Id,
              Milliman_Result__c,
              Medical_Match_Name__c,
              Medical_Criteria_Type__c,
              Medical_Match_Description__c,
              Prescription_Match_Description__c,
              Medical_Records_Description__c
            FROM Lead
            WHERE Id = :leadId
            LIMIT 1
          ];
          leadToUpdate.Milliman_Result__c = matchingResult;
          leadToUpdate.Medical_Match_Name__c = finalMatchName;
          leadToUpdate.Medical_Criteria_Type__c = (String.isNotBlank(finalCriteriaType)
            ? finalCriteriaType
            : 'N/A');
          leadToUpdate.Medical_Match_Description__c = finalMedDesc;
          leadToUpdate.Prescription_Match_Description__c = finalPresDesc;
          leadToUpdate.Medical_Records_Description__c = finalMatchDesc;

          System.debug('Attempting to update Lead: ' + leadId);
          update leadToUpdate;
          System.debug('Final result: ' + matchingResult);
        } catch (Exception ex) {
          System.debug('Lead update skipped - not found: ' + ex.getMessage());
          System.debug('Lead update failed: ' + ex.getMessage() + ' — ' + ex.getStackTraceString());
        }
        return finalResult;
      } else {
        System.debug('Order object is null or does not contain criteriaResult.');
        return 'Still in Progress, No criteriaResult found yet in order...';
      }
    } else {
      System.debug(
        'HTTP Callout Error: Status Code ' + res.getStatusCode() + ', Body: ' + res.getBody()
      );
      throw new AuraHandledException(
        'Check status error: ' + res.getStatus() + ' - ' + res.getBody()
      );
    }
  }

  //Helper function to assist with keeping a track of the IRIX_Case_ID and the leadID parallelly
  @AuraEnabled(cacheable=true)
  public static String getOrderTrackingId(Id leadId) {
    Lead lead = [
      SELECT IRIX_Case_ID__c
      FROM Lead
      WHERE Id = :leadId
      LIMIT 1
    ];
    return lead.IRIX_Case_ID__c;
  }

  // Save Medical record after Medical search is final
  @AuraEnabled
  public static void saveFinalMedicalReport(Id leadId, String medicalResult) {
    // Get the case ID
    Lead lead = [
      SELECT IRIX_Case_ID__c, mongo_id__c, mongo_compliance_id__c
      FROM Lead
      WHERE Id = :leadId
      LIMIT 1
    ];

    String orderTrackingId = lead.IRIX_Case_ID__c;
    if (String.isBlank(orderTrackingId)) {
      System.debug('No IRIX Case ID found for Lead: ' + leadId);
      throw new AuraHandledException('No case ID found for this Lead record');
    }

    // Call the case status API to get full report data
    authenticate();

    HttpRequest req = new HttpRequest();
    req.setEndpoint(GET_CASE_URL + EncodingUtil.urlEncode(orderTrackingId, 'UTF-8'));
    req.setMethod('GET');
    req.setHeader('Authorization', 'Bearer ' + accessToken);
    req.setTimeout(120000); // Keep 2 minute timeout

    Http http = new Http();
    HttpResponse res = http.send(req);

    if (res.getStatusCode() == 200) {
      try {
        // Parse the response
        Object reportData = JSON.deserializeUntyped(res.getBody());

        // Save to MongoDB - make this more resilient to timeouts
        saveRawMedicalReportToMongo(leadId, reportData);

        System.debug('Saved FINAL medical report to MongoDB with result: ' + medicalResult);
      } catch (Exception mongoEx) {
        // Log MongoDB errors but don't fail the entire operation
        System.debug('MongoDB save failed (non-critical): ' + mongoEx.getMessage());
        // Don't throw here - just log and continue
      }
    } else {
      String errorMessage =
        'Failed to get case data from Milliman API. Status: ' +
        res.getStatusCode() +
        ', Body: ' +
        res.getBody();
      System.debug(errorMessage);
      throw new AuraHandledException(errorMessage);
    }
  }

  // Helper Function will Allow us to add the milliman response to MongoDB
  private static void saveRawMedicalReportToMongo(Id recordId, Object reportData) {
    try {
      Lead leadRecord = [
        SELECT Id, mongo_id__c, mongo_compliance_id__c, IRIX_Case_ID__c
        FROM Lead
        WHERE Id = :recordId
        LIMIT 1
      ];

      if (String.isNotBlank(leadRecord.mongo_id__c)) {
        // Create properly structured payload for the API
        Map<String, Object> mongoPayload = new Map<String, Object>{
          'medical_search_report' => reportData,
          'irix_case_id' => leadRecord.IRIX_Case_ID__c,
          'status' => 'in_progress',
          'status_message' => 'Medical search report has been saved.'
        };

        // Only add compliance_check_id if it exists - send as string, let Python API handle conversion
        if (String.isNotBlank(leadRecord.mongo_compliance_id__c)) {
          mongoPayload.put('compliance_check_id', leadRecord.mongo_compliance_id__c);
        }

        String jsonPayload = JSON.serialize(mongoPayload);
        System.debug('Sending medical report to MongoDB: ' + jsonPayload);

        try {
          String updateResult = MongoController.updateRawReportById(
            leadRecord.mongo_id__c,
            jsonPayload
          );
          System.debug('MongoDB update result: ' + updateResult);
        } catch (Exception mongoEx) {
          System.debug('MongoDB update failed: ' + mongoEx.getMessage());
          // Don't throw here - this is a helper method that shouldn't break the main flow
        }
      } else {
        System.debug(
          'No MongoDB ID found for Lead: ' + leadRecord.Id + ', skipping MongoDB update'
        );
      }
    } catch (Exception e) {
      System.debug('Error in saveRawMedicalReportToMongo: ' + e.getMessage());
      // Don't throw here either - this is a helper method that shouldn't break the main flow
    }
  }
}