public class BroughtonCampaignZantac
{
    @invocableMethod(label='Campaign_Zantac')
    public static void campaignZantac(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            campaignZantacFuture(clientId);
        }
    }
    
    @Future(callout=true)
    public static void campaignZantacFuture(List<Id> clientId)
    {
        try
        {
            Id currentId=clientId[0];
            System.debug(currentId);
            String result = broughtonCampaignRelayZantac(currentId);
            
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
                string emailBody = 'BroughtonCampaignZantac ' + '<br>Contact Record ID:' + currentId + '<br>' + queryFailureReason;
                string subject = 'BroughtonCampaignZantac ' + '<br>' + currentId;
                Email_Logger.LogError(subject,emailBody,email);
                
                currentClient.Salesforce_Response__c = 'failure';
                update currentClient;
            }
            else
            {
                currentClient.Salesforce_Response__c = 'success';
                update currentClient;
            }
        }
        catch(exception e)
        {
            List<String> errorEmails=new List<String>();
            errorEmails.add('exception@logicmount.com');
            errorEmails.add('hasan.ahmed@logicmount.com');
            Email_Logger.LogError('Error in BroughtonCampaignZantac - campaignZantacFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }
    
    public static String broughtonCampaignRelayZantac(Id currentId)
    {
        // Existing_Legal_Counsel field is missing
        
        list<Api_Log__c> apiLogs=new List<Api_Log__c>();
        
        Client__c currentClient = [Select Name,Phone__c,Email__c,Street__c,City__c,State__c,Zip_Code__c,Zantac_Product_Type__c,When_1st_exposed_used__c,
                                   When_last_exposed_used__c,Where_did_you_buy_product__c,How_frequently_did_you_take_Zantac__c,Type_of_treatment_received__c,
                                   Where_diagnosed_name__c,Where_diagnosed_address__c,Where_diagnosed_phone__c,Treatment_Date_s__c,Where_treated_address__c,
                                   Where_treated_phone__c,Proof_of_Use__c,What_state_used_Zantac_Most__c,Best_Contact_Time__c,Qualifier_Recording__c, PLM_IP_Address__c,IP_ADDRESS__c, 
                                   Gender__c,Type_of_Cancer_diagnosed_with__c,Diagnosed_with_any_other_cancer_before__c, lp_verification_id__c,PLM_Verification_Timestamp__c,
                                   lp_verification_id_2__c, verification_id__c, 
                                   //List_ID__c, 
                                   verification_id_2__c, Source_Verification_Timestamp__c from Client__c where id=:currentId];
        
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
        String phone=currentClient.Phone__c==Null?'9696969696':currentClient.Phone__c;
        String email=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
        String street=currentClient.Street__c==Null?'N/A':currentClient.Street__c;
        String city=currentClient.City__c==Null?'N/A':currentClient.City__c;
        String state=currentClient.State__c==Null?'LA':currentClient.State__c;
        String zip=currentClient.Zip_Code__c==Null?'N/A':currentClient.Zip_Code__c;
        
        String caseType = 'Zantac';
        String intakeSource = 'BP_LegalLeads_ZantacCPC';
        String formSubmissionDateTime = string.valueOfGmt(dateStr);
        String campaignId = '';
        
        String zantacProductType = currentClient.Zantac_Product_Type__c==Null?'N/A':currentClient.Zantac_Product_Type__c;
        String when1stUsed = currentClient.When_1st_exposed_used__c==Null?'N/A':currentClient.When_1st_exposed_used__c;
        String whenlastUsed = currentClient.When_last_exposed_used__c==Null?'N/A':currentClient.When_last_exposed_used__c;
        String wherePurchasedZantac = currentClient.Where_did_you_buy_product__c==Null?'N/A':currentClient.Where_did_you_buy_product__c;
        String howFrequentlyUseZantac = currentClient.How_frequently_did_you_take_Zantac__c==Null?'N/A':currentClient.How_frequently_did_you_take_Zantac__c;
        String treatmentType = currentClient.Type_of_treatment_received__c==Null?'N/A':currentClient.Type_of_treatment_received__c;
        String whereDiagnosedName = currentClient.Where_diagnosed_name__c==Null?'N/A':currentClient.Where_diagnosed_name__c;
        String whereDiagnosedAddress = currentClient.Where_diagnosed_address__c==Null?'N/A':currentClient.Where_diagnosed_address__c;
        String whereDiagnosedPhone = currentClient.Where_diagnosed_phone__c==Null?'N/A':currentClient.Where_diagnosed_phone__c;
        String treatmentDate = currentClient.Treatment_Date_s__c==Null?'N/A':currentClient.Treatment_Date_s__c;
        String whereTreatedAddress = currentClient.Where_treated_address__c==Null?'N/A':currentClient.Where_treated_address__c;
        String whereTreatedPhone = currentClient.Where_treated_phone__c==Null?'N/A':currentClient.Where_treated_phone__c;
        String proofOfUse = currentClient.Proof_of_Use__c==Null?'N/A':currentClient.Proof_of_Use__c;
        String residentStateDuringUsage = currentClient.What_state_used_Zantac_Most__c==Null?'N/A':currentClient.What_state_used_Zantac_Most__c;
        String bestContactTime1 = currentClient.Best_Contact_Time__c==Null?'N/A':currentClient.Best_Contact_Time__c;
        String callRecordingLink = currentClient.Qualifier_Recording__c==Null?'N/A':currentClient.Qualifier_Recording__c;
        String gender = currentClient.Gender__c==Null?'N/A':currentClient.Gender__c;
        Boolean warmTransfer = true; 
        //   Field Existing_Legal_Counsel is not present in ZOHO so I used a dummy value for this variable.
        
        String alreadyRepresented = 'N/A';
        
        String typeofCancer = currentClient.Type_of_Cancer_diagnosed_with__c==Null?'N?A':currentClient.Type_of_Cancer_diagnosed_with__c;
        String diagnosedwith = currentClient.Diagnosed_with_any_other_cancer_before__c==Null?'N/A':currentClient.Diagnosed_with_any_other_cancer_before__c;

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

    //     if (trustedFormUrl == null) {
    //         currentClient.Salesforce_Response__c = 'No trusted form (verification 1)';
    //         return 'Error: No trusted form (verification 1)';
    //     }
    //    if (jornayaToken == null || jornayaToken == 'Jornaya Goes Here') {
    //         if (jornayaToken == null) {
    //             currentClient.Salesforce_Response__c = 'No Jornaya (verification 2)';
    //             // return 'Error: No Jornaya (verification 2)';
    //         }
    //         // return 'Error: Jornaya (verification 2) was not generated correctly.';
    //         System.debug('Error: Jornaya (verification 2) was not generated correctly.');
    //     }
    //    if (verification_timestamp == null && currentClient.Phone__c != null) {
    //         currentClient.Salesforce_Response__c = 'No timestamp- please notice IT';
    //         return 'Error: No timestamp';
    //     }
    //     if (IPaddress == null) {
    //         currentClient.Salesforce_Response__c = 'No IP address - please notice IT';
    //         return 'Error: No IP address';
    //     }
        
        
        String docBody = '{"token":"'+token+'","firstName":"'+firstname+'","lastName":"'+lastname+'","phone":"'+phone+'","ipAddress":"'+IPaddress+
            '","email":"'+email+'","street":"'+street+'","city":"'+city+'","state":"'+state+'","zip":"'+zip+'","formCertURL":"'+trustedFormURL+'","warmTransfer":'+warmTransfer+
            ',"questions":[{"question":{"opt":"opt","Zantac Product Type":"'+ 
            zantacProductType + '"}},{"question":{"opt":"opt","When 1st Used?":"' + when1stUsed + '"}},{"question":{"opt":"opt","When last Used?":"' + whenlastUsed +
            '"}},{"question":{"opt":"opt","Where Purchased Zantac?":"' + wherePurchasedZantac + '"}},{"question":{"opt":"opt","How Frequently Use Zantac?":"' + howFrequentlyUseZantac + 
            '"}},{"question":{"opt":"opt","Treatment Type?":"' + treatmentType + '"}},{"question":{"opt":"opt","Where Diagnosed Name?":"' + whereDiagnosedName + '"}},{"question":{"opt":"opt","Where Diagnosed Address":"'
            + whereDiagnosedAddress + '"}},{"question":{"opt":"opt","Where Diagnosed Phone?":"' + whereDiagnosedPhone + '"}},{"question":{"opt":"opt","Treatment Date?":"' + treatmentDate + 
            '"}},{"question":{"opt":"opt","Where Treated Address?":"' + whereTreatedAddress + '"}},{"question":{"opt":"opt","Where Treated Phone?":"' + whereTreatedPhone + 
            '"}},{"question":{"opt":"opt","Proof Of Use?":"' + proofOfUse + '"}},{"question":{"opt":"opt","Resident State During Usage?":"' + residentStateDuringUsage + 
            '"}},{"question":{"opt":"opt","Best Contact Time #1?":"' + bestContactTime1 + '"}},{"question":{"opt":"opt","Call Recording Link?":"' + callRecordingLink
            +'"}},{"question":{"opt":"opt","Gender":"' + gender + '"}},{"question":{"opt":"opt","Already Represented?":"' + alreadyRepresented + '"}},{"question":{"opt":"opt","Type of Cancer?":"' + typeofCancer
            +'"}},{"question":{"opt":"opt","Diagnosed with any other cancer before this cancer?":"' + diagnosedwith +
            
            '"}},{"question":{"opt":"ri","Jornaya Token":"' + jornayaToken  +
            '"}},{"question":{"opt":"ri","Timestamp":"' + verification_timestamp  +
            
            
            '"}}],"caseType":"'+caseType+'","intakeSource":"'
            +intakeSource+'","campaignId":"'+campaignId+'","formSubmissionDateTime":"'+formSubmissionDateTime+'"}';
        
        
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
            if(apiLogs.size()>0)
            {
                insert apiLogs;
            }
            return 'success';
        }
    }
}