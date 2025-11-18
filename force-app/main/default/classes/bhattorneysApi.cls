public class bhattorneysApi {
        public class BhattorneysApiResponse {
        public Boolean success;
        public String opportunityId;
        public String message;
    }
    
    @invocableMethod(label='BD&J_MVA')
    public static void bdjmva(List<Id> clientId)
    {
        if(System.IsBatch() == false && System.isFuture() == false)
        { 
            // make your future call here 
            bdjmvaFuture(clientId);
        }
    }
    
    @Future(callout=true)
    public static void bdjmvaFuture(List<Id> clientId)
    {
        try
        {
            Id currentId=clientId[0];
            System.debug(currentId);
            BhattorneysApiResponse result = submitLead(currentId);
            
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
            else if(result.success!=true)
            {
                System.debug('did not get success from Salesforce');
                queryFailure = true;
                queryFailureReason = 'Error: Missing Success Code.';
            }
            /*
            else if(!result.contains('success'))
            {
                System.debug('some error from our function: BD&J_MVA');
                queryFailure = true;
                queryFailureReason = 'Error: Call to Custom Function not sucess.';
            }
*/
            else if(result.success==true)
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
                string emailBody = 'BD&J MVA ' + '<br>Contact Record ID:' + currentId + '<br>' + queryFailureReason;
                string subject = 'BD&J MVA ' + '<br>' + currentId;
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
            errorEmails.add('michael.b@thelegalleads.com');
            errorEmails.add('hussien.a@thelegalleads.com');
            errorEmails.add('tao.y@thelegalleads.com');
            Email_Logger.LogError('Error in BD&J MVA','Message: '+e.getMessage()+'<br/>StackTrace: '+e.getStackTraceString(),errorEmails);
        }
    }
   
    
    public static BhattorneysApiResponse submitLead(Id clientId) {
        //String response = new String();
        List<Client__c> clientsToUpdate = new List<Client__c>();
        // Sep 11 change: field(s) deleted due to cleaning up: Does_the_Injured_Party_Have_an_Attorney__c
        Client__c client = [SELECT Id, First_name__c, Last_name__c, Phone__c, Email__c, Street__c, City__c, State__c, 
                                                       Zip_Code__c, Campaign_Type__c, Date_of_Accident__c, Brief_Description_of_Accident__c,
                                                       Transported_to_a_Hospital__c, Transported_by_an_ambulance__c, Injury_Description__c,
                                                       Medical_Treatment__c, People_in_your_car_injured__c, Number_of_people_in_your_car__c,
                                                       Date_of_Birth__c, Are_you_insured__c, Insurance_company_name__c, Policy_Number__c, Claim_Number__c, 
                                                       Obtain_other_drivers_info__c, Number_of_people_in_the_other_car__c, How_much_in_car_damage_for_your_car__c,
                                                       Have_you_filed_claim__c, Informed_insurance_of_injuries__c, Other_driver_vehicle_description__c,
                                                       Do_you_have_witnesses__c, Have_pictures__c, Location_and_Time_of_Accident__c, Type_of_Personal_Injury__c, 
                                                       Driver_or_Passenger__c, Severity_of_Injury__c, Policy_Type__c,
                            						   Other_driver_insurance_company__c FROM Client__c WHERE Id=:clientId];
        String endpoint = 'https://bhattorneys.leaddocket.com/Opportunities/FormJson/8?apikey=c843fc59';
            //  for (client__c client : clients) {
        	// Construct the request payload
            Map<String, Object> payload = new Map<String, Object>();
            // Address was made up by concatenate street, city, state and zip code
            String address = client.Street__c;
            payload.put('First', client.First_name__c);
            payload.put('Last', client.Last_name__c);
            payload.put('Phone', client.Phone__c);
            payload.put('Email', client.Email__c);
            payload.put('Address', address);
            //Address 2 is ignored
            payload.put('City', client.City__c);
            payload.put('State', client.State__c);
            payload.put('Zip', client.Zip_Code__c);
            payload.put('DOB', client.Date_of_Birth__c);
            payload.put('Type of Accident', client.Type_of_Personal_Injury__c);
            payload.put('Date of Accident', client.Date_of_Accident__c);
            payload.put('Brief Description of accident', client.Brief_Description_of_Accident__c);
            payload.put('Transported to Hospital?', client.Transported_to_a_Hospital__c);
            payload.put('Transported by Ambulance?', client.Transported_by_an_ambulance__c);
       		// Sep 11 change: field(s) deleted due to cleaning up: Does_the_Injured_Party_Have_an_Attorney__c
            // payload.put('Existing Legal Counsel?', client.Does_the_Injured_Party_Have_an_Attorney__c);
            payload.put('Injury Descriptions', client.Injury_Description__c);
    		payload.put('Medical Treatment?', client.Medical_Treatment__c);
            payload.put('Driver or Passenger?', client.Driver_or_Passenger__c);
            payload.put('People in your car injured?', client.People_in_your_car_injured__c);
            payload.put('Number of people in car', client.Number_of_people_in_your_car__c);
            payload.put('Are you insured?', client.Are_you_insured__c);
            payload.put('Insurance Company Name', client.Insurance_company_name__c);
            payload.put('Policy Number (if available)', client.Policy_Number__c);
            payload.put('Claim Number (if available)', client.Claim_Number__c);
            payload.put('Obtained other driver info?', client.Obtain_other_drivers_info__c);
            payload.put('Number of people in other car', client.Number_of_people_in_the_other_car__c);
            payload.put('How much in car damage for your car?', client.How_much_in_car_damage_for_your_car__c);
            payload.put('Have you filed claim', client.Have_you_filed_claim__c);
            payload.put('Informed Insurance of Injuries?', client.Informed_insurance_of_injuries__c);
            payload.put('Other driver vehicle description', client.Other_driver_vehicle_description__c);
            payload.put('Do you have witnesses?', client.Do_you_have_witnesses__c);
            payload.put('Do you have pictures?', client.Have_pictures__c);
            payload.put('Location and time of accident', client.Location_and_Time_of_Accident__c);
        	payload.put('Severity of Injury ', client.Severity_of_Injury__c);
        	payload.put('Policy Type', client.Policy_Type__c);
        	payload.put('Other driver insurance company', client.Other_driver_insurance_company__c);
            // We do not need summary at this point, add parameter summary when needed
            // payload.put('Summary', summary); 
            // Convert the payload to JSON
            String jsonPayload = JSON.serialize(payload);
            // Make a HTTP POST request to the endpoint
            HttpRequest httpRequest = new HttpRequest();
          	httpRequest.setEndpoint(endpoint); 
            httpRequest.setMethod('POST');
            httpRequest.setHeader('Content-Type', '(multipart/form-data');
            httpRequest.setBody(jsonPayload);
            system.debug(httpRequest);
            HttpResponse httpResponse = new Http().send(httpRequest);
            system.debug('Here is response');
            system.debug(httpResponse);
        
            BhattorneysApiResponse apiResponse = new BhattorneysApiResponse();
            // Process the response
            if (httpResponse.getStatusCode() == 200) {
                // Success response
                apiResponse = (BhattorneysApiResponse) JSON.deserialize(httpResponse.getBody(), BhattorneysApiResponse.class);
                if (apiResponse.success) {
                    String input = String.valueOf(apiResponse);
                    input = input.replace('BhattorneysApiResponse:', '');
                    client.BDandJ_Response__c = input;
                    system.debug('BDandJ Response' + client.BDandJ_Response__c);
                    clientsToUpdate.add(client);
                }
                
            }
           String response = httpResponse.getBody();
   // }
        
        // if the response is succuss and the we need to update some client: 
        if (!clientsToUpdate.isEmpty()) {
            update clientsToUpdate;
        }
        system.debug('apiresponse success:' + apiResponse.success +'  apiResponseId' + apiResponse.opportunityId);
		return apiResponse;
    }
}