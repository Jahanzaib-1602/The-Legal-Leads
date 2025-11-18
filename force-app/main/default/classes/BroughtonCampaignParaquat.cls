public class BroughtonCampaignParaquat
{
    @invocableMethod(label='Campaign_Paraquat')
    public static void CampaignParaquat(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            CampaignParaquatFuture(clientId);
        }
    }
    
    @Future(callout=true)
    public static void CampaignParaquatFuture(List<Id> clientId)
    {
        try
        {
            Id currentId=clientId[0];
            System.debug(currentId);
            String result = broughtonCampaignRelayParaquat(currentId);
            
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
                } else {
                    System.debug('did not get success from Salesforce');
                    queryFailure = true;
                    queryFailureReason = 'Error: Missing Success Code.';
                }
            }
            else if(!result.contains('success'))
            {
                System.debug('some error from our function: broughtonCampaignRelayParaquat');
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
                string emailBody = 'BroughtonCampaignParaquat ' + '<br>Contact Record ID:' + currentId + '<br>' + queryFailureReason;
                string subject = 'BroughtonCampaignParaquat ' + '<br>' + currentId;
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
            errorEmails.add('ronald.n@thelegalleads.com');
            Email_Logger.LogError('Error in BroughtonCampaignParaquat - CampaignParaquatFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }
    
    public static String broughtonCampaignRelayParaquat(Id currentId)
    {
        
        list<Api_Log__c> apiLogs=new List<Api_Log__c>();
        
        Client__c currentClient = [Select Name,Phone__c,Email__c,Street__c,City__c,State__c,Zip_Code__c,Birth_Date__c,Best_Contact_Method__c,Notes__c,
                                   Emergency_contact_name__c, Emergency_contact_phone__c,Emergency_contact_relationship__c,Calling_for_yourself_or_someone_else__c,
                                   Name_of_Claimant_if_calling_for_someone__c,Relationship_to_the_Deceased__c, Deceased__c, Deceased_State__c, Date_Deceased__c,
                                   Who_supplied_or_purchased_the_Paraquat__c, Did_IP_purchase_product__c, Proof_Of_Purchase__c, Paraquat_Type__c,  State_Injured__c,
                                   Exposure_Mixed_Sprayed_Applied_etc__c,Do_you_have_a_Pesticide_License__c, Worked_for_someone_with_a_pesticide_lice__c, PLM_Verification_Timestamp__c,
                                   Live_or_Work_on_a_farm_where_Paraquat__c, In_field_when_crops_were_sprayed__c, How_long_did_they_live_work_on_the_farm__c,
                                   Name_of_Farm__c, Farm_Type_and_Address__c, Type_of_crops_grown_at_location__c, What_was_the_purpose_of_Paraquat_use__c, PLM_IP_Address__c,IP_ADDRESS__c, 
                                   Explain_contact_and_why_believed_it_was__c, How_long_was_IP_exposed__c, How_often_did_you_use_Paraquat__c, How_long_did_each_application_take__c,
                                   When_1st_exposed_used__c, When_last_exposed_used__c, How_were_you_exposed_to_Paraquat__c, Usage_Type__c, Medication__c, Treatment_Date_s__c, 
                                   Type_of_Injury__c, Symptoms_Start_Date__c, Has_a_DaTscan_been_performed__c, Type_of_Paraquat_Cancer_Diagnosed_with__c, Date_Diagnosed_Injury_Date__c,
                                   Claimant_Age_At_Diagnosis__c, Name_of_Medical_Provider_Doctor__c, Where_diagnosed_name__c, Where_diagnosed_address__c, Where_diagnosed_phone__c, 
                                   Treatment_Paraquat__c,Best_Contact_Time__c,Gender__c, Where_treated_name__c, Where_treated_address__c, Where_treated_phone__c,
                                   When_Did_You_Find_Out_Paraquat_Causes__c, How_did_you_know_causes_cancer__c,Qualifier_Recording__c, Source_Verification_Timestamp__c,
                                   lp_verification_id__c, lp_verification_id_2__c, 
                                   //List_ID__c, 
                                   verification_id__c, verification_id_2__c from Client__c where id=:currentId];
        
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
        String token = Label.Broughton_Token;
        String firstname=fName==Null?'N/A':fName;
        String lastname=lName==Null?'N/A':lName;
        String phone=currentClient.Phone__c==Null?'10000000000':currentClient.Phone__c;
        String email=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
        String street=currentClient.Street__c==Null?'N/A':currentClient.Street__c;
        String city=currentClient.City__c==Null?'N/A':currentClient.City__c;
        String state=currentClient.State__c==Null?'LA':currentClient.State__c;
        String zip=currentClient.Zip_Code__c==Null?'N/A':currentClient.Zip_Code__c;
        
        String caseType = 'Paraquat';
        String intakeSource = 'BP_LegalLeads_Paraquat';
        String formSubmissionDateTime = string.valueOfGmt(dateStr);
        String campaignId = '';
        
        String EmergencyContactName = currentClient.Emergency_contact_name__c == Null? 'N/A': currentClient.Emergency_contact_name__c;
        String EmergencyContactPhone = currentClient.Emergency_contact_phone__c == Null? 'N/A':currentClient.Emergency_contact_phone__c;
        String EmergencyContactRelationship = currentClient.Emergency_contact_relationship__c == Null? 'N/A':currentClient.Emergency_contact_relationship__c;
        String CallingForYourselfOrSomeone = currentClient.Calling_for_yourself_or_someone_else__c == Null? 'N/A':currentClient.Calling_for_yourself_or_someone_else__c;
        String WhoSuppliedOrPurchasedParaquat = currentClient.Who_supplied_or_purchased_the_Paraquat__c == Null? 'N/A':currentClient.Who_supplied_or_purchased_the_Paraquat__c;
        String DidIpPurchaseProduct = currentClient.Did_IP_purchase_product__c == Null? 'N/A':currentClient.Did_IP_purchase_product__c;
        String ProofOfPurchase = currentClient.Proof_Of_Purchase__c == Null? 'N/A':currentClient.Proof_Of_Purchase__c;
        String ParaquatType = currentClient.Paraquat_Type__c == Null? 'N/A':currentClient.Paraquat_Type__c;
        String StateInjured=currentClient.State_Injured__c==Null?'N/A':currentClient.State_Injured__c;
        String NameOfClaimantIfCallingForSomeone = currentClient.Name_of_Claimant_if_calling_for_someone__c == Null?'N/A':currentClient.Name_of_Claimant_if_calling_for_someone__c;
        String RelationshipToThatPerson = currentClient.Relationship_to_the_Deceased__c == Null? 'N/A':currentClient.Relationship_to_the_Deceased__c;
        String Deceased = currentClient.Deceased__c == Null? 'N/A':currentClient.Deceased__c;
        String DeceasedState = currentClient.Deceased_State__c == Null? 'N/A':currentClient.Deceased_State__c;
        String DateDeceased = currentClient.Date_Deceased__c == Null? 'N/A':currentClient.Date_Deceased__c;
        String ExposureMixedSprayed=currentClient.Exposure_Mixed_Sprayed_Applied_etc__c==Null?'N/A':currentClient.Exposure_Mixed_Sprayed_Applied_etc__c;
        String DoHavePesticideLicense = currentClient.Do_you_have_a_Pesticide_License__c == Null?'N/A':currentClient.Do_you_have_a_Pesticide_License__c;
        String WorkedForSomeoneWithPesticide = currentClient.Worked_for_someone_with_a_pesticide_lice__c == Null? 'N/A':currentClient.Worked_for_someone_with_a_pesticide_lice__c;
        String LiveorWorkonafarm=currentClient.Live_or_Work_on_a_farm_where_Paraquat__c==Null?'N/A':currentClient.Live_or_Work_on_a_farm_where_Paraquat__c;
        String InFieldWhenCropsSprayed = currentClient.In_field_when_crops_were_sprayed__c == Null? 'N/A':currentClient.In_field_when_crops_were_sprayed__c;
        String HowLongLiveWorkOnFarm = currentClient.How_long_did_they_live_work_on_the_farm__c == Null? 'N/A':currentClient.How_long_did_they_live_work_on_the_farm__c;
        String FarmName = currentClient.Name_of_Farm__c == Null? 'N/A':currentClient.Name_of_Farm__c;
        String FarmTypeandAddress=currentClient.Farm_Type_and_Address__c==Null?'N/A':currentClient.Farm_Type_and_Address__c;
        String TypeCropsGrownLocation = currentClient.Type_of_crops_grown_at_location__c == Null? 'N/A':currentClient.Type_of_crops_grown_at_location__c;
        String WhatwasthepurposeofParaquat=currentClient.What_was_the_purpose_of_Paraquat_use__c==Null?'N/A':currentClient.What_was_the_purpose_of_Paraquat_use__c;
        String ExplainContactAndWhyBelieve = currentClient.Explain_contact_and_why_believed_it_was__c == Null? 'N/A':currentClient.Explain_contact_and_why_believed_it_was__c;
        String HowLongWasIpExposed = currentClient.How_long_was_IP_exposed__c == Null? 'N/A':currentClient.How_long_was_IP_exposed__c;
        String HowOftenUseParaquat = currentClient.How_often_did_you_use_Paraquat__c == Null? 'N/A':currentClient.How_often_did_you_use_Paraquat__c;
        String HowLongEachApplicationTake = currentClient.How_long_did_each_application_take__c == Null? 'N/A':currentClient.How_long_did_each_application_take__c;
        String WhenFirstExposedUsed = currentClient.When_1st_exposed_used__c == Null? 'N/A':currentClient.When_1st_exposed_used__c;
        String WhenLastExposedUsed = currentClient.When_last_exposed_used__c == Null? 'N/A':currentClient.When_last_exposed_used__c;
        String Howwereyouexposed=currentClient.How_were_you_exposed_to_Paraquat__c==Null?'N/A':currentClient.How_were_you_exposed_to_Paraquat__c;
        String UsageType = currentClient.Usage_Type__c == Null? 'N/A':currentClient.Usage_Type__c;
        String Medication = currentClient.Medication__c == Null? 'N/A':currentClient.Medication__c;
        String TreatmentDates=currentClient.Treatment_Date_s__c==Null?'N/A':currentClient.Treatment_Date_s__c;
        String TypeOfInjury = currentClient.Type_of_Injury__c == Null? 'N/A':currentClient.Type_of_Injury__c;
        String SymptomsStartDate = currentClient.Symptoms_Start_Date__c == Null? 'N/A':currentClient.Symptoms_Start_Date__c;
        String HasDatScanPerformed = currentClient.Has_a_DaTscan_been_performed__c == Null?'N/A':currentClient.Has_a_DaTscan_been_performed__c;
        String TypeofParaquatCancer=currentClient.Type_of_Paraquat_Cancer_Diagnosed_with__c==Null?'N/A':currentClient.Type_of_Paraquat_Cancer_Diagnosed_with__c;
        String DateDiagnosedInjury = currentClient.Date_Diagnosed_Injury_Date__c == Null? 'N/A':currentClient.Date_Diagnosed_Injury_Date__c;
        String ClaimantAgeAtDiagnosis = currentClient.Claimant_Age_At_Diagnosis__c == Null? 'N/A':currentClient.Claimant_Age_At_Diagnosis__c;
        String NameMedicalDoctor = currentClient.Name_of_Medical_Provider_Doctor__c == Null? 'N/A':currentClient.Name_of_Medical_Provider_Doctor__c;
        String WhereDiagnosedName = currentClient.Where_diagnosed_name__c == Null? 'N/A':currentClient.Where_diagnosed_name__c;
        String WhereDiagnosedAddress = currentClient.Where_diagnosed_address__c == Null? 'N/A':currentClient.Where_diagnosed_address__c;
        String WhereDiagnosedPhone = currentClient.Where_diagnosed_phone__c == Null? 'N/A':currentClient.Where_diagnosed_phone__c;
        String TreatmentParaquat=currentClient.Treatment_Paraquat__c==Null?'N/A':currentClient.Treatment_Paraquat__c;
        String BestContactTime=currentClient.Best_Contact_Time__c==Null?'N/A':currentClient.Best_Contact_Time__c;
        String BestContactMethod = currentClient.Best_Contact_Method__c == Null?'N/A':currentClient.Best_Contact_Method__c;
        String Gender=currentClient.Gender__c==Null?'N/A':currentClient.Gender__c;
        String WhereTreatedName = currentClient.Where_treated_name__c == Null? 'N/A':currentClient.Where_treated_name__c;
        String WhereTreatedAddress = currentClient.Where_treated_address__c == Null?'N/A':currentClient.Where_treated_address__c;
        String WhereTreatedPhone = currentClient.Where_treated_phone__c == Null? 'N/A':currentClient.Where_treated_phone__c;
        String WhenDidYouFindOutParaquat=currentClient.When_Did_You_Find_Out_Paraquat_Causes__c==Null?'N/A':currentClient.When_Did_You_Find_Out_Paraquat_Causes__c;
        String HowDidYouKnowCausesCancer = currentClient.How_did_you_know_causes_cancer__c == Null? 'N/A':currentClient.How_did_you_know_causes_cancer__c;
        String QualifierRecording = currentClient.Qualifier_Recording__c == Null? 'N/A':currentClient.Qualifier_Recording__c;
        String Notes = currentClient.Notes__c == Null?'N/A':currentClient.Notes__c;
        String BirthDate = currentClient.Birth_Date__c == Null? 'N/A':currentClient.Birth_Date__c;      
		Boolean warmTransfer = true; 
        /*
        //Assign trustedFormURL and jornayaToken; Replaces w/ updated value IF old value is NULL and/or generated older than 90 days ago.
        Date date90daysago = System.today().addDays(-90);
        String trustedFormURL = (currentClient.LP_Verification_ID__c == Null || currentClient.Lead_Create_Date_Time__c <= date90daysago)?currentClient.Verification_ID__c:currentClient.LP_Verification_ID__c;
        String jornayaToken = (currentClient.LP_Verification_ID_2__c == Null || currentClient.Lead_Create_Date_Time__c <= date90daysago)?currentClient.Verification_ID_2__c:currentClient.LP_Verification_ID_2__c;
        Datetime verification_timestamp = (currentClient.Source_Verification_Timestamp__c == Null || currentClient.Lead_Create_Date_Time__c <= date90daysago)?currentClient.PLM_Verification_Timestamp__c:currentClient.Source_Verification_Timestamp__c;
        String IPaddress = (currentClient.IP_ADDRESS__c == Null || currentClient.Lead_Create_Date_Time__c <= date90daysago)?currentClient.IP_ADDRESS__c:currentClient.PLM_IP_Address__c;
         */
        
		String trustedFormURL = currentClient.Verification_ID__c;
        String jornayaToken = currentClient.Verification_ID_2__c;
        Datetime verification_timestamp = currentClient.PLM_verification_timestamp__c;
       	String IPaddress = currentClient.PLM_IP_Address__c;

		System.debug('trustedFormURL:' + trustedFormURL);
		System.debug('jornayaToken:' + jornayaToken);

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
        
        String docBody = '{"token":"'+token+'","firstName":"'+firstname+'","lastName":"'+lastname+'","phone":"'+phone+'","ipAddress":"'+IPaddress+'","warmTransfer":'+warmTransfer+
            ',"email":"'+email+'","street":"'+street+'","city":"'+city+'","state":"'+state+'","zip":"'+zip+'","formCertURL":"'+trustedFormURL
            + '","caseType":"'+caseType+ '","intakeSource":"' + intakeSource + '","formSubmissionDateTime":"'+formSubmissionDateTime
            +'","campaignId":"'+campaignId+'","questions":[{"question":{"opt":"rko","Type of cancer":"'+ TypeofParaquatCancer
            + '"}},{"question":{"opt":"rko","In what state was the injured party exposed to the herbicide containing Paraquat?":"' + StateInjured
            + '"}},{"question":{"opt":"rko","Have you mixed, sprayed, transferred, or worked in Paraquat manufacturing?":"' + ExposureMixedSprayed
            + '"}},{"question":{"opt":"rko","Who supplied the product?":"' + WhoSuppliedOrPurchasedParaquat
            + '"}},{"question":{"opt":"rko","Did the injured party purchase the herbicide containing Paraquat?":"' + DidIpPurchaseProduct
            + '"}},{"question":{"opt":"rko","Does the PC have the purchase receipt in their possession?":"' + ProofOfPurchase
            + '"}},{"question":{"opt":"rko","Paraquat type":"' + ParaquatType
            + '"}},{"question":{"opt":"ri","Do you have a pesticide license?":"' + DoHavePesticideLicense
            + '"}},{"question":{"opt":"ri","Worked for someone with pesticide license?":"' + WorkedForSomeoneWithPesticide
            + '"}},{"question":{"opt":"rko","Have you lived or worked on a farm where Paraquat used?":"' + LiveorWorkonafarm
            + '"}},{"question":{"opt":"rko","Was the injured party ever in the field when crops were sprayed?":"' + InFieldWhenCropsSprayed
            + '"}},{"question":{"opt":"rko","How long did the injured party live on or work on this farm?":"' + HowLongLiveWorkOnFarm
            + '"}},{"question":{"opt":"ri","Name of farm":"' + FarmName
            + '"}},{"question":{"opt":"ri","Farm address":"' + FarmTypeandAddress
            + '"}},{"question":{"opt":"ri","What was grown on this farm":"' + TypeCropsGrownLocation
            + '"}},{"question":{"opt":"rko","What was purpose of Paraquat use?":"' + WhatwasthepurposeofParaquat
            + '"}},{"question":{"opt":"ri","Farm Type and Address?":"' + FarmTypeandAddress
            + '"}},{"question":{"opt":"rko","Briefly describe the exposure to herbicide containing Paraquat":"' + ExplainContactAndWhyBelieve
            + '"}},{"question":{"opt":"rko","Approximately how long has or had the injured party been exposed to the herbicide containing Paraquat?":"' + HowLongWasIpExposed
            + '"}},{"question":{"opt":"rko","How often did you use Paraquat":"' + HowOftenUseParaquat
            + '"}},{"question":{"opt":"rko","Approximately how many hours did the injured party get exposed to the herbicide containing Paraquat during each incident":"' + HowLongEachApplicationTake
            + '"}},{"question":{"opt":"rko","When first exposed":"' + WhenFirstExposedUsed
            + '"}},{"question":{"opt":"rko","When last exposed":"' + WhenLastExposedUsed
            + '"}},{"question":{"opt":"rko","How were you exposed to Paraquat":"' + Howwereyouexposed
            + '"}},{"question":{"opt":"rko","Usage Type":"' + UsageType
            + '"}},{"question":{"opt":"ri","Medication":"' + Medication
            + '"}},{"question":{"opt":"ri","Medication start date":"' + TreatmentDates
            + '"}},{"question":{"opt":"ri","Type of injury/symptoms":"' + TypeOfInjury
            + '"}},{"question":{"opt":"rko","Symptom start date":"' + SymptomsStartDate
            + '"}},{"question":{"opt":"ri","Has a DaTscan been performed?":"' + HasDatScanPerformed
            + '"}},{"question":{"opt":"ri","Date diagnosed":"' + DateDiagnosedInjury
            + '"}},{"question":{"opt":"ri","Claimant age at diagnosis":"' + ClaimantAgeAtDiagnosis
            + '"}},{"question":{"opt":"ri","Injured party physician name":"' + NameMedicalDoctor
            + '"}},{"question":{"opt":"ri","Where diagnosed name":"' + WhereDiagnosedName
            + '"}},{"question":{"opt":"ri","Where diagnosed address":"' + WhereDiagnosedAddress
            + '"}},{"question":{"opt":"ri","Where diagnosed phone":"' + WhereDiagnosedPhone
            + '"}},{"question":{"opt":"ri","Type of treatment":"' + TreatmentParaquat
            + '"}},{"question":{"opt":"ri","Treatment date":"' + TreatmentDates
            + '"}},{"question":{"opt":"ri","Where treated name":"' + WhereTreatedName
            + '"}},{"question":{"opt":"ri","Where treated address":"' + WhereTreatedAddress
            + '"}},{"question":{"opt":"ri","Where treated phone":"' + WhereTreatedPhone
            + '"}},{"question":{"opt":"ri","When did you find out that your exposure to the product caused your injury?":"' + WhenDidYouFindOutParaquat
            + '"}},{"question":{"opt":"ri","How did you make that connection (TV ad, web story, word of mouth, etc.)?":"' + HowDidYouKnowCausesCancer
            + '"}},{"question":{"opt":"ri","Call recording link":"' + QualifierRecording            
            + '"}},{"question":{"opt":"opt","Gender":"' + Gender
            + '"}},{"question":{"opt":"ri","Best contact time":"' + BestContactTime
            + '"}},{"question":{"opt":"ri","Best contact method":"' + BestContactMethod
            + '"}},{"question":{"opt":"ri","Emergency contact name":"' + EmergencyContactName
            + '"}},{"question":{"opt":"ri","Emergency contact phone":"' + EmergencyContactPhone
            + '"}},{"question":{"opt":"ri","Emergency contact relationship":"' + EmergencyContactRelationship
            + '"}},{"question":{"opt":"ri","Calling for":"' + CallingForYourselfOrSomeone
            + '"}},{"question":{"opt":"ri","Name of claimant (if calling for someone else)":"' + NameOfClaimantIfCallingForSomeone
            + '"}},{"question":{"opt":"ri","Relationship to injured party":"' + RelationshipToThatPerson
            + '"}},{"question":{"opt":"ri","Deceased":"' + Deceased
            + '"}},{"question":{"opt":"ri","State deceased":"' + DeceasedState
            + '"}},{"question":{"opt":"rko","In what U.S. state does the PC currently live in?":"' + State
            + '"}},{"question":{"opt":"ri","NOTES":"' + Notes +
            
            '"}},{"question":{"opt":"ri","Jornaya Token":"' + jornayaToken  +
            '"}},{"question":{"opt":"ri","Timestamp":"' + verification_timestamp  +
            
            +'"}}]}';
        
        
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