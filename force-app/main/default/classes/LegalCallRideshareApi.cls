public class LegalCallRideshareApi {

    @invocableMethod(label='LEGAL_CALL_RIDESHARE_API' description='This method will return the Legal Call API response')
    public static void campaignLegalLawRideshare(List<Id> clientIds) {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            campaignLegalLawRideshareFuture(clientIds);
        }
    }

    @future(callout=true)
    public static void campaignLegalLawRideshareFuture(List<Id> clientIds) {
        try{
            Id clientId = clientIds[0];
            String result = legalLawCampaignRelayRideshare(clientId);
            System.debug('Result is : ' + result);
        }
        catch(Exception e){
            System.debug('Error in campaignLegalLawRideshareFuture: ' + e.getMessage());
        }
    }

    public static String legalLawCampaignRelayRideshare(Id currentId) {
        list<Api_Log__c> apilogs = new list<Api_Log__c>();

        Client__c currentClient = [SELECT First_Name__c, Last_Name__c, Phone__c, 
        Email__c, DOB_Of_Caller__c, Street__c, City__c, State__c, Zip_Code__c, 
        Date_of_incident__c, Verification_ID__c FROM Client__c WHERE Id = :currentId LIMIT 1];
        
        // Set Data
        String firstName = currentClient.First_Name__c == null ? 'N/A' : currentClient.First_Name__c;
        String lastName = currentClient.Last_Name__c == null ? 'N/A' : currentClient.Last_Name__c;
        String phone = currentClient.Phone__c == null ? 'N/A' : currentClient.Phone__c;
        String email = currentClient.Email__c == null ? 'N/A' : currentClient.Email__c;
        Date dob = currentClient.DOB_Of_Caller__c == null ? null : currentClient.DOB_Of_Caller__c;
        String street = currentClient.Street__c == null ? 'N/A' : currentClient.Street__c;
        String city = currentClient.City__c == null ? 'N/A' : currentClient.City__c;
        String state = currentClient.State__c == null ? 'N/A' : currentClient.State__c;
        String zipCode = currentClient.Zip_Code__c == null ? 'N/A' : currentClient.Zip_Code__c;
        Date dateOfIncident = currentClient.Date_of_incident__c == null ? null : currentClient.Date_of_incident__c;
        String tfFormId = currentClient.Verification_ID__c == null ? 'N/A' : currentClient.Verification_ID__c;
        
        // Json Payload build
        Map<String, Object> payloadMap = new Map<String, Object>();
        payloadMap.put('Contact First Name', firstName);
        payloadMap.put('Contact Last Name', lastName);
        payloadMap.put('Phone Number', phone);
        payloadMap.put('Email', email);
        payloadMap.put('DOB', dob);
        payloadMap.put('Mailing Address', street);
        payloadMap.put('City', city);
        payloadMap.put('State', state);
        payloadMap.put('Zip Code', zipCode);
        payloadMap.put('Date of Incident', dateOfIncident);
        payloadMap.put('Trusted Form ID', tfFormId);

        String jsonPayload = JSON.serialize(payloadMap);
        System.debug('Json Payload is : ' + jsonPayload);

    	String endpoint = 'https://hooks.zapier.com/hooks/catch/3977086/2r8csoq/';

        Map<String, String> headers = new Map<String, String>();
        headers.put('Content-Type', 'application/json');
        headers.put('Accept', 'application/json');

        try {
            ApiCaller.ApiResponse getApiCall = ApiCaller.apiCall(endpoint, 'POST', jsonPayload, headers);
            apilogs.add(getApiCall.apiLog);
            
            String response = getApiCall.responseBody;
            System.debug('Response is : ' + response);
            
            Map<String, Object> parsedResponse = (Map<String, Object>) JSON.deserializeUntyped(response);
            
            // Access the values from the parsed response
            String success = (String) parsedResponse.get('status');
            String message = (String) parsedResponse.get('message');
            String leadId = (String) parsedResponse.get('id');
            String error = (String) parsedResponse.get('error');
            
            System.debug('Response success is : ' + success);
            System.debug('Response leadId is : ' + leadId);
            
            if(success == 'success'){
                currentClient.Salesforce_Response__c = leadId;
                update currentClient;
            }
            else{
                currentClient.Salesforce_Response__c = 'Error - contact IT: ' + error;
                update currentClient;
            }
            insert apiLogs;
            return response;
        }
        catch(Exception e){
            currentClient.Salesforce_Response__c = 'Error - contact IT';
            update currentClient;
            insert apiLogs;
            System.debug('Error in campaignLegalCallRideshare: ' + e.getMessage());
            return 'Error - contact IT';
        }
    }
}