public class BroughtonCampaignPFAS {
    @InvocableMethod(Label='Broughton_Campaign_PFAS' description='This method will return the Broughton Campaign PFAS API response')
    public static void campaignBroughtonPFAS(List<Id> clientIds) {
        if(System.IsBatch() == false && System.isFuture() == false) {
            campaignBroughtonPFASFuture(clientIds);
        }
    }

    @future(callout=true)
    public static void campaignBroughtonPFASFuture(List<Id> clientIds) {
        try
        {
            Id currentId=clientIds[0];
            System.debug(currentId);
            String result = broughtonCampaignRelayPFAS(currentId);
            
            Client__c currentClient = [Select Salesforce_Response__c from Client__c where id=:currentId];
            
            List<String> email = new List<String>{Label.Broughton_Failure_Email};
                
            boolean queryFailure = true;
            String queryFailureReason = '';
            
            if(result==null)
            {
                System.debug('error bad response');
                queryFailure = true;
                queryFailureReason = 'Error: Bad Response.';
            }
            else if(result!='success')
            {
                if (result.contains('(verification')) {
                     System.debug(result);
                    queryFailure = true;
                    queryFailureReason = result + ', please notice IT';
                } else if (result.contains('(Missing')){
                    System.debug(result);
                    queryFailure = true;
                    queryFailureReason = result + ', please notice IT';
                }else {
                    System.debug('did not get success from Salesforce');
                    queryFailure = true;
                    queryFailureReason = 'Error: Missing Success Code.';
                }
            }
            else if(!result.contains('success'))
            {
                System.debug('some error from our function: broughtonCampaignRelayPFAS');
                queryFailure = true;
                queryFailureReason = 'Error: Call to Custom Function not sucess.';
            }
            else if(result=='success')
            {
                System.debug('successful function call');
                queryFailure = false;
                queryFailureReason = 'success.';
            }
            else
            {
                System.debug('unknown failure');
                queryFailure = true;
                queryFailureReason = 'Unknown Error.';
            }
            
            if(queryFailure)
            {
                string emailBody = 'BroughtonCampaignPFAS ' + '<br>Contact Record ID:' + currentId + '<br>' + queryFailureReason;
                string subject = 'BroughtonCampaignPFAS ' + '<br>' + currentId;
                Email_Logger.LogError(subject,emailBody,email);
                if (currentClient.Salesforce_Response__c == null) {
	                currentClient.Salesforce_Response__c = queryFailureReason ;
                }
                update currentClient;
            }
            else
            {
                System.debug('success - end');
            }
        }
        catch(exception e)
        {
            List<String> errorEmails=new List<String>();
            errorEmails.add('michael.b@thelegalleads.com');
            Email_Logger.LogError('Error in BroughtonCampaignPFAS - campaignPFASFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }

    public static String sanatizeValues(String value){
        if(value == null){
            value = '';
            return value;
        }
        if(value.contains('"')){
            value = value.replace('"', '\"');       
        }
        return value;
    }

    public static String broughtonCampaignRelayPFAS(Id currentId) {
        List<Api_Log__c> apiLogs = new List<Api_Log__c>();

        Client__c currentClient = [Select Name, Gender__c, Birth_Date__c, Mobile__c, Alternative_Contact_Email__c, Best_Contact_Time__c, Best_Contact_Method__c,
        Phone__c,Email__c,Street__c,City__c,State__c,Zip_Code__c,When_1st_exposed_used__c, Emergency_contact_name__c, Emergency_contact_phone__c,
        When_last_exposed_used__c, Emergency_contact_relationship__c, Calling_for_yourself_or_someone_else__c, Name_of_Claimant_if_calling_for_someone__c,
        Relationship_to_the_Deceased__c, Deceased__c, Deceased_State__c, Date_Deceased__c,
        Diagnosis__c, Date_Diagnosed_Injury_Date__c, Where_was_the_injured_party_exposed__c,
        Age_at_Diagnosis__c, Name_of_Medical_Provider_Doctor__c, Where_diagnosed_name__c, Where_diagnosed_address__c, Where_diagnosed_phone__c,
        Type_of_treatment_received__c, Treatment_Date_s__c, Where_treated_name__c, Where_treated_address__c, Where_treated_phone__c, Notes__c,
        Willing_to_provide_copy_of_med_records__c, When_did_you_know_causes_cancer__c, How_did_you_know_causes_cancer__c,Qualifier_Recording__c,
        Verification_ID__c, PLM_IP_Address__c, How_were_you_exposed__c, Time_between_first_exposure_and_dx_date__c, Drs_able_to_provide_treatment_options__c, Age_at_Signup__c, Type__c,
        How_long_was_IP_exposed__c, 
                                   //List_ID__c, 
                                   Received_Treatment__c
        from Client__c where id=:currentId];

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

        Datetime dateStr = Datetime.now();

        String token = 'bTE4sx8bkQzeYLUVEYBNiYWG'; // might change
        String firstname=fName==Null?'N/A':fName;
        String lastname=lName==Null?'N/A':lName;
        String phone=currentClient.Phone__c==Null?'0000000000':currentClient.Phone__c;
        String email=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
        String street=currentClient.Street__c==Null?'N/A':currentClient.Street__c;
        String city=currentClient.City__c==Null?'N/A':currentClient.City__c;
        String state=currentClient.State__c==Null?'LA':currentClient.State__c;
        String zip=currentClient.Zip_Code__c==Null?'N/A':currentClient.Zip_Code__c;

        String caseType = 'PFAS Contamination';
        String trustedFormURL = currentClient.Verification_ID__c;
        // if (trustedFormUrl == null) {
        //     currentClient.Salesforce_Response__c = 'No trusted form (verification 1)';
        //     return 'Error: No trusted form (verification 1)';
        // }
        String intakeSource = 'BP_LegalLeads_PFASContamination'; 
        String formSubmissionDateTime = string.valueOfGmt(dateStr);
        String campaignId = '';
        String IPaddress = currentClient.PLM_IP_Address__c == null ? '00.000.000' : currentClient.PLM_IP_Address__c;
        Boolean warmTransfer = true;

        // questions
        String gender = currentClient.Gender__c==Null?'N/A':currentClient.Gender__c;
        String birthDate = currentClient.Birth_Date__c==Null?'N/A':currentClient.Birth_Date__c;
        String bestContactTime1 = currentClient.Best_Contact_Time__c==Null?'N/A':currentClient.Best_Contact_Time__c;
        String bestContactMethod = currentClient.Best_Contact_Method__c==Null?'N/A':currentClient.Best_Contact_Method__c;
        String emergencyContactName=currentClient.Emergency_contact_name__c==Null?'N/A':sanatizeValues(currentClient.Emergency_contact_name__c);
        String emergencyContactPhone=currentClient.Emergency_contact_phone__c==Null?'N/A':currentClient.Emergency_contact_phone__c;
		String emergencyContactRelationship=currentClient.Emergency_contact_relationship__c==Null?'N/A':currentClient.Emergency_contact_relationship__c;
        String callingFor=currentClient.Calling_for_yourself_or_someone_else__c==Null?'N/A':currentClient.Calling_for_yourself_or_someone_else__c;
        String nameofClaimant=currentClient.Name_of_Claimant_if_calling_for_someone__c==Null?'N/A':currentClient.Name_of_Claimant_if_calling_for_someone__c;
        String relationship=currentClient.Relationship_to_the_Deceased__c==Null?'N/A':currentClient.Relationship_to_the_Deceased__c;
        String deceasedState = currentClient.Deceased_State__c==Null?'N/A':currentClient.Deceased_State__c;
        String dateDeceased=currentClient.Date_Deceased__c==Null?'N/A':currentClient.Date_Deceased__c;
        String firstExposed = currentClient.When_1st_exposed_used__c==Null?'N/A':sanatizeValues(currentClient.When_1st_exposed_used__c);
        String lastExposed = currentClient.When_last_exposed_used__c==Null?'N/A':sanatizeValues(currentClient.When_last_exposed_used__c);
        String typeOfCancer = currentClient.Diagnosis__c==Null?'N/A':currentClient.Diagnosis__c;
        String dateDiagnosed = currentClient.Date_Diagnosed_Injury_Date__c==Null?'N/A':currentClient.Date_Diagnosed_Injury_Date__c;
        String ageAtDiagnosis = (String.valueOf(currentClient.Age_at_Diagnosis__c)==Null)?'N/A':String.valueOf(currentClient.Age_at_Diagnosis__c);
        String physicianName = currentClient.Name_of_Medical_Provider_Doctor__c==Null?'N/A': sanatizeValues(currentClient.Name_of_Medical_Provider_Doctor__c);
        String whereDiagnosedName = currentClient.Where_diagnosed_name__c==Null?'N/A':currentClient.Where_diagnosed_name__c;
        String whereDiagnosedAddress = currentClient.Where_diagnosed_address__c==Null?'N/A':(currentClient.Where_diagnosed_address__c).escapeJava();
        String whereDiagnosedPhone = currentClient.Where_diagnosed_phone__c==Null?'N/A':currentClient.Where_diagnosed_phone__c;
        String treatmentDate = currentClient.Treatment_Date_s__c==Null?'N/A':currentClient.Treatment_Date_s__c; 
        String typeOfTreatment = currentClient.Type_of_treatment_received__c==Null?'N/A':currentClient.Type_of_treatment_received__c;
        String whereTreatedName = currentClient.Where_treated_name__c==Null?'N/A':currentClient.Where_treated_name__c;
        String whereTreatedAddress = currentClient.Where_treated_address__c==Null?'N/A':(currentClient.Where_treated_address__c).escapeJava();
        String whereTreatedPhone = currentClient.Where_treated_phone__c==Null?'N/A':currentClient.Where_treated_phone__c;
        String qualifierRecording = currentClient.Qualifier_Recording__c==Null?'N/A':currentClient.Qualifier_Recording__c;
        String notes = currentClient.Notes__c==Null?'N/A':sanatizeValues(currentClient.Notes__c);
        String Where_was_the_injured_party_exposed = currentClient.Where_was_the_injured_party_exposed__c==Null?'N/A': sanatizeValues(currentClient.Where_was_the_injured_party_exposed__c);
        String ageAtSignup =  (String.valueOf(currentClient.Age_at_Signup__c)==Null)?'N/A':String.valueOf(currentClient.Age_at_Signup__c);
        String howLongWasIPExposed = currentClient.How_long_was_IP_exposed__c==Null?'N/A':currentClient.How_long_was_IP_exposed__c;
        String receivedTreatment = currentClient.Received_Treatment__c==Null?'N/A':currentClient.Received_Treatment__c;
        String isInjuredPartyMinor = 'No';
        String whatIsYourRelationshipToTheMinor = 'None';
        String isInjuredPartIsDeceased = 'No';
        String areYouWithAnAttorney = 'No';
        String haveYouSignedWithAnAttorney = ' No, never signed';
        String dateOfDiagnosisAfterFirstExposed = 'Yes';
        String wasDiagnosedIn2000OrLater = '2000 or later';
        String doInjuredPartyKnowDocOrHospitalName = 'Yes';
        String doYouKnowHospitalInfo = 'Yes';


        // Json body
        Map<String, Object> jsonBody = new Map<String, Object>();
        jsonBody.put('token', token);
        jsonBody.put('firstName', firstname);
        jsonBody.put('lastName', lastname);
        jsonBody.put('phone', phone);
        jsonBody.put('email', email);
        jsonBody.put('street', street);
        jsonBody.put('city', city);
        jsonBody.put('state', state);
        jsonBody.put('zip', zip);
        jsonBody.put('caseType', caseType);
        jsonBody.put('formCertURL', trustedFormURL);
        jsonBody.put('intakeSource', intakeSource);
        jsonBody.put('formSubmissionDateTime', formSubmissionDateTime);
        jsonBody.put('campaignId', campaignId);
        jsonBody.put('ipAddress', IPaddress);
        jsonBody.put('warmTransfer', warmTransfer);

        // Create a list to hold all questions
        List<Object> questions = new List<Object>();

        // Question 1
        Map<String, Object> question1 = new Map<String, Object>();
        question1.put('opt', 'opt');
        question1.put('Are you already with an attorney?', 'No');
        questions.add(new Map<String, Object>{'question' => question1});

        Map<String, Object> question2 = new Map<String, Object>();
        question2.put('opt', 'rko');
        question2.put('Have you previously signed documents with an attorney for this claim?', 'No, never signed');
        questions.add(new Map<String, Object>{'question' => question2});

        Map<String, Object> question3 = new Map<String, Object>();
        question3.put('opt', 'opt');
        question3.put('Are you calling for yourself or on behalf of the injured party', callingFor);
        questions.add(new Map<String, Object>{'question' => question3});

        Map<String, Object> question4 = new Map<String, Object>();
        question4.put('opt', 'opt');
        question4.put('If calling for someone else, name of claimant', nameofClaimant);
        questions.add(new Map<String, Object>{'question' => question4});

        Map<String, Object> question5 = new Map<String, Object>();
        question5.put('opt', 'opt');
        question5.put('Is the injured party male or female?', gender);
        questions.add(new Map<String, Object>{'question' => question5});

        Map<String, Object> question6 = new Map<String, Object>();
        question6.put('opt', 'opt');
        question6.put('Is the injured party a minor?', 'No');
        questions.add(new Map<String, Object>{'question' => question6});

        Map<String, Object> question7 = new Map<String, Object>();
        question7.put('opt', 'opt');
        question7.put('What is your relationship to the minor?', 'None');
        questions.add(new Map<String, Object>{'question' => question7});

        Map<String, Object> question8 = new Map<String, Object>();
        question8.put('opt', 'opt');
        question8.put('Current age of the injured party', ageAtSignup);
        questions.add(new Map<String, Object>{'question' => question8});

        Map<String, Object> question9 = new Map<String, Object>();
        question9.put('opt', 'opt');
        question9.put('Is the injured party deceased?', 'No');
        questions.add(new Map<String, Object>{'question' => question9});

        Map<String, Object> question10 = new Map<String, Object>();
        question10.put('opt', 'opt');
        question10.put('Title of fiduciary', relationship);
        questions.add(new Map<String, Object>{'question' => question10});

        Map<String, Object> question11 = new Map<String, Object>();
        question11.put('opt', 'opt');
        question11.put('Date deceased', dateDeceased);
        questions.add(new Map<String, Object>{'question' => question11});

        Map<String, Object> question12 = new Map<String, Object>();
        question12.put('opt', 'opt');
        question12.put('State deceased', deceasedState);
        questions.add(new Map<String, Object>{'question' => question12});

        Map<String, Object> question13 = new Map<String, Object>();
        question13.put('opt', 'rko');
        question13.put('Diagnosis', typeOfCancer);
        questions.add(new Map<String, Object>{'question' => question13});

        Map<String, Object> question14 = new Map<String, Object>();
        question14.put('opt', 'opt');
        question14.put('Age at diagnosis', ageAtDiagnosis);
        questions.add(new Map<String, Object>{'question' => question14});

        Map<String, Object> question15 = new Map<String, Object>();
        question15.put('opt', 'opt');
        question15.put('When was the injured party diagnosed with this injury?', dateDiagnosed);
        questions.add(new Map<String, Object>{'question' => question15});

        Map<String, Object> question16 = new Map<String, Object>();
        question16.put('opt', 'opt');
        question16.put('Is the date of diagnosis after the injured party was first exposed to the contaminated water?', 'Yes');
        questions.add(new Map<String, Object>{'question' => question16});

        Map<String, Object> question17 = new Map<String, Object>();
        question17.put('opt', 'opt');
        question17.put('Was the injured party diagnosed in 2000 or later?', '2000 or later');
        questions.add(new Map<String, Object>{'question' => question17});

        Map<String, Object> question18 = new Map<String, Object>();
        question18.put('opt', 'opt');
        question18.put('For how long did the injured party drink the contaminated water in the matching zipcode(s)?', howLongWasIPExposed);
        questions.add(new Map<String, Object>{'question' => question18});

        Map<String, Object> question19 = new Map<String, Object>();
        question19.put('opt', 'opt');
        question19.put('Date first exposed', firstExposed);
        questions.add(new Map<String, Object>{'question' => question19});

        Map<String, Object> question20 = new Map<String, Object>();
        question20.put('opt', 'opt');
        question20.put('Date last exposed', lastExposed);
        questions.add(new Map<String, Object>{'question' => question20});

        Map<String, Object> question21 = new Map<String, Object>();
        question21.put('opt', 'opt');
        question21.put('Does the injured party know the name of the hospital and/or doctor\'s name', 'Yes');
        questions.add(new Map<String, Object>{'question' => question21});

        Map<String, Object> question22 = new Map<String, Object>();
        question22.put('opt', 'opt');
        question22.put('Injured party treating doctor name', physicianName);
        questions.add(new Map<String, Object>{'question' => question22});

        Map<String, Object> question23 = new Map<String, Object>();
        question23.put('opt', 'opt');
        question23.put('Do you know the hospital\'s information?', 'Yes');
        questions.add(new Map<String, Object>{'question' => question23});


        Map<String, Object> question24 = new Map<String, Object>();
        question24.put('opt', 'opt');
        question24.put('Where diagnosed name', whereDiagnosedName);
        questions.add(new Map<String, Object>{'question' => question24});

        Map<String, Object> question25 = new Map<String, Object>();
        question25.put('opt', 'opt');
        question25.put('Where diagnosed address', whereDiagnosedAddress);
        questions.add(new Map<String, Object>{'question' => question25});

        Map<String, Object> question26 = new Map<String, Object>();
        question26.put('opt', 'opt');
        question26.put('Where diagnosed phone number', whereDiagnosedPhone);
        questions.add(new Map<String, Object>{'question' => question26});

        Map<String, Object> question27 = new Map<String, Object>();
        question27.put('opt', 'opt');
        question27.put('Did injured party receive treatment?', whereDiagnosedPhone);
        questions.add(new Map<String, Object>{'question' => question27});

        Map<String, Object> question28 = new Map<String, Object>();
        question28.put('opt', 'opt');
        question28.put('Treatment type', typeOfTreatment);
        questions.add(new Map<String, Object>{'question' => question28});

        Map<String, Object> question29 = new Map<String, Object>();
        question29.put('opt', 'opt');
        question29.put('Treatment date', treatmentDate);
        questions.add(new Map<String, Object>{'question' => question29});

        Map<String, Object> question30 = new Map<String, Object>();
        question30.put('opt', 'opt');
        question30.put('Where treated name', whereTreatedName);
        questions.add(new Map<String, Object>{'question' => question30});

        Map<String, Object> question31 = new Map<String, Object>();
        question31.put('opt', 'opt');
        question31.put('Where treated address', whereTreatedAddress);
        questions.add(new Map<String, Object>{'question' => question31});

        Map<String, Object> question32 = new Map<String, Object>();
        question32.put('opt', 'opt');
        question32.put('Where treated phone number', whereTreatedPhone);
        questions.add(new Map<String, Object>{'question' => question32});

        Map<String, Object> question33 = new Map<String, Object>();
        question33.put('opt', 'opt');
        question33.put('Call recording link', qualifierRecording);
        questions.add(new Map<String, Object>{'question' => question33});

        Map<String, Object> question34 = new Map<String, Object>();
        question34.put('opt', 'opt');
        question34.put('Notes', notes);
        questions.add(new Map<String, Object>{'question' => question34});

        jsonBody.put('questions', questions);

        String jsonBodyString = JSON.serialize(jsonBody);
        System.debug('JSON Body: ' + jsonBodyString);

        String apiURL = Label.Broughton_ApiUrl;

        Map<String,String> pHeader = new Map<String,String>();
        
        pHeader.put('content-type','application/json');
        
        String docBody = jsonBodyString;
        ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(apiURL,'POST',docBody,pHeader);
        apiLogs.add(getApiCall.apiLog);
        
        System.debug(getApiCall);
        
        String apiSuccess;
        String apiResponseBody = getApiCall.responseBody;
        System.debug('APIResponse Body:' + apiResponseBody);
        
        if(getApiCall==null)
        {
            if(apiLogs.size()>0)
            {
                insert apiLogs;
            }
            return 'Error: Broughton API Error. Unknown Error. Contact Record ID: ' + currentId;
        }
        if(apiResponseBody.contains('errorCode'))
        {
            if(apiLogs.size()>0)
            {
                insert apiLogs;
            }
            return 'Error: Broughton API Error. errorCode Received. Contact Record ID: ' + currentId + ' ' + apiResponseBody;
        }
        if(!apiResponseBody.contains('success'))
        {
            if(apiLogs.size()>0)
            {
                insert apiLogs;
            }
            return 'Error: Broughton API Error. \"success\" value not Received. Contact Record ID: ' + currentId + ' ' + apiResponseBody;
        }
        
        JSONParser parser = JSON.createParser(apiResponseBody);
        while (parser.nextToken() != null) {
            if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) && 
                (parser.getText() == 'success')) {
                    parser.nextToken();
                    apiSuccess = parser.gettext();
                }
        }
        if(apiSuccess!='true' || apiSuccess!='True')
        {
            if(apiLogs.size()>0)
            {
                insert apiLogs;
            }
            return 'Error: Broughton API Error. \"success\" value is not true. Contact Record ID: ' + currentId + ' ' + apiResponseBody;
        }
        else
        {
            String intakeId;
            JSONParser parser1 = JSON.createParser(apiResponseBody);
            while (parser1.nextToken() != null) {
                if ((parser1.getCurrentToken() == JSONToken.FIELD_NAME) && 
                    (parser1.getText() == 'IntakeId')) {
                        parser1.nextToken();
                        intakeId = parser1.gettext();
                    }
            }
            
            System.debug('Intake Id : ' + intakeId);
            
            currentClient.Salesforce_Response__c = intakeId;
            update currentClient;
            
            if(apiLogs.size()>0)
            {
                insert apiLogs;
            }
            return 'success';
        }
    }
}