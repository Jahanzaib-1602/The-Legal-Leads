public class PhillipsLawMva
{
    @invocableMethod(label='Phillips_Campaign_Mva')
    public static void campaignPhillips(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            campaignPhillipsMvaFuture(clientId);
        }
    }
    
    @Future(callout=true)
    public static void campaignPhillipsMvaFuture(List<Id> clientId)
    {
        try
        {
            Id currentId=clientId[0];
            System.debug(currentId);
            String result = campaignPhillipsMva(currentId);
            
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
                System.debug('some error from our function: campaignPhillipsMva');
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
                string emailBody = 'campaignPhillipsMva ' + '<br>Contact Record ID:' + currentId + '<br>' + queryFailureReason;
                string subject = 'campaignPhillipsMva ' + '<br>' + currentId;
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
            Email_Logger.LogError('Error in PHILLIPS LAW MVA - campaignPhillips','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }
    
    public static String campaignPhillipsMva(Id currentId)
    {

        list<Api_Log__c> apiLogs=new List<Api_Log__c>();
        
        Client__c currentClient = [Select Name, Gender__c, Birth_Date__c, Age_at_Diagnosis__c, Phone__c, Mobile__c, Email__c, Alternative_Contact_Email__c, 
        Street__c, City__c, State__c, Zip_Code__c, Best_Contact_Time__c, Best_Contact_Method__c, Emergency_contact_name__c, Emergency_contact_phone__c, 
        Emergency_contact_relationship__c, Type_of_Personal_Injury__c, Date_of_Accident__c, Location_and_Time_of_Accident__c, State_of_Accident__c, Brief_Description_of_Accident__c,
        Who_was_at_fault__c, Was_your_vehicle_operable_or_inoperable__c, Was_anyone_issued_a_citation_at_scene__c, Driver_or_Passenger__c, Transported_by_an_ambulance__c,
        Transported_to_a_Hospital__c, Injury_Description__c, Medical_Treatment__c, Description_of_Treatment_Received__c, Number_of_people_in_your_car__c, People_in_your_car_injured__c, 
        Informed_insurance_of_injuries__c, Are_you_insured__c, Have_you_filed_claim__c, Insurance_company_name__c, How_much_in_car_damage_for_your_car__c, Other_driver_vehicle_description__c,
        Other_Driver_Insured__c, Other_driver_insurance_company__c, Police_Report_Filed__c, Do_you_have_witnesses__c, Have_pictures__c, Notes__c,Verification_ID__c,Verification_ID_2__c,PLM_verification_timestamp__c,PLM_IP_Address__c from Client__c where id=:currentId];
        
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
        
        String caseType = 'Auto (AA)';
        String webSource = 'Legal Leads';
        String formSubmissionDateTime = string.valueOfGmt(dateStr);
        String intakeStatus = 'New Lead';
        String Marketing_Source = 'Lead Gen';
        
        // Lead Contact Info
        String firstName=fName==Null?'N/A':fName;
        String lastName=lName==Null?'N/A':lName;
        String phone=currentClient.Phone__c==Null?'0000000000':currentClient.Phone__c;
        String email=currentClient.Email__c==Null?'noemail@noemail.com':currentClient.Email__c;
        String alternativeEmail=currentClient.Alternative_Contact_Email__c==Null?'':currentClient.Alternative_Contact_Email__c;
        String birthDate=currentClient.Birth_Date__c==Null?'MM/DD/YYYY':currentClient.Birth_Date__c;
        String street=currentClient.Street__c==Null?'N/A':currentClient.Street__c;
        String city=currentClient.City__c==Null?'N/A':currentClient.City__c;
        String state=currentClient.State__c==Null?'N/A':currentClient.State__c;
       	String zip=currentClient.Zip_Code__c==Null?'N/A':currentClient.Zip_Code__c;
        String ageAtDiagnosis = String.valueOf(currentClient.Age_at_Diagnosis__c) == Null?'N/A':String.valueOf(currentClient.Age_at_Diagnosis__c);
        String mobile = currentClient.Mobile__c == Null?'N/A':currentClient.Mobile__c;
        String gender = currentClient.Gender__c == Null?'N/A':currentClient.Gender__c;
        
        // Lead Info
        String emergencyContactName=currentClient.Emergency_contact_name__c==Null?'N/A':currentClient.Emergency_contact_name__c;
		String emergencyContactPhone=currentClient.Emergency_contact_phone__c==Null?'N/A':currentClient.Emergency_contact_phone__c;       
		String emergencyContactRelationship=currentClient.Emergency_contact_relationship__c==Null?'N/A':currentClient.Emergency_contact_relationship__c;  
        String bestContactTime = currentClient.Best_Contact_Time__c == Null?'N/A':currentClient.Best_Contact_Time__c;
        String Method_of_Contact = currentClient.Best_Contact_Method__c == Null?'E-Mail':currentClient.Best_Contact_Method__c;
        String typeofPersonalInjury = currentClient.Type_of_Personal_Injury__c == Null?'N/A':currentClient.Type_of_Personal_Injury__c;
        String incidentDate = currentClient.Date_of_Accident__c == Null?'N/A':currentClient.Date_of_Accident__c;
        String locationandTimeofAccident = currentClient.Location_and_Time_of_Accident__c == Null?'N/A':currentClient.Location_and_Time_of_Accident__c;
        String caseState = currentClient.State_of_Accident__c == Null?'N/A':currentClient.State_of_Accident__c;
        String briefDescriptionofAccident = currentClient.Brief_Description_of_Accident__c == Null?'N/A':currentClient.Brief_Description_of_Accident__c;
        String whoWasAtfault = currentClient.Who_was_at_fault__c == Null?'N/A':currentClient.Who_was_at_fault__c;
        String wasYourVehicleOperableOrInoperable = currentClient.Was_your_vehicle_operable_or_inoperable__c == Null?'N/A':currentClient.Was_your_vehicle_operable_or_inoperable__c;
        String wasAnyoneIssuedACitationAtScene = currentClient.Was_anyone_issued_a_citation_at_scene__c == Null?'N/A':currentClient.Was_anyone_issued_a_citation_at_scene__c;
        
        // Intake Specific Info

        String driverOrPassenger = currentClient.Driver_or_Passenger__c == Null?'N/A':currentClient.Driver_or_Passenger__c;
        String transportedByAnAmbulance = currentClient.Transported_by_an_ambulance__c == Null?'N/A':currentClient.Transported_by_an_ambulance__c;
        String transportedToAHospital = currentClient.Transported_to_a_Hospital__c == Null?'N/A':currentClient.Transported_to_a_Hospital__c;
        String injuryDescription = currentClient.Injury_Description__c == Null?'N/A': currentClient.Injury_Description__c;
        String medicalTreatment = currentClient.Medical_Treatment__c == Null?'N/A': currentClient.Medical_Treatment__c;
        String descriptionofTreatmentReceived = currentClient.Description_of_Treatment_Received__c == Null?'N/A': currentClient.Description_of_Treatment_Received__c;
        String numberOfPeopleInYourCar = String.valueOf(currentClient.Number_of_people_in_your_car__c) == Null?'N/A':String.valueOf(currentClient.Number_of_people_in_your_car__c);
        String peopleInYourCarInjured = currentClient.People_in_your_car_injured__c == Null?'N/A':currentClient.People_in_your_car_injured__c;
        String informedInsuranceOfInjuries = currentClient.Informed_insurance_of_injuries__c == Null?'N/A':currentClient.Informed_insurance_of_injuries__c;
        String areYouInsured = currentClient.Are_you_insured__c == Null?'N/A':currentClient.Are_you_insured__c;
        String haveYouFiledClaim = currentClient.Have_you_filed_claim__c == Null?'N/A':currentClient.Have_you_filed_claim__c;
        String insuranceCompanyName = currentClient.Insurance_company_name__c == Null?'N/A':currentClient.Insurance_company_name__c;
        String howMuchInCarDamageForYourCar = currentClient.How_much_in_car_damage_for_your_car__c == Null?'N/A':currentClient.How_much_in_car_damage_for_your_car__c;
        String otherDriverVehicleDescription = currentClient.Other_driver_vehicle_description__c == Null?'N/A':currentClient.Other_driver_vehicle_description__c;
        String otherDriverInsuranceCompany = currentClient.Other_driver_insurance_company__c == Null?'N/A':currentClient.Other_driver_insurance_company__c;
        String policeReportFiled = currentClient.Police_Report_Filed__c == Null?'N/A':currentClient.Police_Report_Filed__c;
        String doYouHaveWitnesses = currentClient.Do_you_have_witnesses__c == Null?'N/A':currentClient.Do_you_have_witnesses__c;
        String havePictures = currentClient.Have_pictures__c == Null?'N/A':currentClient.Have_pictures__c;
        String otherDriverInsured = currentClient.Other_Driver_Insured__c == Null?'N/A':currentClient.Other_Driver_Insured__c;
		String notes = currentClient.Notes__c==Null?'N/A':currentClient.Notes__c;

		//Boolean warmTransfer = true; 

        // PLM Verification Info
        String trustedFormURL = currentClient.Verification_ID__c==Null?'N/A':currentClient.Verification_ID__c;
        String jornayaToken = currentClient.Verification_ID_2__c==Null?'N/A':currentClient.Verification_ID_2__c;
        Datetime verification_timestamp = currentClient.PLM_verification_timestamp__c;
       	String IPaddress = currentClient.PLM_IP_Address__c;

        if (trustedFormUrl == null) {
            currentClient.Salesforce_Response__c = 'No trusted form (verification 1)';
            return 'Error: No trusted form (verification 1)';
        }
        if (jornayaToken == null || jornayaToken == 'Jornaya Goes Here') {
            if (jornayaToken == null) {
                currentClient.Salesforce_Response__c = 'No Jornaya (verification 2)';
            }
            System.debug('Error: Jornaya (verification 2) was not generated correctly.');
        }
        
		String description = 'Alternative Email:'+ alternativeEmail + '/n' + 'Birth Date:'+ birthDate + '/n' + 'Street:'+ street + '/n' + 'City:'+ city + '/n' + 'State:'+ state + '/n' + 'Zip:'+ zip + '/n' + 'Age of Diagnosis:'+ ageAtDiagnosis + 
        '/n' + 'Mobile:'+ mobile + '/n' + 'Emergency Contact Name:'+ emergencyContactName + '/n' + 'Emergency Contact Phone:'+ emergencyContactPhone + '/n' + 'Emergency Contact Name:'+ emergencyContactName + '/n' + 
        'Emergency Contact Relationship:' + emergencyContactRelationship + '/n' + 'Gender:'+ gender + '/n' + 'Best Contact Time:'+ bestContactTime + '/n' + 'Method Of Contact:'+ Method_of_Contact + '/n' + 'Type of personal injury?:'+ typeofPersonalInjury + '/n' + 'Incident Date:'+ incidentDate + '/n'
        + 'Location And Time Of Accident:'+ locationandTimeofAccident + '/n' + 'Case State:'+ caseState + '/n' + 'Brief Description of the accident:' + briefDescriptionofAccident + '/n' + 'Who was at fault:'+ whoWasAtfault +
        '/n' + 'Was your vehicle operable or inoperable:'+ wasYourVehicleOperableOrInoperable + '/n' + 'Was anyone issued at citation at scene:'+ wasAnyoneIssuedACitationAtScene + '/n' + 'Marketing Source:'+ Marketing_Source + '/n' + 'Driver or passenger?:'+ driverOrPassenger + '/n' + 'Transpoerted by an ambulance?:'+ transportedByAnAmbulance + '/n' + 'Transported to a hospital?:'+ transportedToAHospital +
        '/n' + 'Injury Description:'+ injuryDescription + '/n' + 'Medical Treatment:'+ medicalTreatment + '/n' + 'Description of treatment received:'+ descriptionofTreatmentReceived + '/n' + 'Number of people in your car:'+ numberOfPeopleInYourCar + '/n'
        + 'People in your car injured?:'+ peopleInYourCarInjured + '/n' + 'Informed Insurance of injuries:'+ informedInsuranceOfInjuries + '/n' + 'Are you insured?:'+ areYouInsured + '/n' + 'Have you filed claim?:'+ haveYouFiledClaim + '/n'
        + 'Insurance company name?:' + insuranceCompanyName + '/n' + 'How much in car damage for you car?:'+ howMuchInCarDamageForYourCar + '/n' + 'Other driver vehicle description:'+ otherDriverVehicleDescription + '/n' + 'Other Deiver Insured:'+ otherDriverInsured + '/n'
        + 'Other driver insurance company:'+ otherDriverInsuranceCompany + '/n' + 'Police report filed?:'+ policeReportFiled + '/n' + 'Do you have any witness?:'+ doYouHaveWitnesses + '/n' + 'Do you have pictures?:'+ havePictures + '/n'
        + 'Notes?:'+ notes + '/n' + 'Trusted Form URL' + trustedFormURL + '/n' + 'Jornaya Token' + jornayaToken + '/n' + 'Verfication TimeStamp' + verification_timestamp + '/n' + 'IP address' + IPaddress;
        
        System.debug('description is' + description);
        
        String docBody = '{"firstName":"'+firstName+'","lastName":"'+lastName+'","email":"'+email+'","phone":"'+phone+'","caseType":"'+caseType+
        '","caseState":"'+caseState+'","websource":"'+webSource+'","intakeStatus":"'+intakeStatus+'","incidentDate":"'+incidentDate+'","Marketing_Source":"'+Marketing_Source+'","description":"'+description+'"}';
        
        //String docBody = '{"firstName":"'+firstName+'","lastName":"'+lastName+'","email":"'+email+'","phone":"'+phone+'","caseType":"'+caseType+
        //'","caseState":"'+caseState+'","websource":"'+webSource+'","intakeStatus":"'+intakeStatus+'","incidentDate":"'+incidentDate+'","Marketing_Source":"'+Marketing_Source+'"}';
       
        System.debug(docBody);

        String apiURL = ' https://ping.expressmarketinginc.com/beta/PhillipsLawRelay/post/';
        
        Map<String,String> pHeader = new Map<String,String>();
        
        pHeader.put('content-type','application/json');
        pHeader.put('Authorization','zkpF4j//GREENnUrleH4l3jf7039');
        
        ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(apiURL,'POST',docBody,pHeader);
        apiLogs.add(getApiCall.apiLog);

        System.debug(getApiCall);
        
        String apiSuccess;
        String apiResponseBody = getApiCall.responseBody;
        System.debug(apiResponseBody);
        
        if(getApiCall==null)
        {	
            System.debug('Here in getApiCall null');
            return 'Error: PHILLIPS LAW MVA API Error. Unknown Error. Contact Record ID: ' + currentId;
        }
        if(apiResponseBody.contains('errorCode'))
        {
            System.debug('Here in getApiCall errorCode');
            if(apiLogs.size()>0)
            {
                insert apiLogs;
            }
            return 'Error: PHILLIPS LAW MVA API Error. errorCode Received. Contact Record ID: ' + currentId + ' ' + apiResponseBody;
        }
        if(!apiResponseBody.contains('success'))
        {
            System.debug('Here in getApiCall success');
			Map<String, Object> outerMap = (Map<String, Object>) JSON.deserializeUntyped(apiResponseBody);
            String infoJson = (String) outerMap.get('info');
            Map<String, Object> innerMap = (Map<String, Object>) JSON.deserializeUntyped(infoJson);
            String intakeId = (String) innerMap.get('intakeId');
            System.debug('Intake Id : ' + intakeId);
            
            currentClient.Salesforce_Response__c = intakeId;
            update currentClient;
            return 'success';
        }
        apiSuccess = 'false';
        if(apiSuccess!='true' || apiSuccess!='True')
        {
            if(apiLogs.size()>0)
            {	
                insert apiLogs;
            }
            return 'Error: PHILLIPS LAW MVA API Error. \"success\" value is not true. Contact Record ID: ' + currentId + ' ' + apiResponseBody;
        }
		return 'success'; 
    } 
}