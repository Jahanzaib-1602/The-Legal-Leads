public class BroughtonCampaignSemaglutide {

    @invocableMethod(label='Campaign_Semaglutide')
    public static void campaignSemaglutide(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            campaignSemaglutideFuture(clientId);
        }
    }
    
    @Future(callout=true)
    public static void campaignSemaglutideFuture(List<Id> clientId)
    {
        try
        {
            Id currentId=clientId[0];
            System.debug(currentId);
            String result = broughtonCampaignRelaySemaglutide(currentId);
            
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
                System.debug('some error from our function: broughtonCampaignRelayTalcum');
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
                string emailBody = 'BroughtonCampaignRoundUp ' + '<br>Contact Record ID:' + currentId + '<br>' + queryFailureReason;
                string subject = 'BroughtonCampaignRoundUp ' + '<br>' + currentId;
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
            Email_Logger.LogError('Error in BroughtonCampaignRoundUp - campaignRoundUpFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }
    
    public static String broughtonCampaignRelaySemaglutide(Id currentId)
    {
        // Existing_Legal_Counsel field is missing
        
        list<Api_Log__c> apiLogs=new List<Api_Log__c>();
        
        Client__c currentClient = [Select Name, Gender__c, Birth_Date__c, Mobile__c, Alternative_Contact_Email__c, Best_Contact_Time__c, Best_Contact_Method__c,
                                   Phone__c,Email__c,Street__c,City__c,State__c,Zip_Code__c,When_1st_exposed_used__c, Emergency_contact_name__c, Emergency_contact_phone__c,
                                   When_last_exposed_used__c, Emergency_contact_relationship__c, Calling_for_yourself_or_someone_else__c, Name_of_Claimant_if_calling_for_someone__c,
                                   Copy_of_court_docs_appointing_your_rep__c, Relationship_to_the_Deceased__c, Deceased__c, Deceased_State__c, Date_Deceased__c,Product_Type__c,
                                   Diagnosis__c, How_Long_Did_IP_Experience_Injury__c, Medical_Treatment__c, Medication_End_Date__c, Date_Diagnosed_Injury_Date__c,
                                   Age_at_Diagnosis__c, Name_of_Medical_Provider_Doctor__c, Where_diagnosed_name__c, Where_diagnosed_address__c, Where_diagnosed_phone__c,
                                   Type_of_treatment_received__c, Treatment_Date_s__c, Where_treated_name__c, Where_treated_address__c, Where_treated_phone__c, Notes__c,
                                   Willing_to_provide_copy_of_med_records__c, When_did_you_know_causes_cancer__c, How_did_you_know_causes_cancer__c,Qualifier_Recording__c,
                                   Verification_ID__c, PLM_IP_Address__c,Coached_or_incentivized__c, Understand_firm_will_verify_claim_dx__c, Evidence_type_for_your_injury__c,
                                   Prescription_for_Device__c, Is_IP_still_using_product__c, 
                                   //List_ID__c, 
                                   Prescribing_Location_Address__c, Prescribing_Physician_Name__c, When_was_IP_diagnosed__c
                                   from Client__c where id=:currentId];
        
        String lName,fName;
        Integer whiteSpaces = currentClient.Name.countMatches(' ');
        if(whiteSpaces==0)
        {
            fName = null;
            lName = currentClient.Name;
            System.debug('LastName is : ' + lName);
        }
        else if(whiteSpaces>=1)
        {
            List<String> fullName = currentClient.Name.split(' ');
            fName = fullName.get(0);
            System.debug('First Name is : ' + fName);
            lName = fullName.get(whiteSpaces);
            System.debug('Last Name is : ' + lName);
        }else
        {
            System.debug('Name In else');
        }
        
        Datetime dateStr = Datetime.now();
        
        // Firm Specific Info
        String token = Label.Broughton_Token;
        String firstname=fName==Null?'N/A':fName;
        String lastname=lName==Null?'N/A':lName;
        String phone=currentClient.Phone__c==Null?'0000000000':currentClient.Phone__c;
        String email=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
        String street=currentClient.Street__c==Null?'N/A':currentClient.Street__c;
        String city=currentClient.City__c==Null?'N/A':currentClient.City__c;
        String state=currentClient.State__c==Null?'LA':currentClient.State__c;
        String zip=currentClient.Zip_Code__c==Null?'N/A':currentClient.Zip_Code__c;
        
        
        String caseType = 'Semaglutide';
        String trustedFormURL = currentClient.Verification_ID__c;
        // if (trustedFormUrl == null) {
        //     currentClient.Salesforce_Response__c = 'No trusted form (verification 1)';
        //     return 'Error: No trusted form (verification 1)';
        // }
        String intakeSource = 'BP_LegalLeads_Semaglutide';
        String formSubmissionDateTime = string.valueOfGmt(dateStr);
        String campaignId = '';
        String IPaddress = currentClient.PLM_IP_Address__c == null ? '00.000.000' : currentClient.PLM_IP_Address__c;
        Boolean warmTransfer = true;
        
        
		// Questions:
		String gender = currentClient.Gender__c==Null?'N/A':currentClient.Gender__c;
       	String birthDate=currentClient.Birth_Date__c==Null?'MM/DD/YYYY':currentClient.Birth_Date__c;
        String mobile = currentClient.Mobile__c==Null?'0000000000':currentClient.Mobile__c;
        String alternativeEmail=currentClient.Alternative_Contact_Email__c==Null?'':currentClient.Alternative_Contact_Email__c;
        String bestContactTime1 = currentClient.Best_Contact_Time__c==Null?'N/A':currentClient.Best_Contact_Time__c;
        String bestContactMethod = currentClient.Best_Contact_Method__c==Null?'N/A':currentClient.Best_Contact_Method__c;
        String emergencyContactName=currentClient.Emergency_contact_name__c==Null?'N/A':currentClient.Emergency_contact_name__c;
		String emergencyContactPhone=currentClient.Emergency_contact_phone__c==Null?'N/A':currentClient.Emergency_contact_phone__c;        
		String emergencyContactRelationship=currentClient.Emergency_contact_relationship__c==Null?'N/A':currentClient.Emergency_contact_relationship__c;
        String callingFor=currentClient.Calling_for_yourself_or_someone_else__c==Null?'N/A':currentClient.Calling_for_yourself_or_someone_else__c;
        String nameofClaimant=currentClient.Name_of_Claimant_if_calling_for_someone__c==Null?'N/A':currentClient.Name_of_Claimant_if_calling_for_someone__c;
        String copyOfCourtDocs = currentClient.Copy_of_court_docs_appointing_your_rep__c==Null?'N/A':currentClient.Copy_of_court_docs_appointing_your_rep__c;
        String relationship=currentClient.Relationship_to_the_Deceased__c==Null?'N/A':currentClient.Relationship_to_the_Deceased__c;
        String deceased=currentClient.Deceased__c==Null?'N/A':currentClient.Deceased__c;
        String deceasedState = currentClient.Deceased_State__c==Null?'N/A':currentClient.Deceased_State__c;
        String dateDeceased=currentClient.Date_Deceased__c==Null?'N/A':currentClient.Date_Deceased__c;
        String typeofProductUsed = currentClient.Product_Type__c==Null?'N/A':currentClient.Product_Type__c;
        String firstExposed = currentClient.When_1st_exposed_used__c==Null?'N/A':currentClient.When_1st_exposed_used__c;
        String lastExposed = currentClient.When_last_exposed_used__c==Null?'N/A':currentClient.When_last_exposed_used__c;
        String typeOfCancer = currentClient.Diagnosis__c==Null?'N/A':currentClient.Diagnosis__c;
       	String howLongDidIPExperienceInjury = currentClient.How_Long_Did_IP_Experience_Injury__c==Null?'N/A':currentClient.How_Long_Did_IP_Experience_Injury__c;
        String medicalTreament = currentClient.Medical_Treatment__c==Null?'N/A':currentClient.Medical_Treatment__c;
        String medicationEndDate = currentClient.Medication_End_Date__c==Null?'N/A':currentClient.Medication_End_Date__c;
        String dateDiagnosed = currentClient.Date_Diagnosed_Injury_Date__c==Null?'N/A':currentClient.Date_Diagnosed_Injury_Date__c;
        String ageAtDiagnosis = (String.valueOf(currentClient.Age_at_Diagnosis__c)==Null)?'N/A':String.valueOf(currentClient.Age_at_Diagnosis__c);
        String physicianName = currentClient.Name_of_Medical_Provider_Doctor__c==Null?'N/A':currentClient.Name_of_Medical_Provider_Doctor__c;
        String whereDiagnosedName = currentClient.Where_diagnosed_name__c==Null?'N/A':currentClient.Where_diagnosed_name__c;
        String whereDiagnosedAddress = currentClient.Where_diagnosed_address__c==Null?'N/A':(currentClient.Where_diagnosed_address__c).escapeJava();
        String whereDiagnosedPhone = currentClient.Where_diagnosed_phone__c==Null?'N/A':currentClient.Where_diagnosed_phone__c;
        String treatmentDate = currentClient.Treatment_Date_s__c==Null?'N/A':currentClient.Treatment_Date_s__c; 
        String typeOfTreatment = currentClient.Type_of_treatment_received__c==Null?'N/A':currentClient.Type_of_treatment_received__c;
        String whereTreatedName = currentClient.Where_treated_name__c==Null?'N/A':currentClient.Where_treated_name__c;
        String whereTreatedAddress = currentClient.Where_treated_address__c==Null?'N/A':(currentClient.Where_treated_address__c).escapeJava();
        String whereTreatedPhone = currentClient.Where_treated_phone__c==Null?'N/A':currentClient.Where_treated_phone__c;
        String provideMedRecords = currentClient.Willing_to_provide_copy_of_med_records__c==Null?'N/A':currentClient.Willing_to_provide_copy_of_med_records__c;
        String whenDidYouKnowCausesCancer = currentClient.When_did_you_know_causes_cancer__c==Null?'N/A':currentClient.When_did_you_know_causes_cancer__c;
        String howDidyouKnowCausesCancer = currentClient.How_did_you_know_causes_cancer__c==Null?'N/A':currentClient.How_did_you_know_causes_cancer__c;
        String qualifierRecording = currentClient.Qualifier_Recording__c==Null?'N/A':currentClient.Qualifier_Recording__c;
        String notes = currentClient.Notes__c==Null?'N/A':currentClient.Notes__c;
        String coachedOrIncentivized = currentClient.Coached_or_incentivized__c==Null?'N/A':currentClient.Coached_or_incentivized__c;
        String understandFirmVerifyClaim = currentClient.Understand_firm_will_verify_claim_dx__c==Null?'N/A':currentClient.Understand_firm_will_verify_claim_dx__c;
        String evidenceTypeForInjury = currentClient.Evidence_type_for_your_injury__c==Null?'N/A':currentClient.Evidence_type_for_your_injury__c;
        String prescriptionForDevice = currentClient.Prescription_for_Device__c==Null?'N/A':currentClient.Prescription_for_Device__c;
        String isIPStillUsingProduct = currentClient.Is_IP_still_using_product__c==Null?'N/A':currentClient.Is_IP_still_using_product__c;
        String prescribingLocationAddress = currentClient.Prescribing_Location_Address__c==Null?'N/A':currentClient.Prescribing_Location_Address__c;
        String prescribingPhysicianName = currentClient.Prescribing_Physician_Name__c==Null?'N/A':currentClient.Prescribing_Physician_Name__c;
        String whenWasIPDiagnosed = currentClient.When_was_IP_diagnosed__c==Null?'N/A':currentClient.When_was_IP_diagnosed__c;
        
        // DocBody
        String docBody = '{"token":"'+token+'","firstName":"'+firstname+'","lastName":"'+lastname+'","phone":"'+phone+
            '","email":"'+email+'","street":"'+street+'","city":"'+city+'","state":"'+state+'","zip":"'+zip+
            '","caseType":"'+caseType+ '", "formCertURL":"' +trustedFormURL+'","intakeSource":"' + intakeSource + '","formSubmissionDateTime":"'+formSubmissionDateTime+
            '","campaignId":"'+campaignId+'","ipAddress":"' + IPaddress+'","warmTransfer":'+warmTransfer+
            ',"questions":[{"question":{"opt":"opt","Gender":"'+ gender +
            '"}},{"question":{"opt":"opt","Injured party\'s date of birth":"'+ birthDate +
            '"}},{"question":{"opt":"opt","Alternative phone":"'+ mobile +              
            '"}},{"question":{"opt":"opt","Alternative email":"'+ alternativeEmail +              
            '"}},{"question":{"opt":"opt","What is the best time for your attorney to call you?":"'+ bestContactTime1 +
            '"}},{"question":{"opt":"opt","What is the best method for your attorney to contact you?":"' + bestContactMethod +    
            '"}},{"question":{"opt":"opt","Emergency contact name":"'+ emergencyContactName +
            '"}},{"question":{"opt":"opt","Emergency contact phone":"'+ emergencyContactPhone +
            '"}},{"question":{"opt":"opt","Emergency contact relationship":"'+ emergencyContactRelationship +
            '"}},{"question":{"opt":"opt","What is the PC’s current marital status":"'+ 'Pc not comfortable sharing' +
            '"}},{"question":{"opt":"opt","Are you calling for yourself or on behalf of your loved one?":"'+ callingFor +   
            '"}},{"question":{"opt":"opt","Name of the claimant (if calling for someone else)":"'+ nameofClaimant +
            '"}},{"question":{"opt":"opt","Do you have documented authority to speak on behalf of the injured party?":"'+ copyOfCourtDocs  +
            '"}},{"question":{"opt":"opt","Relationship to injured party":"'+ relationship  +
            '"}},{"question":{"opt":"opt","Injured party is deceased":"'+ deceased  +          
			'"}},{"question":{"opt":"opt","State deceased":"'+ deceasedState  + 
			'"}},{"question":{"opt":"opt","Date deceased":"'+ dateDeceased  +
            '"}},{"question":{"opt":"rko","Has the wrongful death discovery rule expired?":"'+ 'No' +
            '"}},{"question":{"opt":"rko","Has the SOL expired or is within 90 days of expiring?":"' + 'No, SOL has not expired and is not within 90 days of expiring'+
            '"}},{"question":{"opt":"opt","Injured party is a minor":"' + 'No' +
            '"}},{"question":{"opt":"opt","What is your relationship to the minor:":"' + 'None' +
            '"}},{"question":{"opt":"rko","Have you previously signed documents with an attorney for this claim":"' + 'No, never signed' +
            '"}},{"question":{"opt":"rko","Have you or a loved one used any of the following weight loss medications?":"' + typeofProductUsed  +
            '"}},{"question":{"opt":"opt","Approximately, what date did the injured party first use the product?":"' + firstExposed  +
			'"}},{"question":{"opt":"opt","Approximately, what date did the injured party last use the product?":"' + lastExposed +
			'"}},{"question":{"opt":"rko","What injuries did the injured party suffer after using the medication?":"' + typeOfCancer  +
            '"}},{"question":{"opt":"rko","How long was the persistent vomiting":"' + howLongDidIPExperienceInjury  +
            '"}},{"question":{"opt":"opt","Did the injured party’s injury require medical treatment?":"' + medicalTreament  +
            '"}},{"question":{"opt":"rko","When did the injured party stop taking the medication?":"' + medicationEndDate  +
            '"}},{"question":{"opt":"opt","Date of diagnosis":"' + dateDiagnosed  +
            '"}},{"question":{"opt":"opt","Age at signup":"' + ageAtDiagnosis  +
			'"}},{"question":{"opt":"opt","Injured party physician name":"' + physicianName  +
			'"}},{"question":{"opt":"opt","Where diagnosed name":"' + whereDiagnosedName  +			
            '"}},{"question":{"opt":"opt","Where diagnosed address":"' + whereDiagnosedAddress  +
            '"}},{"question":{"opt":"opt","Where diagnosed phone":"' + whereDiagnosedPhone  +
            '"}},{"question":{"opt":"rko","Did the injured party have any of the following surgeries before using the medication":"' + 'No Surgery'  +
            '"}},{"question":{"opt":"rko","Type of treatment received":"' + typeOfTreatment  +
            '"}},{"question":{"opt":"opt","Treatment date":"' + treatmentDate  +
            '"}},{"question":{"opt":"opt","Where treated name":"' + whereTreatedName  +
            '"}},{"question":{"opt":"opt","Where treated address":"' + whereTreatedAddress  +
             '"}},{"question":{"opt":"opt","Where treated phone":"' + whereTreatedPhone  +
             '"}},{"question":{"opt":"opt","Does PC have a copy of the medical records in their possession and are they willing to provide them to the attorneys?":"' + provideMedRecords  +
             '"}},{"question":{"opt":"opt","When did you find out that your exposure to the product caused your injury?":"' + whenDidYouKnowCausesCancer   +
             '"}},{"question":{"opt":"opt","How did you make that connection (TV ad, web story, word of mouth, etc.)?":"' + howDidyouKnowCausesCancer   +
             '"}},{"question":{"opt":"opt","Call recording link":"' + qualifierRecording   +
            '"}},{"question":{"opt":"opt","Notes":"' + notes +
            '"}},{"question":{"opt":"opt","Coached or incentivized":"' + coachedOrIncentivized +
            '"}},{"question":{"opt":"opt","Do you understand that the firm will verify your claim and diagnosis?":"' + understandFirmVerifyClaim +
            '"}},{"question":{"opt":"opt","What type of evidence do you have to confirm your injury?":"' + evidenceTypeForInjury +
            '"}},{"question":{"opt":"opt","Was the injured party prescribed the medication?":"' + prescriptionForDevice +
            '"}},{"question":{"opt":"opt","Is the injured party still taking the medication?":"' + isIPStillUsingProduct +
            '"}},{"question":{"opt":"opt","Where was  the injured party prescribed the medication?":"' + prescribingLocationAddress +
            '"}},{"question":{"opt":"opt","Name of physician who prescribed you the medication?":"' + prescribingPhysicianName +
            '"}},{"question":{"opt":"opt","How long after the first/last dose did the injured party suffer from the injury?":"' + whenWasIPDiagnosed +
            '"}}]}';
        
        
        System.debug('DocBody: '+ docBody);

        //String apiURL = 'https://ping.expressmarketinginc.com/echo/'; // Internal Echo endpoint used to test JSON response before sending to Firm        
        String apiURL = Label.Broughton_ApiUrl;

        
        Map<String,String> pHeader = new Map<String,String>();
        
        pHeader.put('content-type','application/json');
        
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