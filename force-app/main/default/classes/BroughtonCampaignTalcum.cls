public class BroughtonCampaignTalcum
{
    @invocableMethod(label='Campaign_Talcum')
    public static void campaignTalcum(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            campaignTalcumFuture(clientId);
        }
        
    }
    @Future(callout=true)
    public static void campaignTalcumFuture(List<Id> clientId){
        try
        {
            Id currentId=clientId[0];
            System.debug(currentId);
            String result = broughtonCampaignRelayTalcum(currentId);
            System.debug('Result is ' + result);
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
                string emailBody = 'BroughtonCampaignTalcum ' + '<br>Contact Record ID:' + currentId + '<br>' + queryFailureReason;
                string subject = 'BroughtonCampaignTalcum ' + '<br>' + currentId;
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
            Email_Logger.LogError('Error in BroughtonCampaignTalcum - campaignTalcumFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }
    public static String broughtonCampaignRelayTalcum(Id currentId)
    {
        
        list<Api_Log__c> apiLogs=new List<Api_Log__c>();
        
        Client__c currentClient = [Select Name,Phone__c,Email__c,Street__c,City__c,State__c,Zip_Code__c,Birth_Date__c,Best_Contact_Time__c, Best_Contact_Method__c,
                                   Emergency_contact_name__c, Emergency_contact_phone__c, Emergency_contact_relationship__c, Calling_for_yourself_or_someone_else__c,
                                   Gender__c, Name_of_Claimant_if_calling_for_someone__c, Relationship_to_that_person__c, Deceased__c, Relationship_to_the_Deceased__c,
                                   Date_Deceased__c, Deceased_State__c, Undergo_chemo_surgery_for_cancer__c, Stage_of_cancer_at_diagnosis__c,
                                   Product_Type__c, States_you_took_Talcum_In__c, Is_IP_still_using_product__c, When_1st_exposed_used__c,When_last_exposed_used__c,
                                   Did_you_use_powder_gel_before_or_after__c, Where_did_you_buy_product__c, Payment_Type__c, PLM_Verification_Timestamp__c,
                                   Drs_able_to_provide_treatment_options__c, Type_of_treatment_received__c, BRCA_Positive__c,Tubal_Ligation_Y_N__c,
                                   Hysterectomy_If_YES_when__c, Tubal_Ligation_If_YES_when__c, When_was_IP_diagnosed__c, Year_range_of_diagnosis__c,
                                   Able_to_access_provide_pathology_reports__c, Name_of_Medical_Provider_Doctor__c, Date_Diagnosed_Injury_Date__c, Age_at_Diagnosis__c,
                                   Where_diagnosed_name__c, Where_diagnosed_address__c,Treatment_Date_s__c,Where_treated_name__c,Where_treated_address__c,
                                   Qualifier_Recording__c, Notes__c, Verification_ID__c, Verification_ID_2__c, LP_Verification_ID__c,
                                   LP_Verification_ID_2__c, Lead_Create_Date_Time__c, Source_Verification_Timestamp__c, PLM_IP_Address__c,IP_ADDRESS__c,
                                   State_Injured__c, How_often_did_you_use_this_product__c, Diagnosis__c, 
                                   //List_ID__c, 
                                   How_did_you_know_causes_cancer__c, When_did_you_know_causes_cancer__c,
                                   Where_did_you_apply__c,Age_at_Signup__c from Client__c where id=:currentId];
        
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
        String caseType = 'Talcum Powder';
        String intakeSource = 'BP_LegalLeads_Talc';
        String formSubmissionDateTime = string.valueOfGmt(dateStr);
        String campaignId = '';
        Boolean warmTransfer = true;        
        
		// Lead Contact Info
        String firstname=fName==Null?'N/A':fName;
        String lastname=lName==Null?'N/A':lName;
        String birthDate = currentClient.Birth_Date__c == Null?'N/A':currentClient.Birth_Date__c;
        String phone=currentClient.Phone__c==Null?'8888888888':currentClient.Phone__c;
        String email=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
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
        String relationshipToDeceased = currentClient.Relationship_to_the_Deceased__c == Null?'N/A':currentClient.Relationship_to_the_Deceased__c;        
        
        // Emergency Contact Info
        String emergencyName = currentClient.Emergency_contact_name__c == Null? 'N/A':currentClient.Emergency_contact_name__c;
        String emergencyPhone = currentClient.Emergency_contact_phone__c == Null?'N/A':currentClient.Emergency_contact_phone__c;
        String emergencyContactRelationship = currentClient.Emergency_contact_relationship__c == Null?'N/A':currentClient.Emergency_contact_relationship__c;
        
        // Intake Specific Info
        String when1stExposed = currentClient.When_1st_exposed_used__c==Null?'N/A':currentClient.When_1st_exposed_used__c;        
        String whenlastExposed = currentClient.When_last_exposed_used__c==Null?'N/A':currentClient.When_last_exposed_used__c;        
        String typeOfProductUsed = currentClient.Product_Type__c==Null?'N/A':currentClient.Product_Type__c;        
        String whereDidYouApply = currentClient.Where_did_you_apply__c==Null?'N/A':currentClient.Where_did_you_apply__c;
        String whereBuyProduct = currentClient.Where_did_you_buy_product__c == Null?'N/A':currentClient.Where_did_you_buy_product__c;        
        String howFrequentlyUsePowder = currentClient.How_often_did_you_use_this_product__c==Null?'N/A':currentClient.How_often_did_you_use_this_product__c;
        String stateYouTookTalcIn = currentClient.State_Injured__c == Null?'N/A':currentClient.State_Injured__c;        
        String isIpStillUsingProduct = currentClient.Is_IP_still_using_product__c == Null?'N/A':currentClient.Is_IP_still_using_product__c;        
        String brcaPositive = currentClient.BRCA_Positive__c==Null?'N/A':currentClient.BRCA_Positive__c;
        String whereDiagnosedName = currentClient.Where_diagnosed_name__c==Null?'N/A':currentClient.Where_diagnosed_name__c;
        String whereDiagnosedAddress = currentClient.Where_diagnosed_address__c==Null?'N/A':currentClient.Where_diagnosed_address__c;        
        String treatmentType = currentClient.Type_of_treatment_received__c==Null?'N/A':currentClient.Type_of_treatment_received__c;
        String treatmentDate = currentClient.Treatment_Date_s__c==Null?'N/A':currentClient.Treatment_Date_s__c;
        String whereTreatedName = currentClient.Where_treated_name__c==Null?'N/A':currentClient.Where_treated_name__c;
        String whereTreatedAddress = currentClient.Where_treated_address__c==Null?'N/A':currentClient.Where_treated_address__c;
        String usedPowderBeforeorAfter = currentClient.Did_you_use_powder_gel_before_or_after__c==Null?'N/A':currentClient.Did_you_use_powder_gel_before_or_after__c;
        String typeOfTalcCancer = currentClient.Diagnosis__c == Null?'N/A':currentClient.Diagnosis__c;
        String whenIpDiagnosed = currentClient.When_was_IP_diagnosed__c == Null?'N/A':currentClient.When_was_IP_diagnosed__c;
        String yearRangeOfDiagnosis = currentClient.Year_range_of_diagnosis__c == Null?'N/A':currentClient.Year_range_of_diagnosis__c;        
        String undergoChemoSurgery = currentClient.Undergo_chemo_surgery_for_cancer__c == Null?'N/A':currentClient.Undergo_chemo_surgery_for_cancer__c;
        String stageOfCancerAtDiagnosis = currentClient.Stage_of_cancer_at_diagnosis__c == Null?'N/A':currentClient.Stage_of_cancer_at_diagnosis__c;
        String drsAbleProvideTreatOptions = currentClient.Drs_able_to_provide_treatment_options__c == Null?'N/A':currentClient.Drs_able_to_provide_treatment_options__c;
        String nameOfMedProviderDoc = currentClient.Name_of_Medical_Provider_Doctor__c == Null?'N/A':currentClient.Name_of_Medical_Provider_Doctor__c;
        String dateDiagnosedInjury = currentClient.Date_Diagnosed_Injury_Date__c == Null?'N/A':currentClient.Date_Diagnosed_Injury_Date__c;
        String claimantAgeAtDiagnosis = String.valueOf(currentClient.Age_at_Diagnosis__c) == Null?'0000':String.valueOf(currentClient.Age_at_Diagnosis__c);
        String claimantAgeAtSignup = String.valueOf(currentClient.Age_at_Signup__c) == Null?'0000':String.valueOf(currentClient.Age_at_Signup__c);        
        String paymentType = currentClient.Payment_Type__c == Null?'N/A':currentClient.Payment_Type__c;
        String tubalLigation = currentClient.Tubal_Ligation_Y_N__c == Null?'N/A':currentClient.Tubal_Ligation_Y_N__c;
        String hysterectomyWhen = currentClient.Hysterectomy_If_YES_when__c == Null?'N/A':currentClient.Hysterectomy_If_YES_when__c;
        String tubalLigationWhen = currentClient.Tubal_Ligation_If_YES_when__c == Null?'N/A':currentClient.Tubal_Ligation_If_YES_when__c;
        String ableToAccessProvidePathRep = currentClient.Able_to_access_provide_pathology_reports__c == Null?'N/A':currentClient.Able_to_access_provide_pathology_reports__c;
        String howDidYouKnowCausesCancer = currentClient.How_did_you_know_causes_cancer__c == Null?'N/A':currentClient.How_did_you_know_causes_cancer__c;
        String whenDidYouKnowCausesCancer = currentClient.When_did_you_know_causes_cancer__c == Null?'N/A':currentClient.When_did_you_know_causes_cancer__c;
        String notes = currentClient.Notes__c == Null?'N/A':currentClient.Notes__c;
        String qualifierRecording = currentClient.Qualifier_Recording__c == Null?'N/A':currentClient.Qualifier_Recording__c;
        
        // PLM Verification Details; A requirement for firms
    	String trustedFormURL = currentClient.Verification_ID__c;
        String jornayaToken = currentClient.Verification_ID_2__c;
        Datetime verification_timestamp = currentClient.PLM_verification_timestamp__c;
        String IPaddress = currentClient.PLM_IP_Address__c;    

        // Error-handling for verification details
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
        
        //Added trustedFormURL and jornayaToken to docBody on 10/23/2023
        // JSON body that's sent to the Firm using the field assignments above
        String docBody = '{"token":"'+token+'","firstName":"'+firstname+'","lastName":"'+lastname+'","phone":"'+phone+ '","ipAddress":"'+IPaddress+
            '","email":"'+email+'","street":"'+street+'","city":"'+city+'","state":"'+state+'","zip":"'+zip+ '","formCertURL":"'+trustedFormURL+
            '","questions":[{"question":{"opt":"opt","Payment type":"' + paymentType + 
            '"}},{"question":{"opt":"opt","Calling for?":"' + callingForYourselfOrSomeone + 
            '"}},{"question":{"opt":"opt","Is the injured party male or female?":"' + gender +
            '"}},{"question":{"opt":"opt","If calling for someone else, name of claimant":"' + nameOfClaimantIfCallingForSomeone + 
            '"}},{"question":{"opt":"opt","Relationship to the person you are calling for":"' + RelationshipToThatPerson +
            '"}},{"question":{"opt":"opt","Deceased":"' + deceased + 
            '"}},{"question":{"opt":"opt","Relationship to deceased":"' + relationshipToDeceased +
            '"}},{"question":{"opt":"opt","Date deceased":"' + dateDeceased + 
            '"}},{"question":{"opt":"opt","State deceased":"' + stateDeceased +            
            '"}},{"question":{"opt":"opt","Emergency contact name":"' + emergencyName + 
            '"}},{"question":{"opt":"opt","Emergency contact phone":"' + emergencyPhone + 
            '"}},{"question":{"opt":"opt","Emergency contact relationship":"' + emergencyContactRelationship +
            '"}},{"question":{"opt":"opt","Best contact method":"' + bestContactMethod + 
            '"}},{"question":{"opt":"opt","Best contact time":"' + bestContactTime +            
            '"}},{"question":{"opt":"opt","When 1st Exposed?":"' + when1stExposed +
            '"}},{"question":{"opt":"opt","When last Exposed?":"' + whenlastExposed + 
            '"}},{"question":{"opt":"opt","BRCA Positive?":"' + brcaPositive + 
            '"}},{"question":{"opt":"opt","Type of Product Used?":"'+ typeOfProductUsed + 
            '"}},{"question":{"opt":"opt","Where did claimant apply the product?":"' + whereDidYouApply + 
            '"}},{"question":{"opt":"opt","Treatment Type":"' + treatmentType + 
            '"}},{"question":{"opt":"opt","Where Diagnosed Name?":"' + whereDiagnosedName +             
            '"}},{"question":{"opt":"opt","Where Diagnosed Address?":"' + whereDiagnosedAddress + 
            '"}},{"question":{"opt":"opt","Treatment Date?":"' + treatmentDate + 
            '"}},{"question":{"opt":"opt","Where Treated Name?":"' + whereTreatedName + 
            '"}},{"question":{"opt":"opt","Where Treated Address?":"' + whereTreatedAddress +             
            '"}},{"question":{"opt":"opt","Was the injured party diagnosed with any of the following":"' + typeOfTalcCancer + 
            '"}},{"question":{"opt":"opt","What cancer was the injured party diagnosed with primarily?":"' + typeOfTalcCancer + 
            '"}},{"question":{"opt":"opt","Did the injured party undergo chemotherapy or surgery for the diagnosed cancer?":"' + undergoChemoSurgery +
            '"}},{"question":{"opt":"opt","What stage was cancer in at the time of diagnosis?":"' + stageOfCancerAtDiagnosis + 
            '"}},{"question":{"opt":"opt","States where the claimant used product":"' + stateYouTookTalcIn +
            '"}},{"question":{"opt":"opt","Used Powder Before or After Menopause?":"' + usedPowderBeforeorAfter + 
            '"}},{"question":{"opt":"opt","How often did claimant use the product?":"' + howFrequentlyUsePowder +             
            '"}},{"question":{"opt":"opt","Is the injured party still using the Talcum powder?":"' + isIpStillUsingProduct + 
            '"}},{"question":{"opt":"opt","Where did claimant purchase the product":"' + whereBuyProduct +
            '"}},{"question":{"opt":"opt","Did claimant have a hysterectomy? If yes, date of hysterectomy":"' + hysterectomyWhen + 
            '"}},{"question":{"opt":"opt","Date of tubal ligation":"' + tubalLigationWhen +
            '"}},{"question":{"opt":"opt","When was the injured party diagnosed with this injury?":"' + whenIpDiagnosed + 
            '"}},{"question":{"opt":"opt","Which year range does the date of diagnosis fall under?":"' + yearRangeOfDiagnosis +
            '"}},{"question":{"opt":"opt","Were the doctors able to provide treatment options?":"' + drsAbleProvideTreatOptions + 
            '"}},{"question":{"opt":"opt","Did claimant have a tubal ligation":"' + tubalLigation +
            '"}},{"question":{"opt":"opt","Does the injured party have access to their pathology report and would they be able to provide it within the next week?":"' + ableToAccessProvidePathRep + 
            '"}},{"question":{"opt":"opt","Injured party physician name":"' + nameOfMedProviderDoc +
            '"}},{"question":{"opt":"opt","Date diagnosed":"' + dateDiagnosedInjury + 
            '"}},{"question":{"opt":"opt","Claimants age at time of diagnosis":"' + claimantAgeAtDiagnosis +
            '"}},{"question":{"opt":"opt","Current age of the injured party":"' + claimantAgeAtSignup +
            '"}},{"question":{"opt":"opt","How did you find out the product caused injury":"' + howDidYouKnowCausesCancer + 
            '"}},{"question":{"opt":"opt","When did you find out product caused injury":"' + whenDidYouKnowCausesCancer +
            '"}},{"question":{"opt":"opt","Call recording link":"' + qualifierRecording + 
            '"}},{"question":{"opt":"opt","NOTES":"' + notes +
            '"}},{"question":{"opt":"ri","Jornaya Token":"' + jornayaToken  +
            '"}},{"question":{"opt":"ri","Timestamp":"' + verification_timestamp  +
            
            '"}}],"caseType":"'+caseType+'","intakeSource":"'+intakeSource+'","formSubmissionDateTime":"'+formSubmissionDateTime+'","campaignId":"'+campaignId+'","warmTransfer":'+warmTransfer+'}';
        
        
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