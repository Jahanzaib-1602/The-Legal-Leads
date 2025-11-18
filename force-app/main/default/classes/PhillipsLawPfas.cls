public class PhillipsLawPfas {

    @invocableMethod(label='Phillips_Campaign_Pfas')
    public static void campaignPhillips(List<Id> clientIds)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            campaignPhillipsPfasFuture(clientIds);
        }
    }
    
    @future(callout=true)
    public static void campaignPhillipsPfasFuture(List<Id> clientIds)
    {
        try{
            Id clientId = clientIds[0];
            String result = campaignPhillipsPfas(clientId);
            System.debug('Result is : ' + result);
        }
        catch(Exception e){
            System.debug('Error in campaignPhillipsPfasFuture: ' + e.getMessage());
        }
    }
    
    public static String campaignPhillipsPfas(Id currentId)
    {

        list<Api_Log__c> apiLogs = new List<Api_Log__c>();
        // States for PFAS
        Map<String, String> stateMap = createStateMap();
        
        Client__c currentClient = [Select Phone__c, Received_Treatment__c, Best_Contact_Time__c, Where_was_the_injured_party_exposed__c, 
        Emergency_contact_relationship__c, Qualifier_Recording__c, Calling_for_yourself_or_someone_else__c, Where_diagnosed_name__c, 
        Deceased_State__c, How_long_was_IP_exposed__c, Type_of_treatment_received__c, City__c, When_last_exposed_used__c, Zip_Code__c, 
        Relationship_to_the_Deceased__c, Date_Diagnosed_Injury_Date__c, Where_treated_address__c, Where_diagnosed_phone__c, 
        Proof_of_Residency_in_Specific_ZIP_Code__c, Email__c, Gender__c, Where_diagnosed_address__c, State__c, Diagnosis__c, 
        Street__c, Name, Age_at_Signup__c, Name_of_Medical_Provider_Doctor__c, Emergency_contact_phone__c, 
        Name_of_Claimant_if_calling_for_someone__c, Emergency_contact_name__c, Birth_Date__c, Date_Deceased__c, 
        Treatment_Date_s__c, Where_treated_name__c, Age_at_Diagnosis__c, Notes__c, When_1st_exposed_used__c, Where_treated_phone__c, 
        Best_Contact_Method__c, State_of_Accident__c, State_Injured__c from Client__c where id=:currentId];
        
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
        
        String caseType = 'Mass Tort - PFAS Water Contamination';
        String webSource = 'Legal Leads';
        String status = 'New Lead';
        String marketingSource = 'Lead Gen';
        
        // Lead Contact Info
        String firstName = fName == Null ? 'N/A' : fName; // Aadded
        String lastName = lName == Null ? 'N/A' : lName; // Added
        String phone = CurrentClient.Phone__c == Null ? '0000000000' : CurrentClient.Phone__c;// Added
        String email = CurrentClient.Email__c == Null ? 'no-email@mail.com' : CurrentClient.Email__c;// Added
        String dob = CurrentClient.Birth_Date__c == Null ? 'no dob' : CurrentClient.Birth_Date__c;// Added
        String street = CurrentClient.Street__c == Null ? 'N/A' : CurrentClient.Street__c;// Added
        String city = CurrentClient.City__c == Null ? 'N/A' : CurrentClient.City__c;// Added
        String state = CurrentClient.State__c == Null ? 'N/A' : CurrentClient.State__c;// Added
        String zipCode = CurrentClient.Zip_Code__c == Null ? 'N/A' : CurrentClient.Zip_Code__c;// Added
        String bestContactTime = CurrentClient.Best_Contact_Time__c == Null ? 'N/A' : CurrentClient.Best_Contact_Time__c;// Added
        String bestContactMethod = CurrentClient.Best_Contact_Method__c == Null ? 'N/A' : CurrentClient.Best_Contact_Method__c; // Added
        String emergencyContactName = CurrentClient.Emergency_contact_name__c == Null ? 'N/A' : CurrentClient.Emergency_contact_name__c;// Added
        String emergencyContactPhone = CurrentClient.Emergency_contact_phone__c == Null ? 'N/A' : CurrentClient.Emergency_contact_phone__c;// Added
        String emergencyContactRelationship = CurrentClient.Emergency_contact_relationship__c == Null ? 'N/A' : CurrentClient.Emergency_contact_relationship__c;// Added

        // Lead Information
        String callingForWho = CurrentClient.Calling_for_yourself_or_someone_else__c == Null ? 'N/A' : CurrentClient.Calling_for_yourself_or_someone_else__c;
        String nameOfClaimant = CurrentClient.Name_of_Claimant_if_calling_for_someone__c == Null ? 'N/A' : CurrentClient.Name_of_Claimant_if_calling_for_someone__c;
        String gender = CurrentClient.Gender__c == Null ? 'N/A' : CurrentClient.Gender__c;
        String ageAtSignup = String.valueOf(CurrentClient.Age_at_Signup__c) == Null ? 'N/A' : String.valueOf(CurrentClient.Age_at_Signup__c);
        String titleOfFiduciary = CurrentClient.Relationship_to_the_Deceased__c == Null ? 'N/A' : CurrentClient.Relationship_to_the_Deceased__c;
        String dateDeceased = CurrentClient.Date_Deceased__c == Null ? 'N/A' : CurrentClient.Date_Deceased__c;
        String stateDeceased = CurrentClient.Deceased_State__c == Null ? 'N/A' : CurrentClient.Deceased_State__c;
        String stateOfAccident = currentClient.State_of_Accident__c == Null ? 'N/A' : currentClient.State_of_Accident__c;

        // Lead Intake
        String diagnosis = CurrentClient.Diagnosis__c == Null ? 'N/A' : CurrentClient.Diagnosis__c;
        String stateExposed = CurrentClient.State_Injured__c == Null ? 'N/A' : CurrentClient.State_Injured__c;
        String ageAtDiganosis = String.valueOf(CurrentClient.Age_at_Diagnosis__c) == Null ? 'N/A' : String.valueOf(CurrentClient.Age_at_Diagnosis__c);
        String injuryDate = CurrentClient.Date_Diagnosed_Injury_Date__c == Null ? 'N/A' : CurrentClient.Date_Diagnosed_Injury_Date__c; // Added
        String whereExposed = CurrentClient.Where_was_the_injured_party_exposed__c == Null ? 'N/A' : CurrentClient.Where_was_the_injured_party_exposed__c;
        String proofOfResidency = CurrentClient.Proof_of_Residency_in_Specific_ZIP_Code__c == Null ? 'N/A' : CurrentClient.Proof_of_Residency_in_Specific_ZIP_Code__c;
        String ipExposure = CurrentClient.How_long_was_IP_exposed__c == Null ? 'N/A' : CurrentClient.How_long_was_IP_exposed__c;
        String firstExposed = CurrentClient.When_1st_exposed_used__c == Null ? 'N/A' : CurrentClient.When_1st_exposed_used__c;
        String lastExposed = CurrentClient.When_last_exposed_used__c == Null ? 'N/A' : CurrentClient.When_last_exposed_used__c;
        String medicalProviderName = CurrentClient.Name_of_Medical_Provider_Doctor__c == Null ? 'N/A' : CurrentClient.Name_of_Medical_Provider_Doctor__c;
        String namePlaceOfDiagnosis = CurrentClient.Where_diagnosed_name__c == Null ? 'N/A' : CurrentClient.Where_diagnosed_name__c;
        String addressPlaceOfDiagnosis = CurrentClient.Where_diagnosed_address__c == Null ? 'N/A' : CurrentClient.Where_diagnosed_address__c;
        String phonePlaceOfDiagnosis = CurrentClient.Where_diagnosed_phone__c == Null ? '0000000000' : CurrentClient.Where_diagnosed_phone__c;
        String treatment = CurrentClient.Received_Treatment__c == Null ? 'N/A' : CurrentClient.Received_Treatment__c;
        String treatmentType = CurrentClient.Type_of_treatment_received__c == Null ? 'N/A' : CurrentClient.Type_of_treatment_received__c;
        String treatmentDate = CurrentClient.Treatment_Date_s__c == Null ? 'N/A' : CurrentClient.Treatment_Date_s__c;
        String treatedLocation = CurrentClient.Where_treated_name__c == Null ? 'N/A' : CurrentClient.Where_treated_name__c;
        String treatedAddress = CurrentClient.Where_treated_address__c == Null ? 'N/A' : CurrentClient.Where_treated_address__c;
        String treatedPhone = CurrentClient.Where_treated_phone__c == Null ? '0000000000' : CurrentClient.Where_treated_phone__c;
        String qualifierRecording = CurrentClient.Qualifier_Recording__c == Null ? 'N/A' : CurrentClient.Qualifier_Recording__c;
        
        String notes = CurrentClient.Notes__c == Null ? 'N/A' : CurrentClient.Notes__c;
        
        // Build the Payload for the Lead
        // Additional Information and Notes
        Map<String, Object> detailsMap = new Map<String, Object>();
       	detailsMap.put('birthDate', dob);
        detailsMap.put('address', street);
        detailsMap.put('city', city);
        detailsMap.put('state', state);
        detailsMap.put('zipCode', zipCode);
        detailsMap.put('bestContactTime', bestContactTime);
        detailsMap.put('emergencyContactName', emergencyContactName);
        detailsMap.put('emergencyContactPhone', emergencyContactPhone);
        detailsMap.put('emergencyContactRelationship', emergencyContactRelationship);
        detailsMap.put('callingOnBehalf', callingForWho);
        detailsMap.put('nameOfClaimant', nameOfClaimant);
        detailsMap.put('claimantGender', gender);
        detailsMap.put('ageAtSignup', ageAtSignup);
        detailsMap.put('fiduciary', titleOfFiduciary);
        detailsMap.put('dateDeceased', dateDeceased);
        detailsMap.put('stateDeceased', stateDeceased);
        detailsMap.put('diagnosis', diagnosis);
        detailsMap.put('ageAtDiganosis', ageAtDiganosis);
        detailsMap.put('locationExposed', whereExposed);
        detailsMap.put('proofOfResidencyAtZip', proofOfResidency);
        detailsMap.put('injuredPartyExposure', ipExposure);
        detailsMap.put('firstExposed', firstExposed);
        detailsMap.put('lastExposed', lastExposed);
        detailsMap.put('medicalProviderName', medicalProviderName);
        detailsMap.put('namePlaceOfDiagnosis', namePlaceOfDiagnosis);
        detailsMap.put('addressPlaceOfDiagnosis', addressPlaceOfDiagnosis);
        detailsMap.put('phonePlaceOfDiagnosis', phonePlaceOfDiagnosis);
        detailsMap.put('treatment', treatment);
        detailsMap.put('typeOfTreatment', treatmentType);
        detailsMap.put('treatmentDates', treatmentDate);
        detailsMap.put('locationTreatedAt', treatedLocation);
        detailsMap.put('addressOfLocationTreatedAt', treatedAddress);
        detailsMap.put('phoneOfLocationTreatedAt', treatedPhone);
        detailsMap.put('qualifierRecording', qualifierRecording);
        detailsMap.put('notes', notes);
        String detailsPayload = JSON.serialize(detailsMap);
        
        // Main Payload format
        Map<String, Object> payloadMap = new Map<String, Object>();
        payloadMap.put('firstName', fName);
        payloadMap.put('lastName', lName);
        payloadMap.put('email', email);
        payloadMap.put('phone', phone);
        payloadMap.put('caseType', caseType);
        // check if State is in map and return the value
        if(stateMap.containsKey(stateExposed)) {
            String stateVal = stateMap.get(stateExposed);
            payloadMap.put('caseState', stateVal);
            System.debug('FOUND>>>> ' + stateVal);
        } else {
            payloadMap.put('caseState', stateExposed);
            System.debug('State not in State Map.Put N/A');
        }
        payloadMap.put('webSource', webSource);
        payloadMap.put('intakeStatus', status);
        //payloadMap.put('incidentDate', injuryDate);
        //payloadMap.put('Method_of_Contact', bestContactMethod);
        payloadMap.put('Marketing_Source', marketingSource);
        payloadMap.put('description', detailsPayload);

        String jsonPayload = JSON.serializePretty(payloadMap);
       
        // System.debug(jsonPayload);

        String apiURL = 'https://ping.expressmarketinginc.com/beta/PhillipsLawRelay/post/';
        
        Map<String,String> pHeader = new Map<String,String>();
        
        pHeader.put('Content-Type','application/json');
        pHeader.put('Authorization','zkpF4j//GREENnUrleH4l3jf7039');
        
       	ApiCaller.ApiResponse getApiCall=ApiCaller.apiCall(apiURL,'POST',jsonPayload,pHeader);
        apiLogs.add(getApiCall.apiLog);

        // System.debug(getApiCall);
        
        String apiSuccess;
        String apiResponseBody = getApiCall.responseBody;
        
        // form JSON for api response
        Map<String, Object> apiCallJsonMap = (Map<String, Object>)JSON.deserializeUntyped(apiResponseBody);
        
        // Using error from APi call response
        Boolean apiResError = (Boolean) apiCallJsonMap.get('error');
       
        if(getApiCall == null)
        {   
            System.debug('Here in getApiCall null');
            return 'Error: PHILLIPS LAW PFAS API Error. Unknown Error. Contact Record ID: ' + currentId;
        }
        
        if(apiResError == true)
        {
            System.debug('Here in getApiCall errorCode');
            if(apiLogs.size()>0)
            {
                insert apiLogs;
            }
            return 'Error: PHILLIPS LAW PFAS API Error. errorCode Received. Contact Record ID: ' + currentId + ' ' + apiResponseBody;
        }
        
        if(apiResError == false)
        {
            System.debug('Here in getApiCall success');
            Map<String, Object> outerMap = (Map<String, Object>) JSON.deserializeUntyped(apiResponseBody);
            String infoJson = (String) outerMap.get('info');
            Map<String, Object> innerMap = (Map<String, Object>) JSON.deserializeUntyped(infoJson);
            String intakeId = (String) innerMap.get('intakeId');
            System.debug('Intake Id : ' + intakeId);
            
            currentClient.Salesforce_Response__c = intakeId;
            insert apiLogs;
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
            return 'Error: PHILLIPS LAW PFAS API Error. \"success\" value is not true. Contact Record ID: ' + currentId + ' ' + apiResponseBody;
        }
        
        return 'success'; 
    }
    
    // creates a state map
    public static Map<String, String> createStateMap()
    {
        Map<String, String> stateMap = new Map<String, String>{
            	'AL' => 'AL Alabama',
                'AK' => 'AK Alaska',
                'AZ' => 'AZ Arizona',
                'AR' => 'AR Arkansas',
                'CA' => 'CA California',
                'CO' => 'CO Colorado',
                'CT' => 'CT Connecticut',
                'DE' => 'DE Delaware',
                'FL' => 'FL Florida',
                'GA' => 'GA Georgia',
                'HI' => 'HI Hawaii',
                'ID' => 'ID Idaho',
                'IL' => 'IL Illinois',
                'IN' => 'IN Indiana',
                'IA' => 'IA Iowa',
                'KS' => 'KS Kansas',
                'KY' => 'KY Kentucky',
                'LA' => 'LA Louisiana',
                'ME' => 'ME Maine',
                'MD' => 'MD Maryland',
                'MA' => 'MA Massachusetts',
                'MI' => 'MI Michigan',
                'MN' => 'MN Minnesota',
                'MS' => 'MS Mississippi',
                'MO' => 'MO Missouri',
                'MT' => 'MT Montana',
                'NE' => 'NE Nebraska',
                'NV' => 'NV Nevada',
                'NH' => 'NH New Hampshire',
                'NJ' => 'NJ New Jersey',
                'NM' => 'NM New Mexico',
                'NY' => 'NY New York',
                'NC' => 'NC North Carolina',
                'ND' => 'ND North Dakota',
                'OH' => 'OH Ohio',
                'OK' => 'OK Oklahoma',
                'OR' => 'OR Oregon',
                'PA' => 'PA Pennsylvania',
                'RI' => 'RI Rhode Island',
                'SC' => 'SC South Carolina',
                'SD' => 'SD South Dakota',
                'TN' => 'TN Tennessee',
                'TX' => 'TX Texas',
                'UT' => 'UT Utah',
                'VT' => 'VT Vermont',
                'VA' => 'VA Virginia',
                'WA' => 'WA Washington',
                'WV' => 'WV West Virginia',
                'WI' => 'WI Wisconsin',
                'WY' => 'WY Wyoming'
                };
         return stateMap;
    }
}