public class NadrichLawParaquat {
  @invocableMethod(label='NLC_PARAQUAT_API')
  public static void campaignNLCParaquat(List<Id> clientIds) {
    if (!System.IsBatch() && !System.isFuture()) {
      campaignNLCParaquatFuture(clientIds);
    }
  }

  @future(callout=true)
  public static void campaignNLCParaquatFuture(List<Id> clientIds) {
    try {
      Id clientId = clientIds[0];
      String result = campaignNLCParaquatProcess(clientId);
      System.debug('Result: ' + result);
    } catch (Exception e) {
      System.debug('Error: ' + e.getMessage());
    }
  }

  public static String campaignNLCParaquatProcess(Id currentId) {
    list<Api_Log__c> apiLogs = new List<Api_Log__c>();
    Client__c currentClient = [
      SELECT
        Best_Contact_Method__c,
        Farm_Type_and_Address__c,
        Age_at_Diagnosis__c,
        Notes__c,
        Did_IP_purchase_product__c,
        State_Injured__c,
        Date_Diagnosed_Injury_Date__c,
        How_long_did_each_application_take__c,
        Usage_Type__c,
        Name_of_Medical_Provider_Doctor__c,
        Where_treated_name__c,
        Name_of_Farm__c,
        Where_diagnosed_phone__c,
        Medication__c,
        What_was_the_purpose_of_the_product_used__c,
        Deceased__c,
        Where_treated_phone__c,
        Mobile__c,
        Alternative_Contact_Email__c,
        Copy_of_court_docs_appointing_your_rep__c,
        Gender__c,
        Email__c,
        State__c,
        Emergency_contact_phone__c,
        Deceased_State__c,
        Where_diagnosed_address__c,
        How_long_was_IP_exposed__c,
        Date_Deceased__c,
        Who_supplied_or_purchased_the_product__c,
        Product_Type__c,
        Emergency_contact_relationship__c,
        Best_Contact_Time__c,
        Calling_for_yourself_or_someone_else__c,
        Birth_Date__c,
        Where_diagnosed_name__c,
        How_were_you_exposed__c,
        Exposure_Mixed_Sprayed_Applied_etc__c,
        Medication_date_range__c,
        Name,
        How_often_did_you_use_this_product__c,
        Street__c,
        Where_treated_address__c,
        Type_of_Dr_involved_with_treatment__c,
        Treatment_Date_s__c,
        Type_of_treatment_received__c,
        When_1st_exposed_used__c,
        Diagnosis__c,
        Relationship_to_the_Deceased__c,
        Name_of_Claimant_if_calling_for_someone__c,
        Proof_Of_Purchase__c,
        When_last_exposed_used__c,
        Emergency_contact_name__c,
        Willing_to_provide_copy_of_med_records__c,
        Zip_Code__c,
        City__c,
        Phone__c
      FROM Client__c
      WHERE Id = :currentId
    ];

    if (currentClient == null) {
      System.debug('Client not found');
      return 'Client not found';
    }

    // check all fields
    // Check all fields for null and assign default values
    String clientName = currentClient.Name != null ? currentClient.Name : 'No Name Provided';
    String bestContactMethod = currentClient.Best_Contact_Method__c != null
      ? currentClient.Best_Contact_Method__c
      : 'No Contact Method Provided';
    String farmTypeAndAddress = currentClient.Farm_Type_and_Address__c != null
      ? currentClient.Farm_Type_and_Address__c
      : 'No Farm Type or Address Provided';
    String ageAtDiagnosis = String.valueOf(currentClient.Age_at_Diagnosis__c) != null
      ? String.valueOf(currentClient.Age_at_Diagnosis__c)
      : 'No Age at Diagnosis Provided';
    String notes = currentClient.Notes__c != null ? currentClient.Notes__c : 'No Notes Provided';
    String didIpPurchaseProduct = currentClient.Did_IP_purchase_product__c != null
      ? currentClient.Did_IP_purchase_product__c
      : 'No Purchase Info Provided';
    String stateInjured = currentClient.State_Injured__c != null
      ? currentClient.State_Injured__c
      : 'No State Injured Provided';
    String dateDiagnosedInjuryDate = currentClient.Date_Diagnosed_Injury_Date__c != null
      ? currentClient.Date_Diagnosed_Injury_Date__c
      : 'No Diagnosis Date Provided';
    String howLongEachApplication = currentClient.How_long_did_each_application_take__c != null
      ? currentClient.How_long_did_each_application_take__c
      : 'No Application Duration Provided';
    String usageType = currentClient.Usage_Type__c != null
      ? currentClient.Usage_Type__c
      : 'No Usage Type Provided';
    String medicalProviderName = currentClient.Name_of_Medical_Provider_Doctor__c != null
      ? currentClient.Name_of_Medical_Provider_Doctor__c
      : 'No Medical Provider Name Provided';
    String whereTreatedName = currentClient.Where_treated_name__c != null
      ? currentClient.Where_treated_name__c
      : 'No Treatment Location Name Provided';
    String nameOfFarm = currentClient.Name_of_Farm__c != null
      ? currentClient.Name_of_Farm__c
      : 'No Farm Name Provided';
    String whereDiagnosedPhone = currentClient.Where_diagnosed_phone__c != null
      ? currentClient.Where_diagnosed_phone__c
      : 'No Diagnosis Phone Provided';
    String medication = currentClient.Medication__c != null
      ? currentClient.Medication__c
      : 'No Medication Info Provided';
    String purposeOfProduct = currentClient.What_was_the_purpose_of_the_product_used__c != null
      ? currentClient.What_was_the_purpose_of_the_product_used__c
      : 'No Product Purpose Provided';
    String deceased = currentClient.Deceased__c != null
      ? currentClient.Deceased__c
      : 'No Deceased Info Provided';
    String whereTreatedPhone = currentClient.Where_treated_phone__c != null
      ? currentClient.Where_treated_phone__c
      : 'No Treatment Phone Provided';
    String mobile = currentClient.Mobile__c != null
      ? currentClient.Mobile__c
      : 'No Mobile Provided';
    String alternativeContactEmail = currentClient.Alternative_Contact_Email__c != null
      ? currentClient.Alternative_Contact_Email__c
      : 'No Alternative Email Provided';
    String copyOfCourtDocs = currentClient.Copy_of_court_docs_appointing_your_rep__c != null
      ? currentClient.Copy_of_court_docs_appointing_your_rep__c
      : 'No Court Docs Provided';
    String gender = currentClient.Gender__c != null
      ? currentClient.Gender__c
      : 'No Gender Provided';
    String email = currentClient.Email__c != null ? currentClient.Email__c : 'No Email Provided';
    String state = currentClient.State__c != null ? currentClient.State__c : 'No State Provided';
    String emergencyContactPhone = currentClient.Emergency_contact_phone__c != null
      ? currentClient.Emergency_contact_phone__c
      : 'No Emergency Contact Phone Provided';
    String deceasedState = currentClient.Deceased_State__c != null
      ? currentClient.Deceased_State__c
      : 'No Deceased State Provided';
    String whereDiagnosedAddress = currentClient.Where_diagnosed_address__c != null
      ? currentClient.Where_diagnosed_address__c
      : 'No Diagnosis Address Provided';
    String howLongExposed = currentClient.How_long_was_IP_exposed__c != null
      ? currentClient.How_long_was_IP_exposed__c
      : 'No Exposure Duration Provided';
    String dateDeceased = currentClient.Date_Deceased__c != null
      ? currentClient.Date_Deceased__c
      : 'No Date of Death Provided';
    String whoSuppliedProduct = currentClient.Who_supplied_or_purchased_the_product__c != null
      ? currentClient.Who_supplied_or_purchased_the_product__c
      : 'No Supplier Info Provided';
    String productType = currentClient.Product_Type__c != null
      ? currentClient.Product_Type__c
      : 'No Product Type Provided';
    String emergencyContactRelationship = currentClient.Emergency_contact_relationship__c != null
      ? currentClient.Emergency_contact_relationship__c
      : 'No Emergency Contact Relationship Provided';
    String bestContactTime = currentClient.Best_Contact_Time__c != null
      ? currentClient.Best_Contact_Time__c
      : 'No Best Contact Time Provided';
    String callingForYourself = currentClient.Calling_for_yourself_or_someone_else__c != null
      ? currentClient.Calling_for_yourself_or_someone_else__c
      : 'No Caller Info Provided';
    String birthDate = currentClient.Birth_Date__c != null
      ? currentClient.Birth_Date__c
      : 'No Birth Date Provided';
    String whereDiagnosedName = currentClient.Where_diagnosed_name__c != null
      ? currentClient.Where_diagnosed_name__c
      : 'No Diagnosis Location Name Provided';
    String howWereExposed = currentClient.How_were_you_exposed__c != null
      ? currentClient.How_were_you_exposed__c
      : 'No Exposure Info Provided';
    String phone = currentClient.Phone__c != null ? currentClient.Phone__c : 'No Phone Provided';

    // Prep Json and convert to string for summary
    // Build a JSON object for the summary field
    Map<String, Object> summaryData = new Map<String, Object>();

    // Contact Information
    Map<String, Object> contactInfo = new Map<String, Object>();
    contactInfo.put('Best_Contact_Method', bestContactMethod);
    contactInfo.put('Best_Contact_Time', bestContactTime);
    contactInfo.put('Mobile', mobile);
    contactInfo.put('Alternative_Email', alternativeContactEmail);
    contactInfo.put('Birth_Date', birthDate);
    contactInfo.put('Gender', gender);
    contactInfo.put('Street', currentClient.Street__c);
    contactInfo.put('City', currentClient.City__c);
    contactInfo.put('State', state);
    contactInfo.put('Zip_Code', currentClient.Zip_Code__c);
    contactInfo.put('Calling_For', callingForYourself);
    contactInfo.put('Claimant_Name', currentClient.Name_of_Claimant_if_calling_for_someone__c);
    summaryData.put('Contact_Information', contactInfo);

    // Medical Information
    Map<String, Object> medicalInfo = new Map<String, Object>();
    medicalInfo.put('Diagnosis', currentClient.Diagnosis__c);
    medicalInfo.put('Age_at_Diagnosis', ageAtDiagnosis);
    medicalInfo.put('Date_Diagnosed', dateDiagnosedInjuryDate);
    medicalInfo.put('Deceased', deceased);
    medicalInfo.put('Date_Deceased', dateDeceased);
    medicalInfo.put('Deceased_State', deceasedState);
    medicalInfo.put('Relationship_to_Deceased', currentClient.Relationship_to_the_Deceased__c);
    medicalInfo.put('Where_Diagnosed_Name', whereDiagnosedName);
    medicalInfo.put('Where_Diagnosed_Phone', whereDiagnosedPhone);
    medicalInfo.put('Where_Diagnosed_Address', whereDiagnosedAddress);
    medicalInfo.put('Medical_Provider', medicalProviderName);
    medicalInfo.put('Where_Treated_Name', whereTreatedName);
    medicalInfo.put('Where_Treated_Phone', whereTreatedPhone);
    medicalInfo.put('Where_Treated_Address', currentClient.Where_treated_address__c);
    medicalInfo.put('Doctor_Type', currentClient.Type_of_Dr_involved_with_treatment__c);
    medicalInfo.put('Treatment_Dates', currentClient.Treatment_Date_s__c);
    medicalInfo.put('Treatment_Type', currentClient.Type_of_treatment_received__c);
    medicalInfo.put('Medication', medication);
    medicalInfo.put('Medication_Date_Range', currentClient.Medication_date_range__c);
    medicalInfo.put(
      'Provide_Medical_Records',
      currentClient.Willing_to_provide_copy_of_med_records__c
    );
    summaryData.put('Medical_Information', medicalInfo);

    // Exposure Information
    Map<String, Object> exposureInfo = new Map<String, Object>();
    exposureInfo.put('Farm_Name', nameOfFarm);
    exposureInfo.put('Farm_Type_and_Address', farmTypeAndAddress);
    exposureInfo.put('First_Exposure_Date', currentClient.When_1st_exposed_used__c);
    exposureInfo.put('Last_Exposure_Date', currentClient.When_last_exposed_used__c);
    exposureInfo.put('How_Exposed', howWereExposed);
    exposureInfo.put('Exposure_Method', currentClient.Exposure_Mixed_Sprayed_Applied_etc__c);
    exposureInfo.put('Exposure_Duration', howLongExposed);
    exposureInfo.put('Application_Duration', howLongEachApplication);
    exposureInfo.put('Usage_Frequency', currentClient.How_often_did_you_use_this_product__c);
    exposureInfo.put('Usage_Type', usageType);
    exposureInfo.put('Product_Type', productType);
    exposureInfo.put('Product_Purpose', purposeOfProduct);
    exposureInfo.put('IP_Purchased_Product', didIpPurchaseProduct);
    exposureInfo.put('Product_Supplier', whoSuppliedProduct);
    exposureInfo.put('Proof_of_Purchase', currentClient.Proof_Of_Purchase__c);
    exposureInfo.put('State_Injured', stateInjured);
    summaryData.put('Exposure_Information', exposureInfo);

    // Emergency Contact
    Map<String, Object> emergencyContact = new Map<String, Object>();
    emergencyContact.put('Name', currentClient.Emergency_contact_name__c);
    emergencyContact.put('Phone', emergencyContactPhone);
    emergencyContact.put('Relationship', emergencyContactRelationship);
    summaryData.put('Emergency_Contact', emergencyContact);

    // Additional Information
    Map<String, Object> additionalInfo = new Map<String, Object>();
    additionalInfo.put('Court_Documents', copyOfCourtDocs);
    additionalInfo.put('Notes', notes);
    summaryData.put('Additional_Information', additionalInfo);

    // Convert to JSON string
    String summaryJson = JSON.serializePretty(summaryData);

    // urlencoded payload
    Map<String, Object> payloadMap = new Map<String, Object>();
    payloadMap.put('First', clientName.split(' ')[0]);
    payloadMap.put('Last', clientName.split(' ')[1]);
    payloadMap.put('Email', email);
    payloadMap.put('Phone', phone);
    payloadMap.put('Summary', summaryJson);

    String payload = JSON.serialize(payloadMap);

    System.debug('URLENCODED Payload: ' + payload);
    System.debug('contactInfo: ' + contactInfo);
    System.debug('medicalInfo: ' + medicalInfo);
    System.debug('exposureInfo: ' + exposureInfo);
    System.debug('emergencyContact: ' + emergencyContact);
    System.debug('additionalInfo: ' + additionalInfo);

    // Make the HTTP request
    try {
      HttpRequest req = new HttpRequest();
      req.setEndpoint(
        'https://personalinjurylawcal.leaddocket.com/opportunities/formjson/58?apikey=7afc93ac'
      );
      req.setMethod('POST');
      req.setHeader('Content-Type', 'application/json');
      req.setBody(payload);

      Http http = new Http();
      HttpResponse res = http.send(req);

      // Create API log
      Api_Log__c apiLog = new Api_Log__c();
      apiLog.Body__c = payload;
      apiLog.Response_Body__c = res.getBody();
      apiLog.Response_Code__c = String.valueOf(res.getStatusCode());
      apiLog.Method_Type__c = 'POST';
      apiLog.Endpoint__c = ' https://personalinjurylawcal.leaddocket.com/opportunities/formjson/58';
      apiLogs.add(apiLog);

      // Process the response
      Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(
        res.getBody()
      );
      Boolean isSuccess = (Boolean) responseMap.get('success');

      if (isSuccess) {
        // Extract opportunityId
        Object opportunityIdObj = responseMap.get('opportunityId');
        if (opportunityIdObj != null) {
          String opportunityId = String.valueOf(opportunityIdObj);

          // Update client record
          currentClient.Salesforce_Response__c = opportunityId;
          update currentClient;

          System.debug('Successfully submitted lead. Opportunity ID: ' + opportunityId);
        }
        return 'Success: Lead submitted successfully';
      } else {
        String errorMessage = (String) responseMap.get('message');
        System.debug('Submission failed: ' + errorMessage);
        return 'Failed: ' + errorMessage;
      }
    } catch (Exception e) {
      System.debug('Error making API call: ' + e.getMessage() + ' ' + e.getStackTraceString());

      // Log the exception
      Api_Log__c apiLog = new Api_Log__c();
      apiLog.Body__c = payload;
      apiLog.Response_Body__c = 'Exception: ' + e.getMessage();
      apiLog.Response_Code__c = '500';
      apiLog.Method_Type__c = 'POST';
      apiLog.Endpoint__c = ' https://personalinjurylawcal.leaddocket.com/opportunities/formjson/58';
      apiLogs.add(apiLog);

      return 'Error: ' + e.getMessage();
    } finally {
      // Insert API logs if they exist
      if (!apiLogs.isEmpty()) {
        insert apiLogs;
      }
    }
  }
}