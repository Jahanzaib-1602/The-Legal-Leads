public class BroughtonCampaignRoundUp
{
    @invocableMethod(label='Campaign_RoundUp')
    public static void campaignRoundUp(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            campaignRoundUpFuture(clientId);
        }
    }
    
    @Future(callout=true)
    public static void campaignRoundUpFuture(List<Id> clientId)
    {
        try
        {
            Id currentId=clientId[0];
            System.debug(currentId);
            String result = broughtonCampaignRelayRoundUp(currentId);
            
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
    
    public static String broughtonCampaignRelayRoundUp(Id currentId)
    {
        // Existing_Legal_Counsel field is missing
        
        list<Api_Log__c> apiLogs=new List<Api_Log__c>();
        
        Client__c currentClient = [Select Name,Phone__c,Email__c,Street__c,City__c,State__c,Zip_Code__c,Zantac_Product_Type__c,When_1st_exposed_used__c,
                                   When_last_exposed_used__c,How_frequently_did_you_take_Zantac__c,Type_of_treatment_received__c,PLM_Verification_Timestamp__c,
                                   Where_diagnosed_name__c,Where_diagnosed_address__c,Where_diagnosed_phone__c,Treatment_Date_s__c,Where_treated_address__c,
                                   Where_treated_phone__c,What_state_used_Zantac_Most__c,Best_Contact_Time__c, PLM_IP_Address__c,IP_ADDRESS__c, 
                                   Did_you_use_product_in_any_other_states__c,Alternative_Contact_Email__c,
                                   Emergency_contact_name__c,Emergency_contact_phone__c,Emergency_contact_relationship__c,Relationship_to_the_Deceased__c,
                                   Deceased__c,Date_Deceased__c,Usage_Type__c,Diagnosed_how_long_after_first_use__c,How_long_did_IP_use_product__c,
                                   Product_Type__c,Diagnosis__c,Personally_prepare_handle_product__c,
                                   How_many_times_per_year_used__c,Date_Diagnosed_Injury_Date__c,Name_of_Medical_Provider_Doctor__c,Willing_to_provide_copy_of_med_records__c,
                                   Qualifier_Recording__c,Notes__c, 
                                   //List_ID__c,
                                   Received_Treatment__c,Where_treated_name__c,Suffer_relapse_after_exposure__c,Date_suffered_from_relapse__c,
                                   State_Injured__c,How_long_did_each_application_take__c,Current_status_of_cancer__c,Do_Any_of_the_Following_Apply__c,
                                   Where_did_you_buy_product__c,You_or_loved_one_personally_handle_Round__c,Exposed_at_home_work_or_both__c,
                                   Gender__c, Source_Verification_Timestamp__c,Birth_Date__c,Calling_for_yourself_or_someone_else__c,Name_of_Claimant_if_calling_for_someone__c,
                                   lp_verification_id__c, lp_verification_id_2__c, verification_id__c, verification_id_2__c from Client__c where id=:currentId];
        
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
            System.debug('In else');
        }
        
        Datetime dateStr = Datetime.now();
        
        // Firm Specific Info
        String token = Label.Broughton_Token;
        String caseType = 'Roundup';
        String intakeSource = 'BP_LegalLeads_Roundup';
        String formSubmissionDateTime = string.valueOfGmt(dateStr);
        String campaignId = '';
        
        // Lead Contact Info
        String firstname=fName==Null?'N/A':fName;
        String lastname=lName==Null?'N/A':lName;
        String phone=currentClient.Phone__c==Null?'0000000000':currentClient.Phone__c;
        String email=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
        String alternativeEmail=currentClient.Alternative_Contact_Email__c==Null?'':currentClient.Alternative_Contact_Email__c;
        String birthDate=currentClient.Birth_Date__c==Null?'MM/DD/YYYY':currentClient.Birth_Date__c;
        String street=currentClient.Street__c==Null?'N/A':currentClient.Street__c;
        String city=currentClient.City__c==Null?'N/A':currentClient.City__c;
        String state=currentClient.State__c==Null?'LA':currentClient.State__c;
        String zip=currentClient.Zip_Code__c==Null?'N/A':currentClient.Zip_Code__c;
        
        // Lead Info
        String emergencyContactName=currentClient.Emergency_contact_name__c==Null?'N/A':currentClient.Emergency_contact_name__c;
		String emergencyContactPhone=currentClient.Emergency_contact_phone__c==Null?'N/A':currentClient.Emergency_contact_phone__c;        
		String emergencyContactRelationship=currentClient.Emergency_contact_relationship__c==Null?'N/A':currentClient.Emergency_contact_relationship__c;        
        String callingFor=currentClient.Calling_for_yourself_or_someone_else__c==Null?'N/A':currentClient.Calling_for_yourself_or_someone_else__c;
        String nameofClaimant=currentClient.Name_of_Claimant_if_calling_for_someone__c==Null?'N/A':currentClient.Name_of_Claimant_if_calling_for_someone__c;
        String relationship=currentClient.Relationship_to_the_Deceased__c==Null?'N/A':currentClient.Relationship_to_the_Deceased__c;
        String deceased=currentClient.Deceased__c==Null?'N/A':currentClient.Deceased__c;
        String dateDeceased=currentClient.Date_Deceased__c==Null?'N/A':currentClient.Date_Deceased__c;
        String bestContactTime1 = currentClient.Best_Contact_Time__c==Null?'N/A':currentClient.Best_Contact_Time__c;
        String gender = currentClient.Gender__c==Null?'N/A':currentClient.Gender__c;
        
        // Intake Specific Info
        String alreadyRepresented = 'N/A';
        String typeofProductUsed = currentClient.Product_Type__c==Null?'N/A':currentClient.Product_Type__c;
        String productUsedinUSorOutside = 'Within the United States';
        String exposedBeforeorAfter1990 = 'Yes, Used/Exposed in 1990 or after';
        String diagnosedAfterRoundup = 'Yes';
        String typeOfCancer = currentClient.Diagnosis__c==Null?'N/A':currentClient.Diagnosis__c;
        String ageAtDiagnosis = '14-75';
        String personallyHandledRoundUp = currentClient.Personally_prepare_handle_product__c==Null?'N/A':currentClient.Personally_prepare_handle_product__c;
		String roundupUsage = currentClient.Usage_Type__c==Null?'N/A':currentClient.Usage_Type__c;
        String timeLengthofUse = currentClient.How_long_did_each_application_take__c==Null?'N/A':currentClient.How_long_did_each_application_take__c;        
        String firstExposed = currentClient.When_1st_exposed_used__c==Null?'N/A':currentClient.When_1st_exposed_used__c;
        String lastExposed = currentClient.When_last_exposed_used__c==Null?'N/A':currentClient.When_last_exposed_used__c;
        String howLongBeforeDiagnosis = 'Over 12 months';
        String TimeBeforeDiagnosis = currentClient.Diagnosed_how_long_after_first_use__c==Null?'N/A':currentClient.Diagnosed_how_long_after_first_use__c;
        String lengthofUsage = currentClient.How_long_did_IP_use_product__c==Null?'N/A':currentClient.How_long_did_IP_use_product__c;
        String howManyTimesUsed = currentClient.How_many_times_per_year_used__c==Null?'N/A':currentClient.How_many_times_per_year_used__c;
        String exposedAtHome = currentClient.Exposed_at_home_work_or_both__c==Null?'N/A':currentClient.Exposed_at_home_work_or_both__c;    
        String stateUsedRoundup = currentClient.State_injured__c==Null?'N/A':currentClient.State_injured__c;
        String didYouUseTheProduct = currentClient.Did_you_use_product_in_any_other_states__c==Null?'N/A':currentClient.Did_you_use_product_in_any_other_states__c;
        String whereDidYouBuyProduct = currentClient.Where_did_you_buy_product__c==Null?'N/A':currentClient.Where_did_you_buy_product__c;        
        String doAnyOfTheFollowingApply = currentClient.Do_Any_of_the_Following_Apply__c==Null?'N/A':currentClient.Do_Any_of_the_Following_Apply__c;
		String dateDiagnosed = currentClient.Date_Diagnosed_Injury_Date__c==Null?'N/A':currentClient.Date_Diagnosed_Injury_Date__c;
        String relapseAfter2000 = 'Yes';
        String physicianName = currentClient.Name_of_Medical_Provider_Doctor__c==Null?'N/A':currentClient.Name_of_Medical_Provider_Doctor__c;
        String whereDiagnosedName = currentClient.Where_diagnosed_name__c==Null?'N/A':currentClient.Where_diagnosed_name__c;
        String whereDiagnosedAddress = currentClient.Where_diagnosed_address__c==Null?'N/A':(currentClient.Where_diagnosed_address__c).escapeJava();
        String whereDiagnosedPhone = currentClient.Where_diagnosed_phone__c==Null?'N/A':currentClient.Where_diagnosed_phone__c;
        String receivedTreatment = currentClient.Received_Treatment__c==Null?'N/A':currentClient.Received_Treatment__c;
        String treatmentDate = currentClient.Treatment_Date_s__c==Null?'N/A':currentClient.Treatment_Date_s__c; 
        String typeOfTreatment = currentClient.Type_of_treatment_received__c==Null?'N/A':currentClient.Type_of_treatment_received__c;
        String whereTreatedName = currentClient.Where_treated_name__c==Null?'N/A':currentClient.Where_treated_name__c;
        String whereTreatedAddress = currentClient.Where_treated_address__c==Null?'N/A':(currentClient.Where_treated_address__c).escapeJava();
        String whereTreatedPhone = currentClient.Where_treated_phone__c==Null?'N/A':currentClient.Where_treated_phone__c;
        String sufferRelapse = currentClient.Suffer_relapse_after_exposure__c==Null?'N/A':currentClient.Suffer_relapse_after_exposure__c;
        String dateofRelapse = String.valueOf(currentClient.Date_suffered_from_relapse__c)==Null?'N/A':String.valueOf(currentClient.Date_suffered_from_relapse__c);
        String provideMedRecords = currentClient.Willing_to_provide_copy_of_med_records__c==Null?'N/A':currentClient.Willing_to_provide_copy_of_med_records__c;
        String qualifierRecording = currentClient.Qualifier_Recording__c==Null?'N/A':currentClient.Qualifier_Recording__c;
        
		// Notes
		String notes = currentClient.Notes__c==Null?'N/A':currentClient.Notes__c;
		Boolean warmTransfer = true; 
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
        
        
        String docBody = '{"token":"'+token+'","firstName":"'+firstname+'","lastName":"'+lastname+'","phone":"'+phone+'","ipAddress":"'+IPaddress+
            '","email":"'+email+'","street":"'+street+'","city":"'+city+'","state":"'+state+'","zip":"'+zip+ '","formCertURL":"'+trustedFormURL+
            '","caseType":"'+caseType+ '","intakeSource":"' + intakeSource + '","formSubmissionDateTime":"'+formSubmissionDateTime+'","campaignId":"'+campaignId+'","warmTransfer":'+warmTransfer+
            ',"questions":[{"question":{"opt":"rko","Is another attorney representing you in regards to this matter?":"'+ alreadyRepresented +
            '"}},{"question":{"opt":"rko","Have you or a loved one used any of these weed killer products?":"'+ typeofProductUsed +
            '"}},{"question":{"opt":"opt","Was Roundup used within or outside of the U.S.?":"'+ productUsedinUSorOutside +              
            '"}},{"question":{"opt":"opt","Was the injured party exposed to Roundup anytime in 1990 or after? Even if it was only time, were they exposed in 1990 or after?":"'+ exposedBeforeorAfter1990 +              
            '"}},{"question":{"opt":"rko","Was the injured party diagnosed with cancer AFTER using Roundup?":"'+ diagnosedAFterRoundup +
            '"}},{"question":{"opt":"rko","Was the injured party diagnosed with any of the following cancers?":"' + typeOfCancer +             
            '"}},{"question":{"opt":"rko","How old was the injured party at the time of diagnosis?":"'+ ageAtDiagnosis +
            '"}},{"question":{"opt":"rko","Personally handled Round-Up?":"'+ personallyHandledRoundUp +
            '"}},{"question":{"opt":"opt","Did the injured party use (or exposed) Roundup for residential, commercial, or farming purposes?":"'+ roundupUsage +          
            '"}},{"question":{"opt":"rko","Time length of each use":"'+ timeLengthofUse +
            '"}},{"question":{"opt":"opt","When first exposed":"'+ firstExposed +
            '"}},{"question":{"opt":"opt","When last exposed":"'+ lastExposed +
            '"}},{"question":{"opt":"rko","How long did you use Roundup before your diagnosis?":"'+ howLongBeforeDiagnosis +            
			'"}},{"question":{"opt":"rko","How long after the first use of Roundup was the injured party diagnosed?":"'+ TimeBeforeDiagnosis + 
			'"}},{"question":{"opt":"opt","How long did the injured party use Roundup?":"'+ lengthofUsage +
            '"}},{"question":{"opt":"opt","How many times per year is or was the injured party using Roundup?":"'+ howManyTimesUsed +
            '"}},{"question":{"opt":"opt","Where were you exposed?":"' + exposedAtHome+
            '"}},{"question":{"opt":"opt","In what state was the injured party first used Roundup?":"' + stateUsedRoundup +
            '"}},{"question":{"opt":"opt","Other states where Roundup was used":"' + didYouUseTheProduct +
            '"}},{"question":{"opt":"opt","Where did you purchase Roundup?":"' + whereDidYouBuyProduct +
            '"}},{"question":{"opt":"rko","Have you been diagnosed with HIV or AIDS, Hep B or C, Agent Orange exposure, organ transplant recipient, prior chemotherapy (prior to use of products) prior to NHL diagnosis?":"' + doAnyOfTheFollowingApply +
            '"}},{"question":{"opt":"rko","Approximately, when was the injured party diagnosed?":"' + dateDiagnosed +
			'"}},{"question":{"opt":"opt","Did the injured party have a relapse of the above selected cancer after 2000?":"' + relapseAfter2000 +
			'"}},{"question":{"opt":"opt","Injured party physician name":"' + physicianName +
            '"}},{"question":{"opt":"opt","Where diagnosed name":"' + whereDiagnosedName +
            '"}},{"question":{"opt":"opt","Where diagnosed address":"' + whereDiagnosedAddress +
            '"}},{"question":{"opt":"opt","Where diagnosed phone":"' + whereDiagnosedPhone +
            '"}},{"question":{"opt":"opt","Did the injured party receive treatment?":"' + receivedTreatment +
            '"}},{"question":{"opt":"opt","Treatment date":"' + treatmentDate +
			'"}},{"question":{"opt":"opt","Medical treatment":"' + typeOfTreatment +
			'"}},{"question":{"opt":"opt","Where treated name":"' + whereTreatedName +
			'"}},{"question":{"opt":"opt","Where treated address":"' + whereTreatedAddress +
            '"}},{"question":{"opt":"opt","Where treated phone":"' + whereTreatedPhone +
            '"}},{"question":{"opt":"opt","Did the injured party suffer from a relapse of cancer after using Roundup?":"' + sufferRelapse +
            '"}},{"question":{"opt":"opt","Approximately, when was the injured party suffer from relapse?":"' + dateofRelapse +
            '"}},{"question":{"opt":"opt"," Does PC have a copy of medical records in their possession and are they willing to provide them to the attorneys?":"' + provideMedRecords +
            '"}},{"question":{"opt":"opt"," Call Recording Link":"' + qualifierRecording +
            '"}},{"question":{"opt":"opt"," Notes":"' + notes +
            
            '"}},{"question":{"opt":"ri","Jornaya Token":"' + jornayaToken  +
            '"}},{"question":{"opt":"ri","Timestamp":"' + verification_timestamp  + 
            '"}}]}';
        
        
        System.debug(docBody);

        //String apiURL = 'https://ping.expressmarketinginc.com/echo/'; // Internal Echo endpoint used to test JSON response before sending to Firm        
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