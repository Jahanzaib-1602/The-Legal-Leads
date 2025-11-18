public class BroughtonCampaignHairProducts
{
    @invocableMethod(label='Campaign_HairProducts')
    public static void campaignHairProducts(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            campaignHairProductsFuture(clientId);
        }
    }
    
    @Future(callout=true)
    public static void campaignHairProductsFuture(List<Id> clientId)
    {
        try
        {
            Id currentId=clientId[0];
            System.debug(currentId);
            String result = broughtonCampaignRelayHairProducts(currentId);
            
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
                System.debug('some error from our function: broughtonCampaignRelayHairProducts');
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
                string emailBody = 'BroughtonCampaignHairProducts ' + '<br>Contact Record ID:' + currentId + '<br>' + queryFailureReason;
                string subject = 'BroughtonCampaignHairProducts ' + '<br>' + currentId;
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
            // errorEmails.add('exception@logicmount.com');
            // errorEmails.add('hasan.ahmed@logicmount.com');
            errorEmails.add('anastasia.s@peeklogic.com');
            Email_Logger.LogError('Error in BroughtonCampaignHairProducts - campaignHairProductsFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }
    
    public static String broughtonCampaignRelayHairProducts(Id currentId)
    {
        // Existing_Legal_Counsel field is missing
        
        list<Api_Log__c> apiLogs=new List<Api_Log__c>();
        
        Client__c currentClient = [Select Name,Phone__c,Email__c,Street__c,City__c,State__c,Zip_Code__c, PLM_IP_Address__c,IP_ADDRESS__c, State_of_Diagnosis__c, 
                                   Type_of_treatment_received__c,Deceased__c,Birth_Date__c,Calling_for_yourself_or_someone_else__c,When_did_you_know_causes_cancer__c, PLM_Verification_Timestamp__c,
                                   Where_diagnosed_name__c,Where_diagnosed_address__c,Where_diagnosed_phone__c,Treatment_Date_s__c,Where_treated_address__c,How_did_you_know_causes_cancer__c,
                                   Where_treated_phone__c,Best_Contact_Time__c,Best_Contact_Method__c,Qualifier_Recording__c,Name_of_Claimant_if_calling_for_someone__c,State_Diagnosed__c,
                                   Emergency_contact_name__c,Emergency_contact_relationship__c,Emergency_contact_phone__c,Date_Deceased__c,Deceased_State__c,Deceased_City__c,Name_of_Medical_Provider_Doctor__c,
                                   Months_of_year_used__c,Did_you_use_product_in_any_other_states__c,List_of_Hair_Products_Used__c,Where_was_the_product_used__c,State_Diagnosed_In__c,
                                   How_long_did_each_application_take__c,Current_status_of_cancer__c,Do_Any_of_the_Following_Apply__c,City_Diagnosed_in__c,Where_treated_name__c, Product_Type__c, 
                                   Where_did_you_buy_product__c,Exposed_at_home_work_or_both__c,When_1st_exposed_used__c,How_often_did_you_use_this_product__c, Source_Verification_Timestamp__c,
                                   In_what_state_were_you_1st_exposed_to__c,Claimant_Age_At_Diagnosis__c,Gender__c,Type_of_Cancer_Diagnosed_with_Hair_Produ__c,When_last_exposed_used__c, Diagnosis__c, 
                                   Diagnosed_with_any_other_cancer_before__c, 
                                   //List_ID__c, 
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
        
        String token = Label.Broughton_Token;
        String firstname=fName==Null?'N/A':fName;
        String lastname=lName==Null?'N/A':lName;
        String phone=currentClient.Phone__c==Null?'0000000000':currentClient.Phone__c;
        String email=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
        String street=currentClient.Street__c==Null?'N/A':currentClient.Street__c;
        String City=currentClient.City__c==Null?'N/A':currentClient.City__c;
        String state=currentClient.State__c==Null?'LA':currentClient.State__c;
        String zip=currentClient.Zip_Code__c==Null?'N/A':currentClient.Zip_Code__c;
        String birthdate=currentClient.Birth_Date__c==Null?'01/01/1001':currentClient.Birth_Date__c;
        
        String caseType = 'Hair Relaxer';
        String intakeSource = 'BP_LegalLeads_HairRelaxer';
        String formSubmissionDateTime = string.valueOfGmt(dateStr);
        String campaignId = '';
        Boolean warmTransfer = true;

        String typeofCancerDiagnosedWith = currentClient.Diagnosis__c==Null?'N/A':currentClient.Diagnosis__c; //Change to Client__c.Diagnosis__c was Type_of_Cancer_Diagnosed_with_Hair_Produ__c
        String deceased = currentClient.Deceased__c==Null?'N/A':currentClient.Deceased__c;
        String DateDeceased = currentClient.Date_Deceased__c==Null?'01/01/1001':currentClient.Date_Deceased__c;
        String DeceasedCity = currentClient.Deceased_City__c==Null?'N/A':currentClient.Deceased_City__c;
        String DeceasedState = currentClient.Deceased_State__c==Null?'N/A':currentClient.Deceased_State__c;
        String callingFor = currentClient.Calling_for_yourself_or_someone_else__c==Null?'Myself':currentClient.Calling_for_yourself_or_someone_else__c;
        String nameofClaimant = currentClient.Name_of_Claimant_if_calling_for_someone__c==Null?'N/A':currentClient.Name_of_Claimant_if_calling_for_someone__c;
        String Emergencycontactname = currentClient.Emergency_contact_name__c==Null?'N/A':currentClient.Emergency_contact_name__c;
        String Emergencycontactrelationship = currentClient.Emergency_contact_relationship__c==Null?'N/A':currentClient.Emergency_contact_relationship__c;
        String Emergencycontactphone = currentClient.Emergency_contact_phone__c==Null?'0000000000':currentClient.Emergency_contact_phone__c;

        String ListofHairProductsUsed = currentClient.Product_Type__c==Null?'N/A':currentClient.Product_Type__c; //change to Client__c.Product_Type__c was List_of_Hair_Products_Used__c
        String whereDiagnosedAddress = currentClient.Where_diagnosed_address__c==Null?'N/A':(currentClient.Where_diagnosed_address__c).escapeJava();
        String whereDiagnosedPhone = currentClient.Where_diagnosed_phone__c==Null?'N/A':currentClient.Where_diagnosed_phone__c;
        String treatmentDate = currentClient.Treatment_Date_s__c==Null?'N/A':currentClient.Treatment_Date_s__c;
        String whereTreatedAddress = currentClient.Where_treated_address__c==Null?'N/A':(currentClient.Where_treated_address__c).escapeJava();
        String whereTreatedPhone = currentClient.Where_treated_phone__c==Null?'N/A':currentClient.Where_treated_phone__c;
        String whereDidYouBuyProduct = currentClient.Where_did_you_buy_product__c==Null?'N/A':currentClient.Where_did_you_buy_product__c;
        String Wherewastheproductused = currentClient.Where_was_the_product_used__c==Null?'N/A':currentClient.Where_was_the_product_used__c;
        String when1stexposed = currentClient.When_1st_exposed_used__c==Null?'01/01/1001':currentClient.When_1st_exposed_used__c;
        String whenlastexposed = currentClient.When_last_exposed_used__c==Null?'01/01/1001':currentClient.When_last_exposed_used__c;
        // String claimantageatdiagnosis = currentClient.Claimant_Age_At_Diagnosis__c ==Null?'':currentClient.Claimant_Age_At_Diagnosis__c;
        String claimantageatdiagnosis = currentClient.Claimant_Age_At_Diagnosis__c ==Null?'N/A':currentClient.Claimant_Age_At_Diagnosis__c;
        String Howoftendidyouusethisproduct = currentClient.How_often_did_you_use_this_product__c==Null?'N/A':currentClient.How_often_did_you_use_this_product__c;
        String bestContactTime1 = currentClient.Best_Contact_Time__c==Null?'Anytime':currentClient.Best_Contact_Time__c;
        String bestContactMethod = currentClient.Best_Contact_Method__c==Null?'No Preference':currentClient.Best_Contact_Method__c;
        String CityDiagnosedin = currentClient.City_Diagnosed_in__c==Null?'N/A':currentClient.City_Diagnosed_in__c;
        String StateDiagnosedin = currentClient.State_of_Diagnosis__c==Null?'N/A':currentClient.State_of_Diagnosis__c;//Change to Client__c.State_of_Diagnosis__c, upload field to Sandbox was State_Diagnosed_in__c
        String WhereTreatedName = currentClient.Where_treated_name__c==Null?'N/A':currentClient.Where_treated_name__c;
        String Wherediagnosedname = currentClient.Where_diagnosed_name__c==Null?'N/A':currentClient.Where_diagnosed_name__c;
        String Whendidyouknowcausescancer = currentClient.When_did_you_know_causes_cancer__c==Null?'01/01/1001':currentClient.When_did_you_know_causes_cancer__c;
        String Howdidyouknowcausescancer = currentClient.How_did_you_know_causes_cancer__c==Null?'TV':currentClient.How_did_you_know_causes_cancer__c;
        // String NameofMedicalProvider = currentClient.Name_of_Medical_Provider_Doctor__c==Null?'':currentClient.Name_of_Medical_Provider_Doctor__c;
        String NameofMedicalProvider = currentClient.Name_of_Medical_Provider_Doctor__c==Null?'N/A':currentClient.Name_of_Medical_Provider_Doctor__c;
        String gender = currentClient.Gender__c==Null?'':currentClient.Gender__c;
        
        string InjuredPartyisaMinor = 'No';
        string RelationshipToTheMinor = 'None';
        string IsAnotherAttorneyRepresentingYou = 'No';
        string HowLongUsingHairRelaxer = '5 or more years';
        string DoesUserKnowHairRelaxerBrand = 'Yes';
        string DidtheInjuredPartyUseforfiveyears = 'Yes';
        string IsTheDiagnosisBefore2005 = 'No';
        
        String alreadyRepresented = 'No';
        
       /*
        //Assign trustedFormURL and jornayaToken; Replaces w/ updated value IF old value is NULL and/or generated older than 90 days ago.
        Date date90daysago = System.today().addDays(-90);
        String trustedFormURL = (currentClient.LP_Verification_ID__c == Null || currentClient.Lead_Create_Date_Time__c <= date90daysago)?currentClient.Verification_ID__c:currentClient.LP_Verification_ID__c;
        String jornayaToken = (currentClient.LP_Verification_ID_2__c == Null || currentClient.Lead_Create_Date_Time__c <= date90daysago)?currentClient.Verification_ID_2__c:currentClient.LP_Verification_ID_2__c;
        Datetime verification_timestamp = (currentClient.Source_Verification_Timestamp__c == Null || currentClient.Lead_Create_Date_Time__c <= date90daysago)?currentClient.PLM_Verification_Timestamp__c:currentClient.Source_Verification_Timestamp__c;
        String IPaddress = (currentClient.IP_ADDRESS__c == Null || currentClient.Lead_Create_Date_Time__c <= date90daysago)?currentClient.IP_ADDRESS__c:currentClient.PLM_IP_Address__c;
         */
        
        String trustedFormURL = currentClient.Verification_ID__c;
        if (trustedFormURL == null) {
             if (currentClient.LP_Verification_ID__c != null) {
            	trustedFormURL = currentClient.LP_Verification_ID__c;
            }
            trustedFormURL = currentClient.LP_Verification_ID__c;
        }
        String jornayaToken = currentClient.Verification_ID_2__c;
        if (jornayaToken == null) {
            if (currentClient.LP_Verification_ID_2__c != null) {
            	jornayaToken = currentClient.LP_Verification_ID_2__c;
            }
        }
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

        
        String docBody = '{"token":"'+token+'","firstName":"'+firstname+'","lastName":"'+lastname+'","phone":"'+phone+'","Date of birth":"'+birthdate
            +'","email":"'+email+'","street":"'+street+'","city":"'+city+'","state":"'+state+'","zip":"'+zip
            + '","caseType":"'+caseType+ '", "formCertURL":"' +trustedFormURL+ '","intakeSource":"' + intakeSource + '","formSubmissionDateTime":"'+formSubmissionDateTime +
            '","campaignId":"'+campaignId+'","ipAddress":"' + IPaddress+'","warmTransfer":'+warmTransfer
            +',"questions":[{"question":{"opt":"ri","Deceased":"'+ deceased
            + '"}},{"question":{"opt":"ri","Calling for":"' + callingFor
            + '"}},{"question":{"opt":"ri","Name of claimant (if calling for someone else)":"' + nameofClaimant
            + '"}},{"question":{"opt":"ri","Emergency contact name":"' + Emergencycontactname
            + '"}},{"question":{"opt":"ri","Emergency contact relationship":"' + Emergencycontactrelationship
            + '"}},{"question":{"opt":"ri","Emergency contact phone":"' + Emergencycontactphone                       
            + '"}},{"question":{"opt":"rko","Type of Cancer diagnosed with?":"' + typeofCancerDiagnosedWith
            + '"}},{"question":{"opt":"rko","Where Diagnosed Address":"' + whereDiagnosedAddress
            + '"}},{"question":{"opt":"ri","Where Diagnosed Phone?":"' + whereDiagnosedPhone 
            + '"}},{"question":{"opt":"rko","Treatment Date?":"' + treatmentDate
            + '"}},{"question":{"opt":"rko","Injured Party is a Minor?":"' + InjuredPartyisaMinor
            + '"}},{"question":{"opt":"rko","Is Another Attorney Representing You?":"' + IsAnotherAttorneyRepresentingYou
            + '"}},{"question":{"opt":"rko","Relationship to the minor":"' + RelationshipToTheMinor
            + '"}},{"question":{"opt":"rko","How Long Was The Injured Party Using Hair Relaxer?":"' + HowLongUsingHairRelaxer
            + '"}},{"question":{"opt":"rko","Does the Injured Party know the Hair Relaxer Brand used?":"' + DoesUserKnowHairRelaxerBrand
            + '"}},{"question":{"opt":"rko","Did the Injured Party Use the Hair Relaxer At Least Five Years continuously before being diagnosed?":"' + DidtheInjuredPartyUseforfiveyears
            + '"}},{"question":{"opt":"rko","Is The Diagnosis before 01/01/2005?":"' + IsTheDiagnosisBefore2005
            + '"}},{"question":{"opt":"ri","Date Deceased":"' + DateDeceased
            + '"}},{"question":{"opt":"ri","Injured party physician name":"' + NameofMedicalProvider
            + '"}},{"question":{"opt":"ri","Deceased City":"' + DeceasedCity
            + '"}},{"question":{"opt":"ri","Deceased State":"' + DeceasedState
            + '"}},{"question":{"opt":"ri","Where did you buy product?":"' + whereDidYouBuyProduct
            + '"}},{"question":{"opt":"ri","Where was the product used?":"' + wherewastheproductused
            + '"}},{"question":{"opt":"ri","List of hair straightening products used":"' + ListofHairProductsUsed
            + '"}},{"question":{"opt":"ri","Best Contact Time":"' + bestContactTime1
            + '"}},{"question":{"opt":"ri","When 1st exposed?":"' + when1stexposed
            + '"}},{"question":{"opt":"ri","When last exposed?":"' + whenlastexposed
            + '"}},{"question":{"opt":"ri","Age at time of diagnosis":"' + ClaimantAgeAtDiagnosis
            + '"}},{"question":{"opt":"ri","State diagnosed":"' + StateDiagnosedin
            + '"}},{"question":{"opt":"ri","Where Diagnosed name?":"' + WhereDiagnosedName
            + '"}},{"question":{"opt":"ri","How often did you use this product?":"' + Howoftendidyouusethisproduct
            + '"}},{"question":{"opt":"ri","When did you know it causes cancer?":"' + Whendidyouknowcausescancer
            + '"}},{"question":{"opt":"ri","How did you know it causes cancer?":"' + Howdidyouknowcausescancer
            + '"}},{"question":{"opt":"ri","Best Contact Method":"' + bestContactMethod
            + '"}},{"question":{"opt":"opt","Gender?":"' + gender
            + '"}},{"question":{"opt":"rko","Already Represented?":"' + alreadyRepresented
            + 
            '"}},{"question":{"opt":"ri","Jornaya Token":"' + jornayaToken  +
            '"}},{"question":{"opt":"ri","Timestamp":"' + verification_timestamp
              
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