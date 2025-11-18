/**
 * @File Name : BroughtonCampaignBardCatheter.cls
 * @Description : This class pushes clients to Broughton Partners API for Bard PowerPort Catheter campaign.
 * @author : Alejandro Bernal
 * @modification :
 * @Last Modified On : March 10, 2025
 * @Modification Log :
 *==============================================================================
 * Ver |   Date   |      Author      |  Modification
 *==============================================================================
 * 1.0 | 03/10/25 | Alejandro Bernal |  Initial Version
 **/
public with sharing class BroughtonCampaignBardCatheter {
  @invocableMethod(label='BP_CATHETER_API')
  public static void campaignBPBardPowerPortCatheter(List<Id> clientIds) {
    if (!System.IsBatch() && !System.isFuture()) {
      campaignBPBardPowerPortCatheterFuture(clientIds);
    }
  }

  @future(callout=true)
  public static void campaignBPBardPowerPortCatheterFuture(List<Id> clientIds) {
    try {
      Id clientId = clientIds[0];
      String result = campaignBPBardPowerportCatheterProcess(clientId);

      // Get the salesforce response
      Client__c currentClient = [SELECT Salesforce_Response__c FROM Client__c WHERE Id = :clientId];

      System.debug('Result: ' + currentClient.Salesforce_Response__c);
    } catch (Exception e) {
      System.debug('Error: ' + e.getMessage());
    }
  }

  public static String campaignBPBardPowerportCatheterProcess(Id currentId) {
    list<Api_Log__c> apiLogs = new List<Api_Log__c>();

    Client__c currentClient = [
      SELECT
        City__c,
        Best_Contact_Method__c,
        Product_Type__c,
        Date_received_Implant__c,
        Name,
        Emergency_contact_phone__c,
        Type_of_Corrective_Treatment__c,
        Name_of_Medical_Provider_Doctor__c,
        Corrective_Hospital_Phone__c,
        Relationship_to_the_Deceased__c,
        State_of_revision_removal__c,
        Age_at_Signup__c,
        Copy_of_court_docs_appointing_your_rep__c,
        Secondary_treatment_date__c,
        Secondary_company_name__c,
        Complication__c,
        Best_Contact_Time__c,
        Deceased__c,
        Notes__c,
        Name_of_doctor_who_treated_IP__c,
        Birth_Date__c,
        Alternative_Contact_Email__c,
        Reason_for_implant__c,
        Implant_Hospital_Phone__c,
        Corrective_Hospital_Name__c,
        Mobile__c,
        Deceased_State__c,
        Was_there_a_removal_surgery__c,
        Corrective_Hospital_Address__c,
        Qualifier_Recording__c,
        Gender__c,
        Street__c,
        Emergency_contact_name__c,
        Emergency_contact_relationship__c,
        When_last_seen_doctor_regarding_mesh__c,
        How_long_were_you_hospitalized_for__c,
        Calling_for_yourself_or_someone_else__c,
        Name_of_Claimant_if_calling_for_someone__c,
        Implant_Hospital_Address__c,
        Secondary_hospital_address__c,
        Phone__c,
        Date_Deceased__c,
        Willing_to_provide_copy_of_med_records__c,
        Date_received_revision_or_removal__c,
        Zip_Code__c,
        Date_Diagnosed_Injury_Date__c,
        Implant_Hospital_Name__c,
        Email__c,
        How_many_surgeries_has_the_IP_had__c,
        State__c,
        //List_ID__c,
        Salesforce_Response__c
      FROM Client__c
      WHERE Id = :currentId
    ];

    // Required fields to make post
    String firstName = currentClient.Name.split(' ')[0];
    String lastName = currentClient.Name.split(' ')[1];
    System.debug('First Name: ' + firstName + ' Last Name: ' + lastName);
    String token = Label.Broughton_Token; // is there a different one?
    String phone = currentClient.Phone__c == null ? 'N/A' : currentClient.Phone__c;
    String gender = currentClient.Gender__c == null ? 'N/A' : currentClient.Gender__c;
    String birthDate = currentClient.Birth_Date__c == null ? 'N/A' : currentClient.Birth_Date__c;
    String ageAtSignUp = String.valueOf(currentClient.Age_at_Signup__c) == null
      ? 'N/A'
      : String.valueOf(currentClient.Age_at_Signup__c);
    String altPhone = currentClient.Mobile__c == null ? 'N/A' : currentClient.Mobile__c;
    String email = currentClient.Email__c == null ? 'N/A' : currentClient.Email__c;
    String altEmail = currentClient.Alternative_Contact_Email__c == null
      ? 'N/A'
      : currentClient.Alternative_Contact_Email__c;
    String street = currentClient.Street__c == null ? 'N/A' : currentClient.Street__c;
    String city = currentClient.City__c == null ? 'N/A' : currentClient.City__c;
    String state = currentClient.State__c == null ? 'N/A' : currentClient.State__c;
    String zip = currentClient.Zip_Code__c == null ? 'N/A' : currentClient.Zip_Code__c;
    String contactTime = currentClient.Best_Contact_Time__c == null
      ? 'N/A'
      : currentClient.Best_Contact_Time__c;
    String contactMethod = currentClient.Best_Contact_Method__c == null
      ? 'N/A'
      : currentClient.Best_Contact_Method__c;
    String emergencyContactName = currentClient.Emergency_contact_name__c == null
      ? 'N/A'
      : currentClient.Emergency_contact_name__c;
    String emergencyContactPhone = currentClient.Emergency_contact_phone__c == null
      ? 'N/A'
      : currentClient.Emergency_contact_phone__c;
    String emergencyContactRelationship = currentClient.Emergency_contact_relationship__c == null
      ? 'N/A'
      : currentClient.Emergency_contact_relationship__c;
    String callingFor = currentClient.Calling_for_yourself_or_someone_else__c == null
      ? 'N/A'
      : currentClient.Calling_for_yourself_or_someone_else__c;
    String nameOfClaimant = currentClient.Name_of_Claimant_if_calling_for_someone__c == null
      ? 'N/A'
      : currentClient.Name_of_Claimant_if_calling_for_someone__c;
    String courtDocAppointingYourRep = currentClient.Copy_of_court_docs_appointing_your_rep__c ==
      null
      ? 'N/A'
      : currentClient.Copy_of_court_docs_appointing_your_rep__c;
    String relationshipToDeceased = currentClient.Relationship_to_the_Deceased__c == null
      ? 'N/A'
      : currentClient.Relationship_to_the_Deceased__c;
    String injuredPartyDeceased = currentClient.Deceased__c == null
      ? 'N/A'
      : currentClient.Deceased__c;
    String stateOfDeceased = currentClient.Deceased_State__c == null
      ? 'N/A'
      : currentClient.Deceased_State__c;
    String dateOfDeath = currentClient.Date_Deceased__c == null
      ? 'N/A'
      : currentClient.Date_Deceased__c;

    // Questions
    String typeOfTreatment = currentClient.Type_of_Corrective_Treatment__c == null
      ? 'N/A'
      : currentClient.Type_of_Corrective_Treatment__c;
    String reasonOfImplant = currentClient.Reason_for_implant__c == null
      ? 'N/A'
      : currentClient.Reason_for_implant__c;
    String productType = currentClient.Product_Type__c == null
      ? 'N/A'
      : currentClient.Product_Type__c;
    String dateOfImplant = currentClient.Date_received_Implant__c == null
      ? 'N/A'
      : currentClient.Date_received_Implant__c;
    String nameOfPhysician = currentClient.Name_of_Medical_Provider_Doctor__c == null
      ? 'N/A'
      : currentClient.Name_of_Medical_Provider_Doctor__c;
    String hospitalName = currentClient.Implant_Hospital_Name__c == null
      ? 'N/A'
      : currentClient.Implant_Hospital_Name__c;
    String hospitalPhone = currentClient.Implant_Hospital_Phone__c == null
      ? 'N/A'
      : currentClient.Implant_Hospital_Phone__c;
    String hospitalAddress = currentClient.Implant_Hospital_Address__c == null
      ? 'N/A'
      : currentClient.Implant_Hospital_Address__c;
    String complicationWithImplant = currentClient.Complication__c == null
      ? 'N/A'
      : currentClient.Complication__c;
    String timeHospitalized = currentClient.How_long_were_you_hospitalized_for__c == null
      ? 'N/A'
      : currentClient.How_long_were_you_hospitalized_for__c;
    String removalSurgery = currentClient.Was_there_a_removal_surgery__c == null
      ? 'N/A'
      : currentClient.Was_there_a_removal_surgery__c;
    String injuryDate = currentClient.Date_Diagnosed_Injury_Date__c == null
      ? 'N/A'
      : currentClient.Date_Diagnosed_Injury_Date__c;
    String dateReceivedRevision = currentClient.Date_received_revision_or_removal__c == null
      ? 'N/A'
      : currentClient.Date_received_revision_or_removal__c;
    String stateRemoval = currentClient.State_of_revision_removal__c == null
      ? 'N/A'
      : currentClient.State_of_revision_removal__c;
    String revisionHospitalName = currentClient.Corrective_Hospital_Name__c == null
      ? 'N/A'
      : currentClient.Corrective_Hospital_Name__c;
    String revisionHospitalAddress = currentClient.Corrective_Hospital_Address__c == null
      ? 'N/A'
      : currentClient.Corrective_Hospital_Address__c;
    String revisionHospitalPhone = currentClient.Corrective_Hospital_Phone__c == null
      ? 'N/A'
      : currentClient.Corrective_Hospital_Phone__c;
    String secondaryTreatmentDate = currentClient.Secondary_treatment_date__c == null
      ? 'N/A'
      : currentClient.Secondary_treatment_date__c;
    String secondaryHospitalName = currentClient.Secondary_company_name__c == null
      ? 'N/A'
      : currentClient.Secondary_company_name__c;
    String secondaryHospitalAddress = currentClient.Secondary_hospital_address__c == null
      ? 'N/A'
      : currentClient.Secondary_hospital_address__c;
    String nameOfDoctorTreatedIP = currentClient.Name_of_doctor_who_treated_IP__c == null
      ? 'N/A'
      : currentClient.Name_of_doctor_who_treated_IP__c;
    String totalSurgeries = currentClient.How_many_surgeries_has_the_IP_had__c == null
      ? 'N/A'
      : currentClient.How_many_surgeries_has_the_IP_had__c;
    String lastSeenDoctor = String.valueOf(currentClient.When_last_seen_doctor_regarding_mesh__c) ==
      null
      ? 'N/A'
      : String.valueOf(currentClient.When_last_seen_doctor_regarding_mesh__c);
    String willingToProvideRecords = currentClient.Willing_to_provide_copy_of_med_records__c == null
      ? 'N/A'
      : currentClient.Willing_to_provide_copy_of_med_records__c;
    String qualifierRecording = currentClient.Qualifier_Recording__c == null
      ? 'N/A'
      : currentClient.Qualifier_Recording__c;
    String notes = currentClient.Notes__c == null ? 'N/A' : currentClient.Notes__c;
    String campaignId = '';

    Map<String, Object> payloadMap = new Map<String, Object>();
    payloadMap.put('token', token);
    payloadMap.put('firstName', firstName);
    payloadMap.put('lastName', lastName);
    payloadMap.put('phone', currentClient.Phone__c);
    payloadMap.put('email', email);
    payloadMap.put('street', street);
    payloadMap.put('city', city);
    payloadMap.put('state', state);
    payloadMap.put('zip', zip);
    payloadMap.put('caseType', 'PowerPort');
    payloadMap.put('intakeSource', 'BP_LegalLeads_PowerPort');
    payloadMap.put('formSubmissionDateTime', Datetime.now().format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\''));
    payloadMap.put('campaignId', campaignId);

    // Form questions array
    List<Object> questions = new List<Object>();

    Map<String, Object> question1 = new Map<String, Object>();
    question1.put('opt', 'opt');
    question1.put('Are you already represented by another law firm for this specific issue?', 'No');
    questions.add(new Map<String, Object>{ 'question' => question1 });

    Map<String, Object> question2 = new Map<String, Object>();
    question2.put('opt', 'opt');
    question2.put(
      'Did you or a loved one have/had an implantable port-catheter surgically implanted in your body?',
      'Yes'
    );
    questions.add(new Map<String, Object>{ 'question' => question2 });

    Map<String, Object> question3 = new Map<String, Object>();
    question3.put('opt', 'opt');
    question3.put(
      'Has the injured party undergone any of the following procedures regarding the implanted port-catheter?',
      typeOfTreatment
    );
    questions.add(new Map<String, Object>{ 'question' => question3 });

    Map<String, Object> question4 = new Map<String, Object>();
    question4.put('opt', 'opt');
    question4.put(
      'Description of ailment that required port-a-cath implantation:',
      reasonOfImplant
    );
    questions.add(new Map<String, Object>{ 'question' => question4 });

    Map<String, Object> question5 = new Map<String, Object>();
    question5.put('opt', 'opt');
    question5.put(
      'Which brand of port-catheter did the injured party have implanted?',
      productType
    );
    questions.add(new Map<String, Object>{ 'question' => question5 });

    Map<String, Object> question6 = new Map<String, Object>();
    question6.put('opt', 'opt');
    question6.put('Date of implant:', dateOfImplant);
    questions.add(new Map<String, Object>{ 'question' => question6 });

    Map<String, Object> question7 = new Map<String, Object>();
    question7.put('opt', 'opt');
    question7.put('Physician who implanted the catheter/implanted port?', nameOfPhysician);
    questions.add(new Map<String, Object>{ 'question' => question7 });

    Map<String, Object> question8 = new Map<String, Object>();
    question8.put('opt', 'opt');
    question8.put('Implant Hospital Name:', hospitalName);
    questions.add(new Map<String, Object>{ 'question' => question8 });

    Map<String, Object> question9 = new Map<String, Object>();
    question9.put('opt', 'opt');
    question9.put('Implant Hospital Phone:', hospitalPhone);
    questions.add(new Map<String, Object>{ 'question' => question9 });

    Map<String, Object> question10 = new Map<String, Object>();
    question10.put('opt', 'opt');
    question10.put('Implant Hospital Address:', hospitalAddress);
    questions.add(new Map<String, Object>{ 'question' => question10 });

    Map<String, Object> question11 = new Map<String, Object>();
    question11.put('opt', 'opt');
    question11.put(
      'What type of complications has the injured party experienced from the PowerPort implant?',
      complicationWithImplant
    );
    questions.add(new Map<String, Object>{ 'question' => question11 });

    Map<String, Object> question12 = new Map<String, Object>();
    question12.put('opt', 'opt');
    question12.put('How long were you hospitalized for?', timeHospitalized);
    questions.add(new Map<String, Object>{ 'question' => question12 });

    Map<String, Object> question13 = new Map<String, Object>();
    question13.put('opt', 'opt');
    question13.put('Was there a removal surgery of the port?', removalSurgery);
    questions.add(new Map<String, Object>{ 'question' => question13 });

    Map<String, Object> question14 = new Map<String, Object>();
    question14.put('opt', 'opt');
    question14.put('Date diagnosed or injury date:', injuryDate);
    questions.add(new Map<String, Object>{ 'question' => question14 });

    Map<String, Object> question15 = new Map<String, Object>();
    question15.put('opt', 'opt');
    question15.put('Revision surgery date:', dateReceivedRevision);
    questions.add(new Map<String, Object>{ 'question' => question15 });

    Map<String, Object> question16 = new Map<String, Object>();
    question16.put('opt', 'opt');
    question16.put('State of revision/removal:', stateRemoval);
    questions.add(new Map<String, Object>{ 'question' => question16 });

    Map<String, Object> question17 = new Map<String, Object>();
    question17.put('opt', 'opt');
    question17.put('Revision hospital name:', revisionHospitalName);
    questions.add(new Map<String, Object>{ 'question' => question17 });

    Map<String, Object> question18 = new Map<String, Object>();
    question18.put('opt', 'opt');
    question18.put('Revision hospital address:', revisionHospitalAddress);
    questions.add(new Map<String, Object>{ 'question' => question18 });

    Map<String, Object> question19 = new Map<String, Object>();
    question19.put('opt', 'opt');
    question19.put('Revision hospital phone:', revisionHospitalPhone);
    questions.add(new Map<String, Object>{ 'question' => question19 });

    Map<String, Object> question20 = new Map<String, Object>();
    question20.put('opt', 'opt');
    question20.put('Second revision date:', secondaryTreatmentDate);
    questions.add(new Map<String, Object>{ 'question' => question20 });

    Map<String, Object> question21 = new Map<String, Object>();
    question21.put('opt', 'opt');
    question21.put('Second revision hospital name:', secondaryHospitalName);
    questions.add(new Map<String, Object>{ 'question' => question21 });

    Map<String, Object> question22 = new Map<String, Object>();
    question22.put('opt', 'opt');
    question22.put('Second revision hospital address:', secondaryHospitalAddress);
    questions.add(new Map<String, Object>{ 'question' => question22 });

    Map<String, Object> question23 = new Map<String, Object>();
    question23.put('opt', 'opt');
    question23.put('Name of doctor who treated injured party:', nameOfDoctorTreatedIP);
    questions.add(new Map<String, Object>{ 'question' => question23 });

    Map<String, Object> question24 = new Map<String, Object>();
    question24.put('opt', 'opt');
    question24.put('How many revision surgeries has the injured party had?', totalSurgeries);
    questions.add(new Map<String, Object>{ 'question' => question24 });

    Map<String, Object> question25 = new Map<String, Object>();
    question25.put('opt', 'opt');
    question25.put('Approximate date of last revision/removal:', lastSeenDoctor);
    questions.add(new Map<String, Object>{ 'question' => question25 });

    Map<String, Object> question26 = new Map<String, Object>();
    question26.put('opt', 'opt');
    question26.put('Does the injured party have a history of Hypercoagulable?', 'No');
    questions.add(new Map<String, Object>{ 'question' => question26 });

    Map<String, Object> question27 = new Map<String, Object>();
    question27.put('opt', 'opt');
    question27.put(
      'Did the injured party use the PowerPort for “TPN” (Total parenteral nutrition)?',
      'No'
    );
    questions.add(new Map<String, Object>{ 'question' => question27 });

    Map<String, Object> question28 = new Map<String, Object>();
    question28.put('opt', 'opt');
    question28.put(
      'Did only a trained healthcare provider access the injured party’s PowerPort?',
      'Yes, accessed by a trained healthcare provider'
    );
    questions.add(new Map<String, Object>{ 'question' => question28 });

    Map<String, Object> question29 = new Map<String, Object>();
    question29.put('opt', 'opt');
    question29.put(
      'Did the injured party use the PowerPort for injecting drugs not prescribed to them?',
      'No'
    );
    questions.add(new Map<String, Object>{ 'question' => question29 });

    Map<String, Object> question30 = new Map<String, Object>();
    question30.put('opt', 'opt');
    question30.put(
      'Does PC have a copy of medical records in their possession and are they willing to provide them to the attorneys?',
      willingToProvideRecords
    );
    questions.add(new Map<String, Object>{ 'question' => question30 });

    // Add questions array to payload
    payloadMap.put('questions', questions);

    // Add other fields here
    String jsonPayload = JSON.serializePretty(payloadMap);

    System.debug('JSON Body: ' + jsonPayload);
    System.debug('JSON Questions Array: ' + questions.size());

    // Make the Api REQUEST to broughton API
    String apiEndpoint = 'https://marketingapi.broughtonpartners.com/services/apexrest/intakes';
    Map<String, String> headers = new Map<String, String>{ 'Content-Type' => 'application/json' };

    ApiCaller.ApiResponse response = ApiCaller.apiCall(apiEndpoint, 'POST', jsonPayload, headers);
    apiLogs.add(response.apiLog);

    System.debug(response);

    String apiSuccess;
    String apiResponseBody = response.responseBody;
    System.debug('API Response Body: ' + apiResponseBody);

    if (response == null) {
      if (apiLogs.size() > 0) {
        insert apiLogs;
      }
      return 'Error: Broughton API error. Record ID: ' + currentId;
    }

    if (apiResponseBody.contains('errorCode')) {
      if (apiLogs.size() > 0) {
        insert apiLogs;
      }
      return 'Error: Broughton API error. errorCode Receieved. Record ID: ' + currentId;
    }

    if (!apiResponseBody.contains('success')) {
      if (apiLogs.size() > 0) {
        insert apiLogs;
      }
      return 'Error: Broughton API error. success not received. Record ID: ' +
        currentId +
        ' ' +
        apiResponseBody;
    }

    JSONParser parser = JSON.createParser(apiResponseBody);
    while (parser.nextToken() != null) {
      if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) && (parser.getText() == 'success')) {
        parser.nextToken();
        apiSuccess = parser.getText();
      }
    }

    if (apiSuccess != 'true' || apiSuccess != 'True') {
      if (apiLogs.size() > 0) {
        insert apiLogs;
      }
      return 'Error: Broughton API error. Success is not True. COntact Record ID: ' +
        currentId +
        ' ' +
        apiResponseBody;
    } else {
      String intakeId;
      JSONParser parser1 = JSON.createParser(apiResponseBody);
      while (parser1.nextToken() != null) {
        if (
          (parser1.getCurrentToken() == JSONToken.FIELD_NAME) && (parser1.getText() == 'IntakeId')
        ) {
          parser1.nextToken();
          intakeId = parser1.getText();
        }
      }
      System.debug('Intake ID: ' + intakeId);

      currentClient.Salesforce_Response__c = intakeId;
      update currentClient;

      if (apiLogs.size() > 0) {
        insert apiLogs;
      }

      // Process response...
      return 'success';
    }
  }
}