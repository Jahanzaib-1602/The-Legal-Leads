public class LevinLawDepoApi {

    @invocableMethod(label='LEVIN_LAW_API' description='This method will return the Levin Law API response')
    public static void campaignLevinLawDepo(List<Id> clientIds) {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            campaignLevinLawDepoFuture(clientIds);
        }
    }

    @future(callout=true)
    public static void campaignLevinLawDepoFuture(List<Id> clientIds) {
        try{
            Id clientId = clientIds[0];
            String result = levinLawCampaignRelayDepo(clientId);
            System.debug('Result is : ' + result);
        }
        catch(Exception e){
            System.debug('Error in campaignLevinLawDepoFuture: ' + e.getMessage());
        }
    }

    public static String levinLawCampaignRelayDepo(Id currentId){
        list<Api_Log__c> apilogs = new list<Api_Log__c>();

        Client__c currentClient = [SELECT Name, Gender__c, Birth_Date__c, Age_at_Signup__c, Phone__c, Mobile__c, Email__c, Alternative_Contact_Email__c,
         Street__c, City__c, State__c, Zip_Code__c, Best_Contact_Time__c, Best_Contact_Method__c, Emergency_contact_name__c, Emergency_contact_phone__c,
         Emergency_contact_relationship__c, Calling_for_yourself_or_someone_else__c, Name_of_Claimant_if_calling_for_someone__c, Copy_of_court_docs_appointing_your_rep__c,
         Relationship_to_the_Deceased__c, Deceased__c, Deceased_State__c, Date_Deceased__c, Coached_or_incentivized__c, Understand_firm_will_verify_claim_dx__c, 
         Evidence_type_for_your_injury__c, Product_Type__c, Prescribing_Location_Name__c, Prescribing_Location_Address__c, Prescribing_Physician_Name__c, Initial_Exposure_Location__c,
         When_1st_exposed_used__c, When_last_exposed_used__c, Diagnosis__c, Age_at_Diagnosis__c, Date_Diagnosed_Injury_Date__c, Name_of_Medical_Provider_Doctor__c, Where_diagnosed_name__c, 
         Where_diagnosed_address__c, Where_diagnosed_phone__c, Type_of_treatment_received__c, Treatment_Date_s__c, Where_treated_name__c, Where_treated_address__c, Where_treated_phone__c,
         Qualifier_Recording__c, Notes__c    
         FROM Client__c WHERE Id = :currentId LIMIT 1];

        String fName, lName;
        Integer whiteSpaces = currentClient.Name.countMatches(' ');
        if(whiteSpaces==0){
            fName = null;
            lName = currentClient.Name;
            System.debug('LastName is : ' + lName);
        }
        else if(whiteSpaces>=1){
            List<String> fullName = currentClient.Name.split(' ');
            fName = fullName.get(0);
            System.debug('First Name is : ' + fName);
            lName = fullName.get(whiteSpaces);
            System.debug('Last Name is : ' + lName);
        }
        else{
            System.debug('Name In else');
        }

        // Required Fields
        String captorraId = '391924';
        String refGUID = '2E02A820-B5A2-EF11-B846-00155D843B1C';
        String typeGUID = '650E26F0-D371-EF11-B844-00155D843B1C';

         // Contact Info
        String gender = currentClient.Gender__c == Null ? 'N/A' : currentClient.Gender__c;
        String dob = currentClient.Birth_Date__c == Null ? 'N/A' : currentClient.Birth_Date__c;
        String ageAtSignup = String.valueOf(currentClient.Age_at_Signup__c) == Null ? 'N/A' : String.valueOf(currentClient.Age_at_Signup__c);
        String phone = currentClient.Phone__c == Null ? '0000000000' : currentClient.Phone__c;
        String mobile = currentClient.Mobile__c == Null ? '0000000000' : currentClient.Mobile__c;
        String email = currentClient.Email__c == Null ? 'noemail@gmail.com' : currentClient.Email__c;
        String altEmail = currentClient.Alternative_Contact_Email__c == Null ? 'altnoemail@gmail.com' : currentClient.Alternative_Contact_Email__c;
        String street = currentClient.Street__c == Null ? 'N/A' : currentClient.Street__c;
        String city = currentClient.City__c == Null ? 'N/A' : currentClient.City__c;
        String state = currentClient.State__c == Null ? 'N/A' : currentClient.State__c;
        String zipCode = currentClient.Zip_Code__c == Null ? 'N/A' : currentClient.Zip_Code__c;
        String bestContactTime = currentClient.Best_Contact_Time__c == Null ? 'N/A' : currentClient.Best_Contact_Time__c;
        String bestContactMethod = currentClient.Best_Contact_Method__c == Null ? 'N/A' : currentClient.Best_Contact_Method__c;
        String emergencyContactName = currentClient.Emergency_contact_name__c == Null ? 'N/A' : currentClient.Emergency_contact_name__c;
        String emergencyContactPhone = currentClient.Emergency_contact_phone__c == Null ? '0000000000' : currentClient.Emergency_contact_phone__c;
        String emergencyContactRelationship = currentClient.Emergency_contact_relationship__c == Null ? 'N/A' : currentClient.Emergency_contact_relationship__c;

        //Lead Information
        String callingForSomeone = currentClient.Calling_for_yourself_or_someone_else__c == Null ? 'N/A' : currentClient.Calling_for_yourself_or_someone_else__c;
        String nameOfClaimant = currentClient.Name_of_Claimant_if_calling_for_someone__c == Null ? 'N/A' : currentClient.Name_of_Claimant_if_calling_for_someone__c;
        String authorizationDocuments = currentClient.Copy_of_court_docs_appointing_your_rep__c == Null ? 'N/A' : currentClient.Copy_of_court_docs_appointing_your_rep__c;
        String relationshipToDeceased = currentClient.Relationship_to_the_Deceased__c == Null ? 'N/A' : currentClient.Relationship_to_the_Deceased__c;
        String injuredPartyDeceased = currentClient.Deceased__c == Null ? 'N/A' : currentClient.Deceased__c;
        String stateOfDeceased = currentClient.Deceased_State__c == Null ? 'N/A' : currentClient.Deceased_State__c;
        String dateOfDecease = currentClient.Date_Deceased__c == Null ? 'N/A' : currentClient.Date_Deceased__c;
        
        // Intake Information
        String coachOrIncentivized = currentClient.Coached_or_incentivized__c == Null ? 'N/A' : currentClient.Coached_or_incentivized__c;
        String firmWillVerifyClaim = currentClient.Understand_firm_will_verify_claim_dx__c == Null ? 'N/A' : currentClient.Understand_firm_will_verify_claim_dx__c;
        String evidence = currentClient.Evidence_type_for_your_injury__c == Null ? 'N/A' : currentClient.Evidence_type_for_your_injury__c;
        String productType = currentClient.Product_Type__c == Null ? 'N/A' : currentClient.Product_Type__c;
        String prescriptionLocationName = currentClient.Prescribing_Location_Name__c == Null ? 'N/A' : currentClient.Prescribing_Location_Name__c;
        String prescriptionLocationAddress = currentClient.Prescribing_Location_Address__c == Null ? 'N/A' : currentClient.Prescribing_Location_Address__c;
        String prescribingPhysicianName = currentClient.Prescribing_Physician_Name__c == Null ? 'N/A' : currentClient.Prescribing_Physician_Name__c;
        String initialExposureLocation = currentClient.Initial_Exposure_Location__c == Null ? 'N/A' : currentClient.Initial_Exposure_Location__c;
        String firstExposed = currentClient.When_1st_exposed_used__c == Null ? 'N/A' : currentClient.When_1st_exposed_used__c;
        String lastExposed = currentClient.When_last_exposed_used__c == Null ? 'N/A' : currentClient.When_last_exposed_used__c;
        String diagnosis = currentClient.Diagnosis__c == Null ? 'N/A' : currentClient.Diagnosis__c;
        String ageAtDiagnosis = String.valueOf(currentClient.Age_at_Diagnosis__c) == Null ? 'N/A' : String.valueOf(currentClient.Age_at_Diagnosis__c);
        String dateDiagnosed = currentClient.Date_Diagnosed_Injury_Date__c == Null ? 'N/A' : currentClient.Date_Diagnosed_Injury_Date__c;
        String nameOfMedProvider = currentClient.Name_of_Medical_Provider_Doctor__c == Null ? 'N/A' : currentClient.Name_of_Medical_Provider_Doctor__c;
        String placeOfDiagnosisName = currentClient.Where_diagnosed_name__c == Null ? 'N/A' : currentClient.Where_diagnosed_name__c;
        String placeOfDiagnosisAddress = currentClient.Where_diagnosed_address__c == Null ? 'N/A' : currentClient.Where_diagnosed_address__c;
        String placeOfDiagnosisPhone = currentClient.Where_diagnosed_phone__c == Null ? 'N/A' : currentClient.Where_diagnosed_phone__c;
        String typeOfTreatment = currentClient.Type_of_treatment_received__c == Null ? 'N/A' : currentClient.Type_of_treatment_received__c;
        String dateOfTreatment = currentClient.Treatment_Date_s__c == Null ? 'N/A' : currentClient.Treatment_Date_s__c;
        String placeOfTreatmentName = currentClient.Where_treated_name__c == Null ? 'N/A' : currentClient.Where_treated_name__c;
        String placeOfTreatmentAddress = currentClient.Where_treated_address__c == Null ? 'N/A' : currentClient.Where_treated_address__c;
        String placeOfTreatmentPhone = currentClient.Where_treated_phone__c == Null ? 'N/A' : currentClient.Where_treated_phone__c;
        String qualifierRecording = currentClient.Qualifier_Recording__c == Null ? 'N/A' : currentClient.Qualifier_Recording__c;

        // Notes
        String notes = currentClient.Notes__c == Null ? 'N/A' : currentClient.Notes__c;

        // Details
        Map<String, Object> detailsMap = new Map<String, Object>();
        detailsMap.put('CoachedOrIncentivized', coachOrIncentivized);
        detailsMap.put('FirmWillVerifyClaim', firmWillVerifyClaim);
        detailsMap.put('DocumentedEvidence', evidence);
        detailsMap.put('ProductType', productType);
        detailsMap.put('PrescriptionLocationName', prescriptionLocationName);
        detailsMap.put('PrescriptionLocationAddress', prescriptionLocationAddress);
        detailsMap.put('PrescribingPhysicianName', prescribingPhysicianName);
        detailsMap.put('InitialExposureLocation', initialExposureLocation);
        detailsMap.put('FirstExposed', firstExposed);
        detailsMap.put('LastExposed', lastExposed);
        detailsMap.put('Diagnosis', diagnosis);
        detailsMap.put('AgeAtDiagnosis', ageAtDiagnosis);
        detailsMap.put('DateDiagnosed', dateDiagnosed);
        detailsMap.put('MedicalProvider', nameOfMedProvider);
        detailsMap.put('PlaceOfDiagnosisName', placeOfDiagnosisName);
        detailsMap.put('PlaceOfDiagnosisAddress', placeOfDiagnosisAddress);
        detailsMap.put('PlaceOfDiagnosisPhone', placeOfDiagnosisPhone);
        detailsMap.put('TypeOfTreatment', typeOfTreatment);
        detailsMap.put('DateOfTreatment', dateOfTreatment);
        detailsMap.put('PlaceOfTreatmentName', placeOfTreatmentName);
        detailsMap.put('PlaceOfTreatmentAddress', placeOfTreatmentAddress);
        detailsMap.put('PlaceOfTreatmentPhone', placeOfTreatmentPhone);
        detailsMap.put('QualifierRecording', qualifierRecording);
        String detailsPayload = JSON.serialize(detailsMap);

        // Json Payload build
        Map<String, Object> payloadMap = new Map<String, Object>();
        payloadMap.put('CaptorraId', captorraId);
        payloadMap.put('First', fName);
        payloadMap.put('Last', lName);
        payloadMap.put('Referrer', refGUID);
        payloadMap.put('Primary', phone);
        payloadMap.put('Secondary', mobile);
        payloadMap.put('Email', email);
        payloadMap.put('Address', street);
        payloadMap.put('City', city);
        payloadMap.put('State', state);
        payloadMap.put('Zip', zipCode);
        payloadMap.put('County', 'N/A');
        payloadMap.put('BestTime', bestContactTime);
        payloadMap.put('Details', detailsPayload);
        payloadMap.put('Type', typeGUID);
        payloadMap.put('Keyword', 'Personal Injury Law');

        String jsonPayload = JSON.serialize(payloadMap);
        System.debug('Json Payload is : ' + jsonPayload);

        String endpoint = 'https://captorraapi.captorra.com/api/captorraapi/create';

        Map<String, String> headers = new Map<String, String>();
        headers.put('Content-Type', 'application/json');
        headers.put('Accept', 'application/json');

        try {
            ApiCaller.ApiResponse getApiCall = ApiCaller.apiCall(endpoint, 'POST', jsonPayload, headers);
            apilogs.add(getApiCall.apiLog);

            String response = getApiCall.responseBody;
            System.debug('Response is : ' + response);
    
            Map<String, Object> parsedResponse = (Map<String, Object>) JSON.deserializeUntyped(response);
    		System.debug(parsedResponse + '<<<<<<<<<VIEW HERE>>');
            // Access the values from the parsed response
            Boolean success = (Boolean) parsedResponse.get('success');
            String message = (String) parsedResponse.get('message');
            String leadId = (String) parsedResponse.get('IntakeId');
            String error = (String) parsedResponse.get('error');
    
            System.debug('Response success is : ' + success);
            System.debug('Response leadId is : ' + leadId);

            if(success == true){
                currentClient.Salesforce_Response__c = leadId;
                update currentClient;
            }
            else{
                currentClient.Salesforce_Response__c = 'Error - contact IT: ' + error;
                update currentClient;
            }
            insert apiLogs;
            return response;
        }
        catch(Exception e){
            currentClient.Salesforce_Response__c = 'Error - contact IT';
            update currentClient;
            insert apiLogs;
            System.debug('Error in campaignLevinLawDepo: ' + e.getMessage());
            return 'Error - contact IT';
        }
    }

    // Helper
    // This method will help handle the file part of the multipart form data request
    // public static ApiCaller.ApiResponse sendMultipartRequest(String endpoint, String jsonData, Map<String, Blob> files) {
    //     String boundary = '----WebKitFormBoundary' + Crypto.getRandomString(16);
    //     String lineBreak = '\r\n';
        
    //     // Ensure only 4 files are posted
    //     if (files.size() > 4) {
    //         throw new IllegalArgumentException('Cannot send more than 4 files.');
    //     }
        
    //     // Ensure that files are 4mb or less
    //     for (Blob fileBlob : files.values()) {
    //         if (fileBlob.size() > (4 * 1024 * 1024)) {
    //             throw new IllegalArgumentException('File size exceeds 4 MB.');
    //         }
    //     }

    //     // Build the multipart body
    //     Blob requestBody = buildMultipartBody(jsonData, files, boundary, lineBreak);

    //     // Set headers
    //     Map<String, String> headers = new Map<String, String>();
    //     headers.put('Content-Type', 'multipart/form-data; boundary=' + boundary);
    //     headers.put('Accept', 'application/json');

    //     // Make the API call using ApiCaller
    //     ApiCaller.ApiResponse apiResponse = ApiCaller.callApi(endpoint, 'POST', headers, requestBody);

    //     // Return the ApiResponse object for further processing (success or failure)
    //     return apiResponse;
    // }

    // private static Blob buildMultipartBody(String jsonData, Map<String, Blob> files, String boundary, String lineBreak) {
    //     String body = '';

    //     // Add JSON part
    //     body += '--' + boundary + lineBreak;
    //     body += 'Content-Disposition: form-data' + lineBreak;
    //     body += 'Content-Type: application/json' + lineBreak + lineBreak;
    //     body += jsonData + lineBreak;

    //     // Add file parts
    //     for (String fileName : files.keySet()) {
    //         body += '--' + boundary + lineBreak;
    //         body += 'Content-Disposition: form-data; name="files"; filename="' + fileName + '"' + lineBreak;
    //         body += 'Content-Type: application/octet-stream' + lineBreak + lineBreak;
    //         body += EncodingUtil.base64Encode(files.get(fileName)) + lineBreak; // Encode file content
    //     }

    //     // Add closing boundary
    //     body += '--' + boundary + '--' + lineBreak;

    //     return Blob.valueOf(body);
    // }

    // Map<String, Blob> files = new Map<String, Blob>();

    //  // Handle the HTTP POST request
    // try {
    //     ApiCaller.ApiResponse response = sendMultipartRequest(endpoint, jsonPayload, files);
    //     apiLogs.add(getApiCall.apiLog);
    //     String res = response.responseBody;
    //     System.debug('Response: ' + res);

    //     Map<String, Object> parsedResponse = (Map<String, Object>) JSON.deserializeUntyped(response);

    //     // Access the values from the parsed response
    //     Boolean success = (Boolean) parsedResponse.get('success');
    //     String message = (String) parsedResponse.get('message');
    //     String intakeId = (String) parsedResponse.get('id');
    //     String error = (String) parsedResponse.get('error');

    //     if(success == true) {
    //         System.debug('success : ' + success);
    //         System.debug('IntakeId : ' + intakeId);
    //     } else {
    //         System.debug('Error') // get specific error
    //     }

    //     return response;

    // } catch(Exception e) {
    //     System.debug('Error in levinLawCampaignRelayDepo: ' + e.getMessage());
    //     throw e;  // Rethrow exception if required
    // }

}