public class LaunchThatRoundup {
  @invocableMethod(label='LT_Roundup_API')
  public static void campaignLTRoundup(List<Id> clientIds) {
    if (!System.IsBatch() && !System.isFuture()) {
      campaignLTRoundupFuture(clientIds);
    }
  }

  @future(callout=true)
  public static void campaignLTRoundupFuture(List<Id> clientIds) {
    try {
      Id clientId = clientIds[0];
      String result = campaignLTRoundupProcess(clientId);
      System.debug('Result: ' + result);
    } catch (Exception e) {
      System.debug('Error: ' + e.getMessage());
    }
  }

  public static String campaignLTRoundupProcess(Id currentId) {
    list<Api_Log__c> apiLogs = new List<Api_Log__c>();
    Client__c currentClient = [
      SELECT
        Id,
        Notes__c,
        First_diagnosis_or_spread_from_prior_dx__c,
        Deceased__c,
        City__c,
        Relationship_to_the_Deceased__c,
        State__c,
        Treatment_Date_s__c,
        Zip_Code__c,
        Date_Diagnosed_Injury_Date__c,
        Birth_Date__c,
        Where_treated_name__c,
        Best_Contact_Time__c,
        Emergency_contact_phone__c,
        Mobile__c,
        Name,
        Best_Contact_Method__c,
        Did_injured_party_reject_treatment__c,
        Gender__c,
        Name_of_Claimant_if_calling_for_someone__c,
        Product_Type__c,
        Personally_prepare_handle_product__c,
        Where_did_you_buy_product__c,
        How_often_did_you_use_this_product__c,
        Age_at_Diagnosis__c,
        Email__c,
        Deceased_State__c,
        When_last_exposed_used__c,
        Diagnosed_how_long_after_first_use__c,
        How_long_did_each_application_take__c,
        How_long_did_IP_use_product__c,
        Street__c,
        Diagnosis__c,
        Emergency_contact_name__c,
        Drs_able_to_provide_treatment_options__c,
        State_Injured__c,
        Emergency_contact_relationship__c,
        Date_Deceased__c,
        Where_diagnosed_name__c,
        How_many_times_per_year_used__c,
        Phone__c,
        Relationship_to_that_person__c,
        Where_treated_phone__c,
        Usage_Type__c,
        Is_IP_still_using_product__c,
        Age_at_Signup__c,
        Payment_Type__c,
        Type_of_treatment_received__c,
        Salesforce_Response__c,
        When_1st_exposed_used__c,
        Exposed_at_home_work_or_both__c,
        Alternative_Contact_Email__c,
        Where_diagnosed_phone__c,
        Where_did_you_apply__c,
        Where_treated_address__c,
        Where_diagnosed_address__c,
        Did_you_use_product_in_any_other_states__c,
        Calling_for_yourself_or_someone_else__c,
        Received_Treatment__c,
        Name_of_Medical_Provider_Doctor__c,
        Qualifier_Recording__c,
        Transfer_TimeStamp__c
      FROM Client__c
      WHERE Id = :currentId
    ];

    // check for each field
    // CONTACT INFO
    String name = currentClient.Name != null ? currentClient.Name : 'No Name';
    String phone = currentClient.Phone__c != null ? currentClient.Phone__c : 'No Phone';
    String alternativePhone = currentClient.Mobile__c != null ? currentClient.Mobile__c : 'No Phone';
    String alternativeEmail = currentClient.Alternative_Contact_Email__c != null ? currentClient.Alternative_Contact_Email__c : 'No Phone';
      
    String email = currentClient.Email__c != null ? currentClient.Email__c : 'No Email';
    String dob = currentClient.Birth_Date__c != null ? currentClient.Birth_Date__c : 'No DOB';
    String street = currentClient.Street__c != null ? currentClient.Street__c : 'No Street';
    String city = currentClient.City__c != null ? currentClient.City__c : 'No City';
    String state = currentClient.State__c != null ? currentClient.State__c : 'No State';
    String zip = currentClient.Zip_Code__c != null ? currentClient.Zip_Code__c : 'No Zip';
    String bestContactTime = currentClient.Best_Contact_Time__c != null
      ? currentClient.Best_Contact_Time__c
      : 'No Best Contact Time';
    String bestContactMethod = currentClient.Best_Contact_Method__c != null
      ? currentClient.Best_Contact_Method__c
      : 'No Best Contact Method';
    String emergencyContactName = currentClient.Emergency_contact_name__c != null
      ? currentClient.Emergency_contact_name__c
      : 'No Emergency Contact Name';
    String emergencyContactPhone = currentClient.Emergency_contact_phone__c != null
      ? currentClient.Emergency_contact_phone__c
      : 'No Emergency Contact Info';
    String emergencyContactRelationship = currentClient.Emergency_contact_relationship__c != null
      ? currentClient.Emergency_contact_relationship__c
      : 'No Emergency Contact Relationship';
    // LEAD INFORMATION
    String callingFor = currentClient.Calling_for_yourself_or_someone_else__c != null
      ? currentClient.Calling_for_yourself_or_someone_else__c
      : 'No Calling For';
    String exposedAtHomeOrWork = currentClient.Exposed_at_home_work_or_both__c != null
      ? currentClient.Exposed_at_home_work_or_both__c
      : 'No Exposure';
    String nameOfClaimant = currentClient.Name_of_Claimant_if_calling_for_someone__c != null
      ? currentClient.Name_of_Claimant_if_calling_for_someone__c
      : 'No Name of Claimant';
    String relationshipToClaimant = currentClient.Relationship_to_that_person__c != null
      ? currentClient.Relationship_to_that_person__c
      : 'No Relationship to Claimant';
    String gender = currentClient.Gender__c != null ? currentClient.Gender__c : 'No Gender';
    String ageAtSignup = String.valueOf(currentClient.Age_at_Signup__c) != null
      ? String.valueOf(currentClient.Age_at_Signup__c)
      : 'No Age at Signup';
    String deceased = currentClient.Deceased__c != null ? currentClient.Deceased__c : 'No Deceased';
    String relationshipToDeceased = currentClient.Relationship_to_the_Deceased__c != null
      ? currentClient.Relationship_to_the_Deceased__c
      : 'No Relationship to Deceased';
    String dateDeceased = currentClient.Date_Deceased__c != null
      ? currentClient.Date_Deceased__c
      : 'No Date Deceased';
    String howManyTimesPerYearUsed = currentClient.How_many_times_per_year_used__c != null
      ? currentClient.How_many_times_per_year_used__c
      : 'N/A';
    String stateDeceased = currentClient.Deceased_State__c != null
      ? currentClient.Deceased_State__c
      : 'No State Deceased';
    // INTAKE
    String alreadyWithAttorney = 'No';
    String productType = currentClient.Product_Type__c != null
      ? currentClient.Product_Type__c
      : 'No Product Type';
      
    String roundupWithinUS = 'Within the United States';
    String personallyHandleRoundup = currentClient.Personally_prepare_handle_product__c != null
      ? currentClient.Personally_prepare_handle_product__c
      : 'N/A';
    String roundupUsageType = currentClient.Usage_Type__c != null
      ? currentClient.Usage_Type__c
      : 'No Usage Type';
    String usedProductInOtherStates = currentClient.Did_you_use_product_in_any_other_states__c != null
      ? currentClient.Did_you_use_product_in_any_other_states__c
      : 'No Usage Type';
    String lengthOfProductApplication = currentClient.How_long_did_each_application_take__c != null
      ? currentClient.How_long_did_each_application_take__c
      : 'N/A';
    String howLongIPUsedProduct = currentClient.How_long_did_IP_use_product__c != null
      ? currentClient.How_long_did_IP_use_product__c
      : 'N/A';
    String stateInjured = currentClient.State_Injured__c != null
      ? currentClient.State_Injured__c
      : 'No State Injured';
    String isIPUsingProduct = currentClient.Is_IP_still_using_product__c != null
      ? currentClient.Is_IP_still_using_product__c
      : 'No Is IP still using Product';
    String firstExposure = currentClient.When_1st_exposed_used__c != null
      ? currentClient.When_1st_exposed_used__c
      : 'No First Exposure';
    String lastExposure = currentClient.When_last_exposed_used__c != null
      ? currentClient.When_last_exposed_used__c
      : 'No Last Exposure';
    String diagnosedHowLongAfterFirstUse = currentClient.Diagnosed_how_long_after_first_use__c != null
      ? currentClient.Diagnosed_how_long_after_first_use__c
      : 'N/A';
    String whereWasProductUsed = currentClient.Where_did_you_apply__c != null
      ? currentClient.Where_did_you_apply__c
      : 'No Where was Product Used';
    String whereWasProductPurchased = currentClient.Where_did_you_buy_product__c != null
      ? currentClient.Where_did_you_buy_product__c
      : 'No Where was Product Purchased';
    String paymentType = currentClient.Payment_Type__c != null
      ? currentClient.Payment_Type__c
      : 'No Payment Type';
    String howOftenUsed = currentClient.How_often_did_you_use_this_product__c != null
      ? currentClient.How_often_did_you_use_this_product__c
      : 'No How Often Used';
    String firstDiagnosisOrPrior = currentClient.First_diagnosis_or_spread_from_prior_dx__c != null
      ? currentClient.First_diagnosis_or_spread_from_prior_dx__c
      : 'No First Diagnosis or Spread from Prior';
    String diagnosis = currentClient.Diagnosis__c != null
      ? currentClient.Diagnosis__c
      : 'No Diagnosis';
    String dateDiagnosed = currentClient.Date_Diagnosed_Injury_Date__c != null
      ? currentClient.Date_Diagnosed_Injury_Date__c
      : 'No Date Diagnosed';
      String receivedTreatment = currentClient.Received_Treatment__c != null
      ? currentClient.Received_Treatment__c
      : 'No Treatment Received';
    String ageAtDiagnosis = String.valueOf(currentClient.Age_at_Diagnosis__c) != null
      ? String.valueOf(currentClient.Age_at_Diagnosis__c)
      : 'No Age at Diagnosis';
    String nameWhereDiagnosed = currentClient.Where_diagnosed_name__c != null
      ? currentClient.Where_diagnosed_name__c
      : 'No Name where Diagnosed';
    String addressWhereDiagnosed = currentClient.Where_diagnosed_address__c != null
      ? currentClient.Where_diagnosed_address__c
      : 'No Address where Diagnosed';
    String phoneWhereDiagnosed = currentClient.Where_diagnosed_phone__c != null
      ? currentClient.Where_diagnosed_phone__c
      : 'No Phone where Diagnosed';
    String physicianName = currentClient.Name_of_Medical_Provider_Doctor__c != null
      ? currentClient.Name_of_Medical_Provider_Doctor__c
      : 'No Physician Name';
    String drAbleToProvideTreatment = currentClient.Drs_able_to_provide_treatment_options__c != null
      ? currentClient.Drs_able_to_provide_treatment_options__c
      : 'No Dr Able to Provide Options';
    String rejectedTreatment = currentClient.Did_injured_party_reject_treatment__c != null
      ? currentClient.Did_injured_party_reject_treatment__c
      : 'No Rejected Treatment';
    String treatmentType = currentClient.Type_of_treatment_received__c != null
      ? currentClient.Type_of_treatment_received__c
      : 'No Treatment Type';
    String treatmentDate = currentClient.Treatment_Date_s__c != null
      ? currentClient.Treatment_Date_s__c
      : 'No Treatment Date';
    String whereTreatedName = currentClient.Where_treated_name__c != null
      ? currentClient.Where_treated_name__c
      : 'No Where Treated Name';
    String whereTreatedAddress = currentClient.Where_treated_address__c != null
      ? currentClient.Where_treated_address__c
      : 'No Where Treated Address';
    String whereTreatedPhone = currentClient.Where_treated_phone__c != null
      ? currentClient.Where_treated_phone__c
      : 'No Where Treated Address';
    String callRecordingLink = currentClient.Qualifier_Recording__c != null
      ? currentClient.Qualifier_Recording__c
      : 'No Where Treated Address';
    // NOTES
    String notes = currentClient.Notes__c != null ? currentClient.Notes__c : 'No Notes';

    // All data
    Map<String, Object> comments = new Map<String, Object>();
    comments.put('birthDate', dob);
    comments.put('street', street);
    comments.put('city', city);
    comments.put('state', state);
    comments.put('zip', zip);
    comments.put('bestContactTime', bestContactTime);
    comments.put('bestContactMethod', bestContactMethod);
    comments.put('emergencyContactName', emergencyContactName);
    comments.put('emergencyContactPhone', emergencyContactPhone);
    comments.put('alternativePhone', alternativePhone);
    comments.put('alternativeEmail', alternativeEmail);
      
    comments.put('emergencyContactRelationship', emergencyContactRelationship);
    comments.put('callingFor', callingFor);
    comments.put('nameOfClaimant', nameOfClaimant);
    comments.put('relationshipToClaimant', relationshipToClaimant);
    comments.put('gender', gender);
    comments.put('ageAtSignup', ageAtSignup);
    comments.put('deceased', deceased);
    comments.put('relationshipToDeceased', relationshipToDeceased);
    comments.put('dateDeceased', dateDeceased);
    comments.put('stateDeceased', stateDeceased);
    comments.put('alreadyWithAttorney', alreadyWithAttorney);
    comments.put('productType', productType);
    comments.put('howLongIPUsedProduct', howLongIPUsedProduct);
    comments.put('roundupWithinUS', roundupWithinUS);
    comments.put('roundupUsageType', roundupUsageType);
    comments.put('stateInjured', stateInjured);
    comments.put('isIPUsingProduct', isIPUsingProduct);
    comments.put('firstExposure', firstExposure);
    comments.put('lastExposure', lastExposure);
    comments.put('whereWasProductUsed', whereWasProductUsed);
    comments.put('whereWasProductPurchased', whereWasProductPurchased);
    comments.put('paymentType', paymentType);
    comments.put('personallyHandleRoundup', personallyHandleRoundup);
    comments.put('howOftenUsed', howOftenUsed);
    comments.put('howManyTimesPerYearUsed', howManyTimesPerYearUsed);
    comments.put('exposedAtHomeOrWork', exposedAtHomeOrWork);
    comments.put('usedProductInOtherStates', usedProductInOtherStates);
    comments.put('firstDiagnosisOrPrior', firstDiagnosisOrPrior);
    comments.put('dateDiagnosed', dateDiagnosed);
    comments.put('ageAtDiagnosis', ageAtDiagnosis);
    comments.put('nameWhereDiagnosed', nameWhereDiagnosed);
    comments.put('diagnosedHowLongAfterFirstUse', diagnosedHowLongAfterFirstUse);
    comments.put('addressWhereDiagnosed', addressWhereDiagnosed);
    comments.put('physicianName', physicianName);
    comments.put('drAbleToProvideTreatment', drAbleToProvideTreatment);
    comments.put('rejectedTreatment', rejectedTreatment);
    comments.put('lengthOfProductApplication', lengthOfProductApplication);
    comments.put('receivedTreatment', receivedTreatment);
    comments.put('phoneWhereDiagnosed', phoneWhereDiagnosed);
    comments.put('treatmentType', treatmentType);
    comments.put('treatmentDate', treatmentDate);
    comments.put('whereTreatedName', whereTreatedName);
    comments.put('whereTreatedAddress', whereTreatedAddress);
    comments.put('whereTreatedPhone', whereTreatedPhone);
    comments.put('callRecordingLink', callRecordingLink);
    comments.put('notes', notes);

    //String commentsJson = JSON.serializePretty(comments);

    Map<String, Object> payloadMap = new Map<String, Object>();
    payloadMap.put('first_name', name.split(' ')[0]);
    payloadMap.put('last_name', name.split(' ')[1]);
    payloadMap.put('full_name', name);
    payloadMap.put('phone', phone);
    payloadMap.put('email', email);
    payloadMap.put('diagnosis', diagnosis);
    //payloadMap.put('comments', commentsJson);
    payloadMap.put('comments', comments);
    payloadMap.put('call_start_time', currentClient.Transfer_TimeStamp__c);
    payloadMap.put('call id', currentClient.Id);
    // Add other fields here

    String jsonPayload = JSON.serializePretty(payloadMap);

    System.debug('FULL JSON Payload: ' + jsonPayload);
    //System.debug('comments: ' + commentsJson);
    System.debug('comments: ' + comments);

    try {
      //String apiEndpoint = 'https://hooks.zapier.com/hooks/catch/3626579/2pst0xj/';
      //Updated Endpoint for Launch That Roundup Leads (Zapier)
      String apiEndpoint = 'https://hooks.zapier.com/hooks/catch/3626579/utq04ut/';
      HttpRequest req = new HttpRequest();
      req.setEndpoint(apiEndpoint);
      req.setMethod('POST');
      req.setHeader('Content-Type', 'application/json');
      req.setBody(jsonPayload);

      Http http = new Http();
      HttpResponse res = http.send(req);

      // Create API log
      Api_Log__c success = new Api_Log__c();
      success.Body__c = jsonPayload;
      success.Response_Body__c = res.getBody();
      success.Response_Code__c = String.valueOf(res.getStatusCode());
      success.Method_Type__c = 'POST';
      success.Endpoint__c = apiEndpoint;
      apiLogs.add(success);

      // Process the response
      Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(
        res.getBody()
      );
      String isSuccess = (String) responseMap.get('status');

      if (isSuccess == 'success') {
        // Extract success Id
        String responseId = (String) responseMap.get('id');

        // update the lead with the response ID
        currentClient.Salesforce_Response__c = responseId;
        update currentClient;

        System.debug('Successfully submitted lead. Opportunity ID: ' + responseId);

        return 'Success: Lead submitted successfully';
      } else {
        System.debug('Submission failed: ' + responseMap);

        Api_Log__c failed = new Api_Log__c();
        failed.Body__c = 'CHECK SYSTEM DEBUG';
        failed.Response_Body__c = JSON.serializePretty(responseMap);
        failed.Response_Code__c = String.valueOf(res.getStatusCode());
        failed.Method_Type__c = 'POST';
        failed.Endpoint__c = 'https://hooks.zapier.com/hooks/catch/3626579/2pst0xj/';
        apiLogs.add(failed);

        return 'Failed Submission: ' + responseMap;
      }
    } catch (Exception e) {
      System.debug('Error: ' + e.getMessage());

      // Log the exception
      Api_Log__c serverError = new Api_Log__c();
      serverError.Body__c = e.getStackTraceString();
      serverError.Response_Body__c = 'Exception: ' + e.getMessage();
      serverError.Response_Code__c = '500';
      serverError.Method_Type__c = 'POST';
      serverError.Endpoint__c = 'https://hooks.zapier.com/hooks/catch/3626579/2pst0xj/';
      apiLogs.add(serverError);

      return 'Error: ' + e.getMessage();
    } finally {
      // Insert API logs if they exist
      if (!apiLogs.isEmpty()) {
        insert apiLogs;
      }
    }
  }
}