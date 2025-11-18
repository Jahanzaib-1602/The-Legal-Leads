public class BroughtonCampaignDepoBirthControl {
	 @invocableMethod(label='Campaign_DepoBirthControl')

    public static void campaignDepoBirthControl(List<Id> clientId)
    {
        if (System.IsBatch() == false && System.isFuture() == false)
        {   
            campaignDepoBirthControlFuture(clientId);
        }
    }

    @Future(callout=true)
    public static void campaignDepoBirthControlFuture(List<Id> clientId)
    {
        try 
        {	
            System.debug('Here in campaign depo bith control future');
            Id currentId = clientId[0];
            System.debug(currentId);
            String result = broughtonCampaignRelayDepoBirthControl(currentId);
            System.debug('Result is' + result);
            Client__c currentClient = [Select Salesforce_Response__c from Client__c where id=:currentId];

            List<String> email = new List<String>{Label.Broughton_Failure_Email};
            boolean queryFailure = true;
            String queryFailureReason = '';

            if (result == null)
            {
                System.debug('error bad resposne');
                queryFailure = true;
                queryFailureReason = 'Error: Bad Response';
            }
            else if(result != 'success')
            {
                if (result.contains('(verification') || result.contains('No timestamp') || result.contains('No IP address')) {
                    System.debug(result);
                    queryFailure = true;
                    queryFailureReason = result + ', please notice IT';
                } else {
                    System.debug('did not get success from Salesforce');
                    queryFailure = true;
                    queryFailureReason = 'Error: Missing Success Code.';
                }
            }
            else if(!result.contains('success'))
            {
                System.debug('Some error from our function: broughtonCampaignRelayDepoBirthControl');
                queryFailure = true;
                queryFailureReason = 'Error: Call to Custom Function not sucess.';
            }
            else if(result=='success')
            {
                System.debug('Successful function call');
                queryFailure = false;
                queryFailureReason = 'success.';
            }
            else
            {
                System.debug('unknown failure');
                queryFailure = true;
                queryFailureReason = 'Unknown Error.';
            }
            // handling failure 
            if(queryFailure)
            {
                string emailBody = 'BroughtonCampaignDepoBirthControl ' + '<br>Contact Record ID:' + currentId + '<br>' + queryFailureReason;
                string subject = 'BroughtonCampaignNew ' + '<br>' + currentId;
                Email_Logger.LogError(subject,emailBody,email);
                if (currentClient.Salesforce_Response__c == null) {
	                currentClient.Salesforce_Response__c = queryFailureReason ;
                }
                update currentClient;
            }
            else
            {
               System.debug('Success - end');
            }
        }
        catch(exception e)
        {
            List<String> errorEmails=new List<String>();
            errorEmails.add('michael.b@thelegalleads.com');
            errorEmails.add('ronald.n@thelegalleads.com');
            Email_Logger.LogError('Error in BroughtonCampaignDepoBirthControl - campaignDepoBirthControlFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }   
    }
    public static String  broughtonCampaignRelayDepoBirthControl(Id currentId)
    {
        System.debug('In broughtonCampaignRelayDepoBirthControl function');
        list<Api_Log__c> apiLogs=new List<Api_Log__c>();
        // modify the required SOQL once you receive your requirement 
        Client__c currentClient = [Select Name, Gender__c, Birth_Date__c, Phone__c, Mobile__c, Email__c, Alternative_Contact_Email__c, Street__c, City__c, State__c, 
        Zip_Code__c, Best_Contact_Time__c, Best_Contact_Method__c, Emergency_contact_name__c, Emergency_contact_phone__c, Emergency_contact_relationship__c, Calling_for_yourself_or_someone_else__c, 
        Name_of_Claimant_if_calling_for_someone__c, Copy_of_court_docs_appointing_your_rep__c, Relationship_to_the_Deceased__c, Deceased__c, Deceased_State__c, Date_Deceased__c, Coached_or_incentivized__c,
        Understand_firm_will_verify_claim_dx__c, Evidence_type_for_your_injury__c, Product_Type__c, Prescribing_Location_Name__c, Prescribing_Location_Address__c,
        Prescribing_Physician_Name__c, Initial_Exposure_Location__c, When_1st_exposed_used__c, When_last_exposed_used__c, Diagnosis__c, Date_Diagnosed_Injury_Date__c, 
        Age_at_Diagnosis__c, Name_of_Medical_Provider_Doctor__c, Where_diagnosed_name__c, Where_diagnosed_address__c, Where_diagnosed_phone__c, Type_of_treatment_received__c, Treatment_Date_s__c,
        Where_treated_name__c, Where_treated_address__c, Where_treated_phone__c, 
                                   //List_ID__c, 
                                   Qualifier_Recording__c, Verification_ID__c, PLM_IP_Address__c, Verification_ID_2__c, Relationship_to_that_person__c, Notes__c from Client__c where id=:currentId];
        String lName, fName;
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
            System.debug('In else');
        }

        Datetime dateStr = Datetime.now();
        
        // Firm specific details
        String token = Label.Broughton_Token;
        // change this once you receive your new campaign name
        String caseType = 'Depo Birth Control';
        // intake source
        String intakeSource = 'BP_LegalLeads_DepoBirthControl';
        String formSubmissionDateTime = string.valueOfGmt(dateStr);
        String campaignId = '';
        Boolean warmTransfer = true;

        // Lead Contact Info
        String firstname=fName==Null?'N/A':fName;
        String lastname=lName==Null?'N/A':lName;
        String birthDate = currentClient.Birth_Date__c == Null?'N/A':currentClient.Birth_Date__c;
        String phone=currentClient.Phone__c==Null?'8888888888':currentClient.Phone__c;
        String mobile=currentClient.Mobile__c==Null?'8888888888':currentClient.Mobile__c;
        String email=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
        String alternativeContactEmail = currentClient.Alternative_Contact_Email__c==Null?'noemail@noemail.com':currentClient.Alternative_Contact_Email__c;
        String street=currentClient.Street__c==Null?'NA':currentClient.Street__c;
        String city=currentClient.City__c==Null?'N/A':currentClient.City__c;
        String state=currentClient.State__c==Null?'LA':currentClient.State__c;
        String zip=currentClient.Zip_Code__c==Null?'N/A':currentClient.Zip_Code__c;
        String bestContactTime = currentClient.Best_Contact_Time__c == Null?'N/A':currentClient.Best_Contact_Time__c;
        String bestContactMethod = currentClient.Best_Contact_Method__c == Null?'N/A':currentClient.Best_Contact_Method__c;

        // Lead Additional Info
        String gender = currentClient.Gender__c == Null?'N/A':currentClient.Gender__c;
        String dateDeceased = currentClient.Date_Deceased__c == Null?'N/A':currentClient.Date_Deceased__c;
        String stateDeceased = currentClient.Deceased_State__c == Null?'N/A':currentClient.Deceased_State__c;
        String callingForYourselfOrSomeone = currentClient.Calling_for_yourself_or_someone_else__c == Null?'N/A':currentClient.Calling_for_yourself_or_someone_else__c;
        String nameOfClaimantIfCallingForSomeone = currentClient.Name_of_Claimant_if_calling_for_someone__c == Null?'N/A':currentClient.Name_of_Claimant_if_calling_for_someone__c;
        String relationshipToThatPerson = currentClient.Relationship_to_that_person__c == Null?'N/A':currentClient.Relationship_to_that_person__c;
        String deceased = currentClient.Deceased__c == Null?'N/A':currentClient.Deceased__c;


        // Emergency Contact Info
        String emergencyName = currentClient.Emergency_contact_name__c == Null? 'N/A':currentClient.Emergency_contact_name__c;
        String emergencyPhone = currentClient.Emergency_contact_phone__c == Null?'N/A':currentClient.Emergency_contact_phone__c;
        String emergencyContactRelationship = currentClient.Emergency_contact_relationship__c == Null?'N/A':currentClient.Emergency_contact_relationship__c;
        
        // Intake Specific Info
        String when1stExposed = currentClient.When_1st_exposed_used__c==Null?'N/A':currentClient.When_1st_exposed_used__c;        
        String whenlastExposed = currentClient.When_last_exposed_used__c==Null?'N/A':currentClient.When_last_exposed_used__c;        
        String typeOfProductUsed = currentClient.Product_Type__c==Null?'N/A':currentClient.Product_Type__c;
        String copyOfCourtDocsAppointingYourRep = currentClient.Copy_of_court_docs_appointing_your_rep__c==Null?'N/A':currentClient.Copy_of_court_docs_appointing_your_rep__c;
        String coachedOrIncentivized = currentClient.Coached_or_incentivized__c==Null?'N/A':currentClient.Coached_or_incentivized__c;
        String understandFirmWillVerifyClaimDx = currentClient.Understand_firm_will_verify_claim_dx__c==Null?'N/A':currentClient.Understand_firm_will_verify_claim_dx__c;
        String evidenceTypeForYourInjury = currentClient.Evidence_type_for_your_injury__c==Null?'N/A':currentClient.Evidence_type_for_your_injury__c;                             
        String whereDiagnosedName = currentClient.Where_diagnosed_name__c==Null?'N/A':currentClient.Where_diagnosed_name__c;
        String whereDiagnosedAddress = currentClient.Where_diagnosed_address__c==Null?'N/A':currentClient.Where_diagnosed_address__c;        
        String treatmentType = currentClient.Type_of_treatment_received__c==Null?'N/A':currentClient.Type_of_treatment_received__c;
        String treatmentDate = currentClient.Treatment_Date_s__c==Null?'N/A':currentClient.Treatment_Date_s__c;
        String whereTreatedName = currentClient.Where_treated_name__c==Null?'N/A':currentClient.Where_treated_name__c;
        String whereTreatedAddress = currentClient.Where_treated_address__c==Null?'N/A':currentClient.Where_treated_address__c;
        String prescribingLocationName = currentClient.Prescribing_Location_Name__c == Null?'N/A':currentClient.Prescribing_Location_Name__c;
        String prescribingLocationAddress = currentClient.Prescribing_Location_Address__c == Null?'N/A':currentClient.Prescribing_Location_Address__c;
        String prescribingPhysicianName = currentClient.Prescribing_Physician_Name__c == Null?'N/A':currentClient.Prescribing_Physician_Name__c;
        String initialExposureLocation = currentClient.Initial_Exposure_Location__c == Null?'N/A':currentClient.Initial_Exposure_Location__c;
        String whereDiagnosedPhone = currentClient.Where_diagnosed_phone__c == Null?'N/A':currentClient.Where_diagnosed_phone__c;
        String whereTreatedPhone = currentClient.Where_treated_phone__c == Null?'N/A':currentClient.Where_treated_phone__c;

        // change this 
        String typeOfDepoBirthControl = currentClient.Diagnosis__c == Null?'N/A':currentClient.Diagnosis__c;    
        String nameOfMedProviderDoc = currentClient.Name_of_Medical_Provider_Doctor__c == Null?'N/A':currentClient.Name_of_Medical_Provider_Doctor__c;
        String dateDiagnosedInjury = currentClient.Date_Diagnosed_Injury_Date__c == Null?'N/A':currentClient.Date_Diagnosed_Injury_Date__c;
        String claimantAgeAtDiagnosis = String.valueOf(currentClient.Age_at_Diagnosis__c) == Null?'0000':String.valueOf(currentClient.Age_at_Diagnosis__c);
        String notes = currentClient.Notes__c == Null?'N/A':currentClient.Notes__c;
        String qualifierRecording = currentClient.Qualifier_Recording__c == Null?'N/A':currentClient.Qualifier_Recording__c;

        // PLM Verification Details; A requirement for firms
    	String trustedFormURL = currentClient.Verification_ID__c;
        String jornayaToken = currentClient.Verification_ID_2__c;
        // Datetime verification_timestamp = currentClient.PLM_verification_timestamp__c;
        String IPaddress = currentClient.PLM_IP_Address__c;

        String docBody = '{"token":"'+token+'","firstName":"'+firstname+'","lastName":"'+lastname+'","phone":"'+phone+ '","ipAddress":"'+IPaddress+
            '","email":"'+email+'","street":"'+street+'","city":"'+city+'","state":"'+state+'","zip":"'+zip+ '","formCertURL":"'+trustedFormURL+
            '","questions":[{"question":{"opt":"opt","Injured party\'s date of birth:":"' + birthDate + 
            '"}},{"question":{"opt":"opt","Age at signup":"' + claimantAgeAtDiagnosis + 
            '"}},{"question":{"opt":"opt","Phone":"' + phone +
            '"}},{"question":{"opt":"opt","Alternative phone":"' + mobile +
            '"}},{"question":{"opt":"opt","Email":"' + email +
            '"}},{"question":{"opt":"opt","Alternative email":"' + alternativeContactEmail +
            '"}},{"question":{"opt":"opt","What is the best time for your attorney to call you?":"' + bestContactTime +
            '"}},{"question":{"opt":"opt","What is the best method for your attorney to contact you?":"' + bestContactMethod +
            '"}},{"question":{"opt":"opt","Emergency contact name":"' + emergencyName +
            '"}},{"question":{"opt":"opt","Emergency contact phone":"' + emergencyPhone +
            '"}},{"question":{"opt":"opt","Emergency contact relationship":"' + emergencyContactRelationship +
            '"}},{"question":{"opt":"opt","Are you calling for yourself or on behalf of your loved one?":"' + callingForYourselfOrSomeone +
            '"}},{"question":{"opt":"opt","Name of the claimant (if calling for someone else)":"' + nameOfClaimantIfCallingForSomeone +
            '"}},{"question":{"opt":"opt","Do you have documented authority to speak on behalf of the injured party?":"' + copyOfCourtDocsAppointingYourRep +
            '"}},{"question":{"opt":"opt","Relationship to injured party":"' + relationshipToThatPerson +
            '"}},{"question":{"opt":"opt","Injured party is deceased":"' + dateDeceased +
            '"}},{"question":{"opt":"opt","State deceased":"' + stateDeceased +
            '"}},{"question":{"opt":"opt","Date deceased":"' + dateDeceased +
            '"}},{"question":{"opt":"opt","Coached or incentivized":"' + coachedOrIncentivized +
            '"}},{"question":{"opt":"opt","Do you understand that the firm will verify your claim and diagnosis?":"' + understandFirmWillVerifyClaimDx +
            '"}},{"question":{"opt":"opt","What type of evidence do you have to confirm your injury?":"' + evidenceTypeForYourInjury +
            '"}},{"question":{"opt":"opt","Was the injured party prescribed any of the following injectable birth control medications?":"' + typeOfProductUsed +
            '"}},{"question":{"opt":"opt","Where was the injured party prescribed the medication?":"' + prescribingLocationName +
            '"}},{"question":{"opt":"opt","Name of physician who prescribed you the medication":"' + prescribingPhysicianName +
            '"}},{"question":{"opt":"opt","Where did the injured party get the Depo shot(s)":"' + initialExposureLocation +
            '"}},{"question":{"opt":"opt","Approximately, what date did the injured party first use the product?":"' + when1stExposed +
            '"}},{"question":{"opt":"opt","Approximately, what date did the injured party last use the product?":"' + whenlastExposed +
            '"}},{"question":{"opt":"opt","Diagnosis":"' + typeOfDepoBirthControl +
            '"}},{"question":{"opt":"opt","Age at diagnosis":"' + claimantAgeAtDiagnosis +
            '"}},{"question":{"opt":"opt","Date of diagnosis":"' + dateDiagnosedInjury +
            '"}},{"question":{"opt":"opt","Injured party physician name":"' + nameOfMedProviderDoc +
            '"}},{"question":{"opt":"opt","Where diagnosed name":"' + whereDiagnosedName +
            '"}},{"question":{"opt":"opt","Where diagnosed address":"' + whereDiagnosedAddress +
            '"}},{"question":{"opt":"opt","Where diagnosed phone":"' + whereDiagnosedPhone +
            '"}},{"question":{"opt":"opt","Type of treatment received":"' + treatmentType +
            '"}},{"question":{"opt":"opt","Treatment date":"' + treatmentDate +
            '"}},{"question":{"opt":"opt","Where treated name":"' + whereTreatedName +
            '"}},{"question":{"opt":"opt","Where treated address":"' + whereTreatedAddress +
            '"}},{"question":{"opt":"opt","Where treated phone":"' + whereTreatedPhone +
            '"}},{"question":{"opt":"opt","Call recording link":"' + qualifierRecording +
            '"}},{"question":{"opt":"opt","NOTES":"' + notes +
            '"}},{"question":{"opt":"ri","Jornaya Token":"' + jornayaToken  +
            // '"}},{"question":{"opt":"ri","Timestamp":"' + verification_timestamp  +
            '"}}],"caseType":"'+caseType+'","intakeSource":"'+intakeSource+'","formSubmissionDateTime":"'+formSubmissionDateTime+'","campaignId":"'+campaignId+'","warmTransfer":'+warmTransfer+'}';
        
        System.debug(docBody);

        String apiURL = Label.Broughton_ApiUrl;
        
        Map<String,String> pHeader = new Map<String,String>();
        
        pHeader.put('content-type','application/json');
        
        ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(apiURL,'POST',docBody,pHeader);
        apiLogs.add(getApiCall.apiLog);
        System.debug(getApiCall);
        
        String apiSuccess;
        String apiResponseBody = getApiCall.responseBody;
        System.debug(apiResponseBody);
        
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