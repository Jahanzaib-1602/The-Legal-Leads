public class BroughtonCampaignHerniaMesh {
	@invocableMethod(label='Campaign_HerniaMesh')
    public static void campaignHerniaMesh(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            campaignHerniaMeshFuture(clientId);
        }
    }
    
    @Future(callout=true)
    public static void campaignHerniaMeshFuture(List<Id> clientId)
    {
        try
        {
            Id currentId=clientId[0];
            System.debug(currentId);
            String result = broughtonCampaignRelayHerniaMesh(currentId);
            System.debug('Result is: ' + result);
            Client__c currentClient = [Select Salesforce_Response__c from Client__c where id=:currentId];
            
            List<String> email = new List<String>{Label.Broughton_Failure_Email};
                
            boolean queryFailure = true;
            String queryFailureReason = '';
            /*
            // Test:
            if (result != null) {
                // currentClient.Salesforce_Response__c = result;
                // update currentClient;
                return;
            }
            */
            if(result==null)
            {
                System.debug('error bad response');
                System.debug('Result is null ');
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
                System.debug('some error from our function: broughtonCampaignRelayHerniaMesh');
                System.debug('Result is: ' + result);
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
                string emailBody = 'BroughtonCampaignHerniaMesh ' + '<br>Contact Record ID:' + currentId + '<br>' + queryFailureReason;
                string subject = 'BroughtonCampaignHerniaMesh ' + '<br>' + currentId;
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
            errorEmails.add('exception@logicmount.com');
            errorEmails.add('hasan.ahmed@logicmount.com');
            Email_Logger.LogError('Error in BroughtonCampaignCampL - campaignCampLFuture','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }
    
    public static String broughtonCampaignRelayHerniaMesh(Id currentId)
    {
        // Existing_Legal_Counsel field is missing
        
        list<Api_Log__c> apiLogs=new List<Api_Log__c>();
        
        Client__c currentClient = [Select
                                   Name,
                                   Gender__c,
                                   Birth_Date__c,
                                   Phone__c,
                                   Email__c,
                                   Street__c,
                                   City__c,
                                   State__c,
                                   PLM_IP_Address__c,IP_ADDRESS__c, 
                                   Zip_Code__c,
                                   Best_Contact_Time__c,
                                   Best_Contact_Method__c,
                                   Emergency_contact_name__c,
                                   Emergency_contact_phone__c,
                                   Emergency_contact_relationship__c,
                                   Calling_for_yourself_or_someone_else__c,
                                   Name_of_Claimant_if_calling_for_someone__c,
                                   Relationship_to_that_person__c,
                                   Relationship_to_the_Deceased__c,
                                   PLM_Verification_Timestamp__c,
                                   Deceased__c,
                                   Date_Deceased__c,
                                   Deceased_State__c,
                                   Copy_of_court_docs_appointing_your_rep__c,
                                   Claimants_age_at_signup__c,
                                   Type_of_hernia_corrected_with_mesh__c,
                                   Date_received_Implant__c,
                                   Implant_Manufaturer__c,
                                   Implant_Hospital_Name__c,
                                   Implant_Hospital_Address__c,
                                   Implant_Hospital_Phone__c,
                                   Name_of_Medical_Provider_Doctor__c,
                                   LC_Mesh_Complications__c,
                                   lp_verification_id__c, lp_verification_id_2__c, verification_id__c, verification_id_2__c,
                                   Type_of_Corrective_Treatment__c,
                                   How_many_surgeries_has_the_IP_had__c,
                                   Date_received_revision_or_removal__c,
                                   Corrective_Hospital_Name__c,
                                   Corrective_Hospital_Address__c,
                                   Corrective_Hospital_Phone__c,
                                   Secondary_treatment_date__c,
                                   Secondary_company_name__c,
                                   Secondary_hospital_address__c,
                                   When_last_seen_doctor_regarding_mesh__c,
                                   When_is_revision_or_removal_scheduled__c,
                                   State_of_revision_removal__c,
                                   Willing_to_provide_copy_of_med_records__c,
                                   Qualifier_Recording__c,
                                   Complication__c,
                                   Source_Verification_Timestamp__c,
                                   //List_ID__c,
                                   Notes__c
                                   from Client__c where id=:currentId];
        
        String fName = currentClient.Name.split(' ').get(0);
        System.debug(fName);
        String lName = currentClient.Name.split(' ').get(1);
        System.debug(lName);
        
        Datetime dateStr = Datetime.now();
        
        String token = Label.Broughton_Token;
        // Default Values:
        String previousSignedWithAttorney = 'No, never signed';
        String loveOneHaveSurgicalMeshImplant = 'Yes';
        String loveOneHaveHerniaMeshImplant = 'Yes';
        String whenHaveHerniaMesh = 'January 2010 or later';
 		String complicationsRelateToMesh = 'Yes';
        String daysRevision = '14 days or more';
        String SOLExpired = 'No, SOL has not expired and is not within 90 days of expiring';
        
        String firstname=fName==Null?'N/A':fName;
        String lastname=lName==Null?'N/A':lName;
        String gender = currentClient.Gender__c == null ? 'N/A' : currentClient.Gender__c;
        String dateOfBirth = currentClient.Birth_Date__c == null ? '01/01/1001' : currentClient.Birth_Date__c;
        String phone = currentClient.Phone__c == null ? '8574857492' : currentClient.Phone__c;
        String email = currentClient.Email__c == null ? 'noemail@noemail.com' : currentClient.Email__c;
        String street = currentClient.Street__c == null ? 'N/A' : currentClient.Street__c;
        String city = currentClient.City__c == null ? 'N/A' : currentClient.City__c;
        String state = currentClient.State__c == null ? 'LA' : currentClient.State__c;
        String zip = currentClient.Zip_Code__c == null ? 'N/A' : currentClient.Zip_Code__c;
        String bestContactTime1 = currentClient.Best_Contact_Time__c == null ? 'N/A' : currentClient.Best_Contact_Time__c;
        String bestContactMethod = currentClient.Best_Contact_Method__c == null ? 'N/A' : currentClient.Best_Contact_Method__c;
        // String spouseName = currentClient.Spouses_Name__c == null ? 'N/A' : currentClient.Spouses_Name__c;
        String emergencyContactName = currentClient.Emergency_contact_name__c == null ? 'N/A' : currentClient.Emergency_contact_name__c;
        String emergencyContactPhone = currentClient.Emergency_contact_phone__c == null ? 'N/A' : currentClient.Emergency_contact_phone__c;
        String emergencyContactRelationship = currentClient.Emergency_contact_relationship__c == null ? 'N/A' : currentClient.Emergency_contact_relationship__c;
        String callingForYourselfOrSomeoneElse = currentClient.Calling_for_yourself_or_someone_else__c == null ? 'N/A' : currentClient.Calling_for_yourself_or_someone_else__c;
        String nameOfClaimant = currentClient.Name_of_Claimant_if_calling_for_someone__c == null ? 'N/A' : currentClient.Name_of_Claimant_if_calling_for_someone__c;
        String relationshipToThatPerson = currentClient.Relationship_to_the_Deceased__c == null ? 'N/A' : currentClient.Relationship_to_the_Deceased__c; // change to Relationship_to_the_Deceased__c was Relationship_to_that_person__c
        String deceased = currentClient.Deceased__c == null ? 'N/A' : currentClient.Deceased__c;
        String dateDeceased = currentClient.Date_Deceased__c == null ? '01/01/1001' : currentClient.Date_Deceased__c;
        String deceasedState = currentClient.Deceased_State__c == null ? 'N/A' : currentClient.Deceased_State__c;
        String copyOfCourtDocs = currentClient.Copy_of_court_docs_appointing_your_rep__c == null ? 'N/A' : currentClient.Copy_of_court_docs_appointing_your_rep__c;
        String claimantsAge = currentClient.Claimants_age_at_signup__c == null ? 'N/A' : currentClient.Claimants_age_at_signup__c;
        String typeOfHerniaCorrectedWithMesh = currentClient.Type_of_hernia_corrected_with_mesh__c == null ? 'N/A' : currentClient.Type_of_hernia_corrected_with_mesh__c;
        String dateReceivedImplant = currentClient.Date_received_Implant__c == null ? '01/01/1001' : currentClient.Date_received_Implant__c;
        String implantManufacturer = currentClient.Implant_Manufaturer__c == null ? 'N/A' : currentClient.Implant_Manufaturer__c;
        String implantHospitalName = currentClient.Implant_Hospital_Name__c == null ? 'N/A' : currentClient.Implant_Hospital_Name__c;
        String implantHospitalAddress = currentClient.Implant_Hospital_Address__c == null ? 'N/A' : currentClient.Implant_Hospital_Address__c;
        String implantHospitalPhone = currentClient.Implant_Hospital_Phone__c == null ? 'N/A' : currentClient.Implant_Hospital_Phone__c;
        String nameOfMedicalProvider = currentClient.Name_of_Medical_Provider_Doctor__c == null ? 'N/A' : currentClient.Name_of_Medical_Provider_Doctor__c;
        String meshComplications = currentClient.LC_Mesh_Complications__c == null ? 'N/A' : currentClient.LC_Mesh_Complications__c; // change to Complication__c, was LC_Mesh_Complications__c;
        String typeOfCorrectiveTreatment = currentClient.Type_of_Corrective_Treatment__c == null ? 'N/A' : currentClient.Type_of_Corrective_Treatment__c;
        String numberOfSurgeries = currentClient.How_many_surgeries_has_the_IP_had__c == null ? 'N/A' : currentClient.How_many_surgeries_has_the_IP_had__c;
        String dateReceivedRevisionOrRemoval = currentClient.Date_received_revision_or_removal__c == null ? '01/01/1001' : currentClient.Date_received_revision_or_removal__c;
        String correctiveHospitalName = currentClient.Corrective_Hospital_Name__c == null ? 'N/A' : currentClient.Corrective_Hospital_Name__c;
        String correctiveHospitalAddress = currentClient.Corrective_Hospital_Address__c == null ? 'N/A' : currentClient.Corrective_Hospital_Address__c;
        String correctiveHospitalPhone = currentClient.Corrective_Hospital_Phone__c == null ? 'N/A' : currentClient.Corrective_Hospital_Phone__c;
        String secondaryTreatmentDate = currentClient.Secondary_treatment_date__c == null ? '01/01/1001' : currentClient.Secondary_treatment_date__c;
        String secondaryCompanyName = currentClient.Secondary_company_name__c == null ? 'N/A' : currentClient.Secondary_company_name__c;
        String secondaryHospitalAddress = currentClient.Secondary_hospital_address__c == null ? 'N/A' : currentClient.Secondary_hospital_address__c;
        String lastSeenDoctorRegardingMesh = currentClient.When_last_seen_doctor_regarding_mesh__c == null ? '01/01/1001' : String.valueOf(currentClient.When_last_seen_doctor_regarding_mesh__c);
        String revisionOrRemovalScheduled = currentClient.When_is_revision_or_removal_scheduled__c == null ? '01/01/1001' : currentClient.When_is_revision_or_removal_scheduled__c;
        String stateOfRevisionRemoval = currentClient.State_of_revision_removal__c == null ? 'N/A' : currentClient.State_of_revision_removal__c;
        String willingToProvideMedRecords = currentClient.Willing_to_provide_copy_of_med_records__c == null ? 'N/A' : currentClient.Willing_to_provide_copy_of_med_records__c;
        String qualifierRecording = currentClient.Qualifier_Recording__c == null ? 'N/A' : currentClient.Qualifier_Recording__c;

        String agentNotes = currentClient.Notes__c==Null?'N/A':currentClient.Notes__c;
		
        // TODO: Need to be decided:
        String caseType = 'Hernia Mesh';
        String intakeSource = 'BP_LegalLeads_HerniaMesh';
        String formSubmissionDateTime = string.valueOfGmt(dateStr);
        String campaignId = '';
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

        
        String docBody = '{"token":"' + token + '","firstName":"' + firstname + '","lastName":"' + lastname + '","phone":"' + phone +
            '","email":"' + email + '","street":"' + street + '","city":"' + city + '","state":"' + state + '","zip":"' + zip
            + '","caseType":"' + caseType + '", "formCertURL":"' +trustedFormURL + '","intakeSource":"' + intakeSource + '","formSubmissionDateTime":"' + formSubmissionDateTime
            +'","campaignId":"'+campaignId+'","ipAddress":"' + IPaddress +'","warmTransfer":'+warmTransfer
            + ',"questions":[{"question":{"opt":"rko","Have you previously signed documents with an attorney for this claim?":"' + previousSignedWithAttorney
            + '"}},{"question":{"opt":"rko","Did you or a loved one have a surgical mesh implanted during an operation?":"' + loveOneHaveSurgicalMeshImplant
            + '"}},{"question":{"opt":"rko","Did you or a loved one have a hernia mesh implanted?":"' + loveOneHaveHerniaMeshImplant
            + '"}},{"question":{"opt":"ri","When did the injured party have the hernia mesh implanted?":"' + whenHaveHerniaMesh
            + '"}},{"question":{"opt":"ri","What type of Hernia was corrected with this mesh implant?":"' + typeOfHerniaCorrectedWithMesh
            + '"}},{"question":{"opt":"rko","Implant date":"' + dateReceivedImplant
            + '"}},{"question":{"opt":"ri","Name of manufacturer":"' + implantManufacturer
            + '"}},{"question":{"opt":"ri","Implant hospital name":"' + implantHospitalName
            + '"}},{"question":{"opt":"ri","Implant hospital address":"' + implantHospitalAddress
            + '"}},{"question":{"opt":"ri","Implant hospital phone":"' + implantHospitalPhone
            + '"}},{"question":{"opt":"ri","Name of physician who implanted the mesh":"' + nameOfMedicalProvider            
            + '"}},{"question":{"opt":"rko","Has the injured party experienced complications or pain related to the mesh?":"' + complicationsRelateToMesh
            + '"}},{"question":{"opt":"ri","Type of complication(s) due to implant":"' + meshComplications
            + '"}},{"question":{"opt":"ri","Has the injured party undergone any of the following procedures regarding Hernia Mesh?":"' + typeOfCorrectiveTreatment            
            + '"}},{"question":{"opt":"ri","How many days after the original implant, did the injured party have a revision surgery/scheduled revision surgery?":"' + daysRevision
            + '"}},{"question":{"opt":"opt","How many revision surgeries has the injured party had?":"' + numberOfSurgeries            
            + '"}},{"question":{"opt":"ri","Revision surgery date":"' + dateReceivedRevisionOrRemoval     
            + '"}},{"question":{"opt":"ri","Revision hospital name":"' + correctiveHospitalName 
            + '"}},{"question":{"opt":"ri","Revision hospital address":"' + correctiveHospitalAddress 
            + '"}},{"question":{"opt":"ri","Revision hospital phone?":"' + correctiveHospitalPhone 
            + '"}},{"question":{"opt":"ri","Second revision date":"' + secondaryTreatmentDate
            + '"}},{"question":{"opt":"ri","Second revision hospital name":"' + secondaryCompanyName 
            + '"}},{"question":{"opt":"ri","Second revision hospital address":"' + secondaryHospitalAddress 
            + '"}},{"question":{"opt":"ri","Approximate date of last revision/removal":"' + lastSeenDoctorRegardingMesh 
            + '"}},{"question":{"opt":"rko","If revision is scheduled, date of revision surgery":"' + revisionOrRemovalScheduled 
            + '"}},{"question":{"opt":"ri","State of Revision/Removal":"' + stateOfRevisionRemoval
            + '"}},{"question":{"opt":"rko","Has the SOL expired or is it within 90 days of expiring?":"' + SOLExpired 
            + '"}},{"question":{"opt":"ri","Does PC have a copy of medical records in their possession and are they willing to provide them to the attorneys":"' + willingToProvideMedRecords 
            + '"}},{"question":{"opt":"opt","Call recording link":"' + qualifierRecording
    
            + '"}},{"question":{"opt":"ri","Jornaya Token":"' + jornayaToken  +
            '"}},{"question":{"opt":"ri","Timestamp":"' + verification_timestamp
            +'"}}]}';

        
        
        System.debug(docBody);
        
        String apiURL = Label.Broughton_ApiUrl;
        // Echo Test
        // String apiURL = 'https://ping.expressmarketinginc.com/echo/'; 
        
        Map<String,String> pHeader = new Map<String,String>();
        
        pHeader.put('content-type','application/json');
        
        ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(apiURL,'POST',docBody,pHeader);
        apiLogs.add(getApiCall.apiLog);
        
        System.debug(getApiCall);
        
        String apiSuccess;
        String apiResponseBody = getApiCall.responseBody;
        System.debug('Our response is: ' + apiResponseBody);
        /*
        // Test:
        String intakeId;
        JSONParser parser1 = JSON.createParser(apiResponseBody);
        while (parser1.nextToken() != null) {
            if ((parser1.getCurrentToken() == JSONToken.FIELD_NAME) && 
                (parser1.getText() == 'IntakeId')) {
                    parser1.nextToken();
                    intakeId = parser1.gettext();
                }
        }
        currentClient.Salesforce_Response__c = apiResponseBody;
        update currentClient;
        return apiResponseBody;
*/ 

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