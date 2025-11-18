public class BroughtonCampaignCampLejeune
{
    @invocableMethod(label='Campaign_CampLejeune')
    public static void campaignCampLejeune(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            campaignCampLejeuneFuture(clientId);
        }
    }
    
    @Future(callout=true)
    public static void campaignCampLejeuneFuture(List<Id> clientId)
    {
        try
        {
            Id currentId=clientId[0];
            System.debug(currentId);
            String result = broughtonCampaignRelayCampLejeune(currentId);
            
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
                if (result.contains('(ve')) {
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
                System.debug('some error from our function: broughtonCampaignRelayCampLejeune');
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
                string emailBody = 'BroughtonCampaignCampLejeune ' + '<br>Contact Record ID:' + currentId + '<br>' + queryFailureReason;
                string subject = 'BroughtonCampaignCampLejeune ' + '<br>' + currentId;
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
            System.debug('The following exception has occurred: ' + e.getMessage());
            List<String> errorEmails=new List<String>();
            errorEmails.add('michael.b@thelegalleads.com');
            errorEmails.add('tao.y@thelegalleads.com');
            Email_Logger.LogError('Error in BroughtonCampaignCampL - campaignCampLFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }
    
    public static String broughtonCampaignRelayCampLejeune(Id currentId)
    {
        // Existing_Legal_Counsel field is missing
        
        list<Api_Log__c> apiLogs=new List<Api_Log__c>();
        
        Client__c currentClient = [Select Name,Gender__c,Birth_Date__c,Phone__c,Email__c,Alternative_Contact_Email__c,Street__c,City__c,State__c,Zip_Code__c,Notes__c,
                                   Best_Contact_Time__c,Best_Contact_Method__c,Spouses_Name__c,Emergency_contact_name__c,Emergency_contact_phone__c,Emergency_contact_relationship__c,
                                   Calling_for_yourself_or_someone_else__c,Name_of_Claimant_if_calling_for_someone__c,Relationship_to_that_person__c,Deceased__c,Date_Deceased__c,
                                   Deceased_State__c,Time_frame_of_your_stay_at_Camp_L__c,IP_at_Camp_at_least_30_days_1953_1987__c,Mother_at_Camp_L_while_Pregnant_with_IP__c,
                                   Reason_for_Stay_Stationed_Lived_Work__c,Initial_Exposure_Location__c,Reason_why_at_Camp_Lejeune__c,Job_Description__c,Served_in_Military__c,
                                   Receiving_VA_medical_benefits_Explain__c,VA_checks_for_other_conditions_Explain__c,Specific_Cancer_Type__c,Filed_claim_with_Dept_of_Navy_re_this__c,
                                   Approximately_when_was_the_claim_filed__c,What_was_the_outcome_of_the_claim__c,When_1st_exposed_used__c,When_last_exposed_used__c,Diagnosis__c,
                                   Date_Diagnosed_Injury_Date__c,Name_of_Medical_Provider_Doctor__c,Where_diagnosed_name__c,Where_diagnosed_address__c,Where_diagnosed_phone__c,
                                   PLM_Verification_Timestamp__c, PLM_IP_Address__c,IP_ADDRESS__c,
                                   Treatment_Date_s__c, 
                                   //List_ID__c, 
                                   Where_treated_name__c,Where_treated_address__c,Where_treated_phone__c,When_did_you_know_causes_cancer__c,How_did_you_know_causes_cancer__c,
                                   Qualifier_Recording__c, lp_verification_id__c, lp_verification_id_2__c, verification_id__c, verification_id_2__c, Source_Verification_Timestamp__c from Client__c where id=:currentId];
        
        String fName = currentClient.Name.split(' ').get(0);
        System.debug(fName);
        String lName = currentClient.Name.split(' ').get(1);
        System.debug(lName);
        
        Datetime dateStr = Datetime.now();

        // Firm Specific Details
        String token = Label.Broughton_Token; 
        String caseType = 'Camp Lejeune';
        String intakeSource = 'BP_LegalLeads_CampLejeune';
        String formSubmissionDateTime = string.valueOfGmt(dateStr);
        String campaignId = '';
        Boolean warmTransfer = true;
        
		// Lead Contact Info
        String firstname=fName==Null?'N/A':fName;
        String lastname=lName==Null?'N/A':lName;
        String gender = currentClient.Gender__c==Null?'N/A':currentClient.Gender__c;
        String dateOfBirth = currentClient.Birth_Date__c==Null?'01/01/1001':currentClient.Birth_Date__c;
        String phone=currentClient.Phone__c==Null?'8574857492':currentClient.Phone__c;
        String email=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
        String street=currentClient.Street__c==Null?'N/A':currentClient.Street__c;
        String city=currentClient.City__c==Null?'N/A':currentClient.City__c;
        String state=currentClient.State__c==Null?'LA':currentClient.State__c;
        String zip=currentClient.Zip_Code__c==Null?'N/A':currentClient.Zip_Code__c;
        String bestContactTime1 = currentClient.Best_Contact_Time__c==Null?'N/A':currentClient.Best_Contact_Time__c;
        String bestContactMethod = currentClient.Best_Contact_Method__c==Null?'N/A':currentClient.Best_Contact_Method__c;
        String spouseName = currentClient.Spouses_Name__c==Null?'N/A':currentClient.Spouses_Name__c;
        String emergencyContactName = currentClient.Emergency_contact_name__c==Null?'N/A':currentClient.Emergency_contact_name__c;
        String emergencyContactPhone = currentClient.Emergency_contact_phone__c==Null?'N/A':currentClient.Emergency_contact_phone__c;
        String emergencyContactRelationship = currentClient.Emergency_contact_relationship__c==Null?'N/A':currentClient.Emergency_contact_relationship__c;
        
        String callingFor = currentClient.Calling_for_yourself_or_someone_else__c==Null?'N/A':currentClient.Calling_for_yourself_or_someone_else__c;
        String nameofClaimant = currentClient.Name_of_Claimant_if_calling_for_someone__c==Null?'N/A':currentClient.Name_of_Claimant_if_calling_for_someone__c;
        String relationship = currentClient.Relationship_to_that_person__c==Null?'N/A':currentClient.Relationship_to_that_person__c;
        String deceased = currentClient.Deceased__c==Null?'N/A':currentClient.Deceased__c;
        String dateDeceased = currentClient.Date_Deceased__c==Null?'N/A':currentClient.Date_Deceased__c;
        String stateDeceased = currentClient.Deceased_State__c==Null?'N/A':currentClient.Deceased_State__c;

        // Intake Specific Info
        String datesExposedCampL = currentClient.Time_frame_of_your_stay_at_Camp_L__c==Null?'01/01/1001':currentClient.Time_frame_of_your_stay_at_Camp_L__c;
        String atCampLBetween = currentClient.IP_at_Camp_at_least_30_days_1953_1987__c==Null?'N/A':currentClient.IP_at_Camp_at_least_30_days_1953_1987__c;
        String motherCampL = currentClient.Mother_at_Camp_L_while_Pregnant_with_IP__c==Null?'N/A':currentClient.Mother_at_Camp_L_while_Pregnant_with_IP__c;
        String reasonForStay = currentClient.Reason_for_Stay_Stationed_Lived_Work__c==Null?'N/A':currentClient.Reason_for_Stay_Stationed_Lived_Work__c;
        String initialExposureLocation = currentClient.Initial_Exposure_Location__c==Null?'N/A':currentClient.Initial_Exposure_Location__c;
        String reasonWhyAtCampL = currentClient.Reason_why_at_Camp_Lejeune__c==Null?'N/A':currentClient.Reason_why_at_Camp_Lejeune__c;
        String jobDescription = currentClient.Job_Description__c==Null?'N/A':currentClient.Job_Description__c;
        String servedinMilitary = currentClient.Served_in_Military__c==Null?'N/A':currentClient.Served_in_Military__c;
        String medicalBenefits = currentClient.Receiving_VA_medical_benefits_Explain__c==Null?'N/A':currentClient.Receiving_VA_medical_benefits_Explain__c;
        String checksOtherCondition = currentClient.VA_checks_for_other_conditions_Explain__c==Null?'N/A':currentClient.VA_checks_for_other_conditions_Explain__c;
        String diagnosis = currentClient.Diagnosis__c==Null?'N/A':currentClient.Diagnosis__c;
        String filedClaimNavy = currentClient.Filed_claim_with_Dept_of_Navy_re_this__c==Null?'N/A':currentClient.Filed_claim_with_Dept_of_Navy_re_this__c;
        String whenClaimFiled = currentClient.Approximately_when_was_the_claim_filed__c==Null?'N/A':currentClient.Approximately_when_was_the_claim_filed__c;
        String outcomeofClaim = currentClient.What_was_the_outcome_of_the_claim__c==Null?'N/A':currentClient.What_was_the_outcome_of_the_claim__c;
        String when1stExposed = currentClient.When_1st_exposed_used__c==Null?'N/A':currentClient.When_1st_exposed_used__c;
        String whenLastExposed = currentClient.When_last_exposed_used__c==Null?'N/A':currentClient.When_last_exposed_used__c;
        String dateDiagnosed = currentClient.Date_Diagnosed_Injury_Date__c==Null?'N/A':currentClient.Date_Diagnosed_Injury_Date__c;
        String nameofMedicalProvider = currentClient.Name_of_Medical_Provider_Doctor__c==Null?'N/A':currentClient.Name_of_Medical_Provider_Doctor__c;

        String whereDiagnosedName = currentClient.Where_diagnosed_name__c==Null?'N/A':currentClient.Where_diagnosed_name__c;        
        String whereDiagnosedAddress = currentClient.Where_diagnosed_address__c==Null?'N/A':(currentClient.Where_diagnosed_address__c).escapeJava();
        String whereDiagnosedPhone = currentClient.Where_diagnosed_phone__c==Null?'N/A':currentClient.Where_diagnosed_phone__c;
        String treatmentDate = currentClient.Treatment_Date_s__c==Null?'N/A':currentClient.Treatment_Date_s__c;
        String whereTreatedName = currentClient.Where_treated_name__c==Null?'N/A':currentClient.Where_treated_name__c;        
        String whereTreatedAddress = currentClient.Where_treated_address__c==Null?'N/A':(currentClient.Where_treated_address__c).escapeJava();
        String whereTreatedPhone = currentClient.Where_treated_phone__c==Null?'N/A':currentClient.Where_treated_phone__c;
        String whenExposuretoWater = currentClient.When_did_you_know_causes_cancer__c==Null?'N/A':currentClient.When_did_you_know_causes_cancer__c;
        String howDidYouKnowCancer = currentClient.How_did_you_know_causes_cancer__c==Null?'N/A':currentClient.How_did_you_know_causes_cancer__c;
        String qualifierRecording = currentClient.Qualifier_Recording__c==Null?'N/A':currentClient.Qualifier_Recording__c;
        String agentNotes = currentClient.Notes__c==Null?'N/A':currentClient.Notes__c;
   
  		// PLM Verification Info
        String trustedFormURL = currentClient.Verification_ID__c;
        String jornayaToken = currentClient.Verification_ID_2__c;
        Datetime verification_timestamp = currentClient.PLM_verification_timestamp__c;
        String IPaddress = currentClient.PLM_IP_Address__c;    

        // if (trustedFormUrl == null) {
        //     currentClient.Salesforce_Response__c = 'No trusted form (verification 1)';
        //     return 'Error: No trusted form (verification 1)';
        // }
        // if (jornayaToken == null || jornayaToken == 'Jornaya Goes Here') {
        //     if (jornayaToken == null) {
        //         currentClient.Salesforce_Response__c = 'No Jornaya (verification 2)';
        //         // return 'Error: No Jornaya (verification 2)';
        //     }
        //     // return 'Error: Jornaya (verification 2) was not generated correctly.';
        //     System.debug('Error: Jornaya (verification 2) was not generated correctly.');
        // }
        // if (verification_timestamp == null && currentClient.Phone__c != null) {
        //     currentClient.Salesforce_Response__c = 'No timestamp- please notice IT';
        //     return 'Error: No timestamp';
        // }
        // if (IPaddress == null) {
        //     currentClient.Salesforce_Response__c = 'No IP address - please notice IT';
        //     return 'Error: No IP address';
        // }
        
        
        String docBody = '{"token":"'+token+'","firstName":"'+firstname+'","lastName":"'+lastname+'","phone":"'+phone+
            '","email":"'+email+'","street":"'+street+'","city":"'+city+'","state":"'+state+'","zip":"'+zip
            + '","caseType":"'+caseType+ '", "formCertURL":"' +trustedFormURL+'","intakeSource":"' + intakeSource + '","formSubmissionDateTime":"' + formSubmissionDateTime +
            '","campaignId":"'+campaignId+'","ipAddress":"' + IPaddress+ '","warmTransfer":' + warmTransfer
            + ',"questions":[{"question":{"opt":"rko","Time Frame of your Stay at Camp Lejeune?":"'+ datesExposedCampL
            + '"}},{"question":{"opt":"rko","Injured Party at Camp Lejeune for 30 days or more between 1953 to 1987?":"' + atCampLBetween
            + '"}},{"question":{"opt":"rko","Was the mother of injured party at Camp Lejeune when pregnant with them for 30 days or more between 1953 to 1987?":"' + motherCampL
            + '"}},{"question":{"opt":"ri","Reason for stay at Camp Lejeune?":"' + reasonForStay
            + '"}},{"question":{"opt":"rko","Initial Exposure Location?":"' + initialExposureLocation
            + '"}},{"question":{"opt":"ri","Reason injured party was at Camp Lejeune?":"' + reasonWhyAtCampL
            + '"}},{"question":{"opt":"rko","Job description/employer info":"' + jobDescription
            + '"}},{"question":{"opt":"ri","Is the claimant a military veteran?":"' + servedinMilitary
            + '"}},{"question":{"opt":"ri","Receiving VA medical benefits for this injury?":"' + medicalBenefits
            + '"}},{"question":{"opt":"ri","Receiving VA checks for any other conditions?":"' + checksOtherCondition
            + '"}},{"question":{"opt":"ri","Cancer type/injury?":"' + diagnosis
            + '"}},{"question":{"opt":"ri","Filed claim with Dept. of the Navy regarding this matter?":"' + filedClaimNavy
            + '"}},{"question":{"opt":"ri","Approximately, when was the claim filed?":"' + whenClaimFiled
            + '"}},{"question":{"opt":"ri","What was the outcome of the claim?":"' + outcomeofClaim
            + '"}},{"question":{"opt":"ri","When 1st exposed?":"' + when1stExposed
            + '"}},{"question":{"opt":"ri","When last exposed?":"' + whenLastExposed
            + '"}},{"question":{"opt":"ri","Date Diagnosed?":"' + dateDiagnosed
            + '"}},{"question":{"opt":"ri","Injured party physician name?":"' + nameofMedicalProvider
            + '"}},{"question":{"opt":"ri","Where diagnosed name?":"' + whereDiagnosedName
            + '"}},{"question":{"opt":"rko","Where diagnosed address":"' + whereDiagnosedAddress
            + '"}},{"question":{"opt":"ri","Where diagnosed phone?":"' + whereDiagnosedPhone
            + '"}},{"question":{"opt":"rko","Treatment Date?":"' + treatmentDate
            + '"}},{"question":{"opt":"ri","Where treated name?":"' + whereTreatedName
            + '"}},{"question":{"opt":"rko","Where treated address":"' + whereTreatedAddress
            + '"}},{"question":{"opt":"ri","Where treated phone?":"' + whereTreatedPhone
            + '"}},{"question":{"opt":"rko","When did you find out exposure to the water caused your injury?":"' + whenExposuretoWater
            + '"}},{"question":{"opt":"rko","How did you make that connection?":"' + howDidYouKnowCancer
            + '"}},{"question":{"opt":"ri","Jornaya Token":"' + jornayaToken  +
            '"}},{"question":{"opt":"ri","Timestamp":"' + verification_timestamp      
            +'"}}]}';
        
        
        System.debug(docBody);
        
        String apiURL = Label.Broughton_ApiUrl;
        //String apiURL = 'https://ping.expressmarketinginc.com/echo/'; // Internal Echo endpoint used to test JSON response before sending to Firm     
        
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