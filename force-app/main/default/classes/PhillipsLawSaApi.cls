public class PhillipsLawSaApi {
@invocableMethod(label='PHILLIPS_LAW_CAMPAIGN_SA')
    public static void campaignPhillipsLaw(List<Id> clientIds) {
        if (!System.IsBatch() && !System.isFuture()) { 
            campaignPhillipsLawSaFuture(clientIds);
        }
    }

    @future(callout=true)
    public static void campaignPhillipsLawSaFuture(List<Id> clientIds) {
        try {
            Id clientId = clientIds[0];
            String result = campaignPhillipsLawSA(clientId);
            System.debug('Result: ' + result);
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
        }
    }

    public static String campaignPhillipsLawSA(Id currentId) {
        
        list<Api_Log__c> apiLogs = new List<Api_Log__c>();

        Client__c currentClient = [Select Best_Contact_Time__c, Relation_between_incident_organization__c, Location_address_where_incident_occurred__c, 
       	Relationship_between_you_and_the_abuser__c, Emergency_contact_name__c, City__c, Email__c, 
        Location_name_where_incident_occurred__c, Zip_Code__c, Phone__c, 
        Emergency_contact_relationship__c, Formal_incident_report_filed__c, Name, Type_of_proof__c, 
        Best_Contact_Method__c, State__c, Grade_level_during_first_incident__c, Name_of_abuser__c, Type_of_incident__c, 
        Type_of_location__c, Age_at_Signup__c, Abuser_s_affiliation_with_organization__c, 
        Emergency_contact_phone__c, Detailed_physical_description_of_abuser__c, 
        Age_time_frame_when_incident_occurred__c, Birth_Date__c, Relationship_to_the_Deceased__c, 
        Notes__c, Total_number_of_times_incident_occurred__c, 
        Calling_for_yourself_or_someone_else__c, Street__c, 
        Name_of_Claimant_if_calling_for_someone__c, State_Injured__c, Date_of_incident__c, Date_of_last_incident__c from Client__c where Id = :currentId];

        String caseType = 'Mass Tort - Sexual Assault';
        String webSource = 'Legal Leads';
        String status = 'New Lead';
        String marketingSource = 'Lead Gen';
        // States for PFAS
        Map<String, String> stateMap = createStateMap();

        String firstName = currentClient.Name.split(' ')[0] == Null ? 'N/A' : currentClient.Name.split(' ')[0];
        String lastName = currentClient.Name.split(' ')[1] == Null ? 'N/A' : currentClient.Name.split(' ')[1];
        String phone = currentClient.Phone__c == Null ? '0000000000' : currentClient.Phone__c;
        String email = currentClient.Email__c == Null ?  'no-email@mail.com' : currentClient.Email__c;
        String dob = currentClient.Birth_Date__c == Null ? 'N/A' : currentClient.Birth_Date__c;
        String ageSignup = String.valueOf(currentClient.Age_at_Signup__c) == Null ? 'N/A' : String.valueOf(currentClient.Age_at_Signup__c);
        String street = currentClient.Street__c == Null ? 'N/A' : currentClient.Street__c;
        String city = currentClient.City__c == Null ? 'N/A' : currentClient.City__c;
        String state = currentClient.State__c == Null ? 'N/A' : currentClient.State__c;
        String zipCode = currentClient.Zip_Code__c == Null ? 'N/A' : currentClient.Zip_Code__c;
        String bestContactTime = currentClient.Best_Contact_Time__c == Null ? 'N/A' : currentClient.Best_Contact_Time__c;
        String bestContactMethod = currentClient.Best_Contact_Method__c == Null ? 'N/A' : currentClient.Best_Contact_Method__c;
        String emergencyContactName = currentClient.Emergency_contact_name__c == Null ? 'N/A' : currentClient.Emergency_contact_name__c;
        String emergencyContactPhone = currentClient.Emergency_contact_phone__c == Null ? 'N/A' : currentClient.Emergency_contact_phone__c;
        String emergencyContactRelationship = currentClient.Emergency_contact_relationship__c == Null ? 'N/A' : currentClient.Emergency_contact_relationship__c;

        // Lead Information
        String callingForWho = currentClient.Calling_for_yourself_or_someone_else__c == Null ? 'N/A' : currentClient.Calling_for_yourself_or_someone_else__c;
        String nameOfClaimant = currentClient.Name_of_Claimant_if_calling_for_someone__c == Null ? 'N/A' : currentClient.Name_of_Claimant_if_calling_for_someone__c;
        String titleOfFiduciary = currentClient.Relationship_to_the_Deceased__c == Null ? 'N/A' : currentClient.Relationship_to_the_Deceased__c;
        String stateExposed = currentClient.State_Injured__c == Null ? 'N/A' : currentClient.State_Injured__c;

        // Intake
        String ageOfAbuse = currentClient.Age_time_frame_when_incident_occurred__c == Null ? 'N/A' : currentClient.Age_time_frame_when_incident_occurred__c;
        String gradeLevel = currentClient.Grade_level_during_first_incident__c == Null ? 'N/A' : currentClient.Grade_level_during_first_incident__c;
        String firstAbused = String.valueOf(currentClient.Date_of_incident__c) == Null ? 'N/A' : String.valueOf(currentClient.Date_of_incident__c);
        String lastAbused = currentClient.Date_of_last_incident__c == Null ? 'N/A' : currentClient.Date_of_last_incident__c;
        String numberOfTimesAbuse = currentClient.Total_number_of_times_incident_occurred__c == Null ? 'N/A' : currentClient.Total_number_of_times_incident_occurred__c;
        String locationName = currentClient.Location_name_where_incident_occurred__c == Null ? 'N/A' : currentClient.Location_name_where_incident_occurred__c;
        String locationType = currentClient.Type_of_location__c == Null ? 'N/A' : currentClient.Type_of_location__c;
        String locationIncident = currentClient.Location_address_where_incident_occurred__c == Null ? 'N/A' : currentClient.Location_address_where_incident_occurred__c;
        String connectionOrgAbuser = currentClient.Relation_between_incident_organization__c == Null ? 'N/A' : currentClient.Relation_between_incident_organization__c;
        String proof = currentClient.Type_of_proof__c == Null ? 'N/A' : currentClient.Type_of_proof__c;
        String abuserRelationToOrg = currentClient.Abuser_s_affiliation_with_organization__c == Null ? 'N/A' : currentClient.Abuser_s_affiliation_with_organization__c;
        String relationToAbuser = currentClient.Relationship_between_you_and_the_abuser__c == Null ? 'N/A' : currentClient.Relationship_between_you_and_the_abuser__c;
        String nameOfAbuser = currentClient.Name_of_abuser__c == Null ? 'N/A' : currentClient.Name_of_abuser__c;
        String abuserDescription = currentClient.Detailed_physical_description_of_abuser__c == Null ? 'N/A' : currentClient.Detailed_physical_description_of_abuser__c;
        String testimony = currentClient.Type_of_incident__c == Null ? 'N/A' : currentClient.Type_of_incident__c;
        String formalReport = currentClient.Formal_incident_report_filed__c == Null ? 'N/A' : currentClient.Formal_incident_report_filed__c;

        String notes = currentClient.Notes__c == Null ? 'N/A' : currentClient.Notes__c;

        // Build the Payload for the Lead
        // Additional Information and Notes
        Map<String, Object> detailsMap = new Map<String, Object>();

        // Details
        detailsMap.put('dob', dob);
        detailsMap.put('ageAtSignUp', ageSignup);
        detailsMap.put('address', street);
        detailsMap.put('city', city);
        detailsMap.put('state', state);
        detailsMap.put('zip', zipCode);
        detailsMap.put('bestContaxtTime', bestContactTime);
        detailsMap.put('bestContactMethod', bestContactMethod);
        detailsMap.put('emergencyContactName', emergencyContactName);
        detailsMap.put('emergencyContactPhone', emergencyContactPhone);
        detailsMap.put('emergencyContactRelation', emergencyContactRelationship);
        detailsMap.put('callingForYourselfOrSomeone', callingForWho);
        detailsMap.put('nameOfClaimant', nameOfClaimant);
        detailsMap.put('fiduciary', titleOfFiduciary);
        detailsMap.put('ageDuringTimeOfIncident', ageOfAbuse);
        detailsMap.put('grade', gradeLevel);
        detailsMap.put('firstAbused', firstAbused);
        detailsMap.put('lastAbused', lastAbused);
        detailsMap.put('numberOfTimesIncidentOccured', numberOfTimesAbuse);
        detailsMap.put('locationName', locationName);
        detailsMap.put('locationType', locationType);
        detailsMap.put('locationAddress', locationIncident);
        detailsMap.put('relationToOrgAbuser', connectionOrgAbuser);
        detailsMap.put('proof', proof);
        detailsMap.put('abuserRelationShipToOrg', abuserRelationToOrg);
        detailsMap.put('relationshipToAbuser', relationToAbuser);
        detailsMap.put('abuserName', nameOfAbuser);
        detailsMap.put('detailedAbuserDescription', abuserDescription);
        detailsMap.put('typeOfAbuse', testimony);
        detailsMap.put('filedAFormalReport', formalReport);
        detailsMap.put('notes', notes);

        String detailsPayload = JSON.serialize(detailsMap);

        Map<String, Object> payloadMap = new Map<String, Object>();
        payloadMap.put('firstName', firstName);
        payloadMap.put('lastName', lastName);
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

        System.debug(jsonPayload);

        String apiEndpoint = 'https://ping.expressmarketinginc.com/beta/PhillipsLawRelay/post/';
        Map<String, String> headers = new Map<String, String>{
            'Content-Type' => 'application/json',
            'Authorization' => 'zkpF4j//GREENnUrleH4l3jf7039'
        };

        ApiCaller.ApiResponse getApiCall = ApiCaller.apiCall(apiEndpoint, 'POST', jsonPayload, headers);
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
            return 'Error: PHILLIPS LAW SA API Error. Unknown Error. Contact Record ID: ' + currentId;
        }
        
        if(apiResError == true)
        {
            System.debug('Here in getApiCall errorCode');
            if(apiLogs.size()>0)
            {
                insert apiLogs;
            }
            return 'Error: PHILLIPS LAW SA API Error. errorCode Received. Contact Record ID: ' + currentId + ' ' + apiResponseBody;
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
            return 'Error: PHILLIPS LAW SA API Error. \"success\" value is not true. Contact Record ID: ' + currentId + ' ' + apiResponseBody;
        }
        
        return 'success'; 
    }

     // creates a state map
    public static Map<String, String> createStateMap(){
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