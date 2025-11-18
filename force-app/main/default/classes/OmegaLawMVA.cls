public class OmegaLawMVA {
    public class OmegaLawMVAResponse {
        public Boolean success;
        public String opportunityId;
        public String message;
    }
    
    @future(callout=true)
    public static void createOmegaLawMVA(List<Id> clientIds) {
        List<Client__c> clientsToUpdate = new List<Client__c>();
        List<Client__c> clients = new List<Client__c>([SELECT Id, First_name__c, Last_name__c, Phone__c, Email__c FROM Client__c WHERE Id IN :clientIds]);
        for (client__c client :clients) {
            // Construct the request payload
            Map<String, Object> payload = new Map<String, Object>();
            payload.put('First', client.First_name__c);
            payload.put('Last', client.Last_name__c);
            payload.put('Phone', client.Phone__c);
            payload.put('Email', client.Email__c);
            
            // Convert the payload to JSON
            String jsonPayload = JSON.serialize(payload);
            
            // Make a HTTP POST request to the endpoint
            HttpRequest httpRequest = new HttpRequest();
            httpRequest.setEndpoint('https://omegalaw.leaddocket.com/Opportunities/FormJson/42'); 
            httpRequest.setMethod('POST');
            httpRequest.setHeader('Content-Type', '(multipart/form-data');
            httpRequest.setBody(jsonPayload);
            system.debug(httpRequest);
            HttpResponse httpResponse = new Http().send(httpRequest);
            system.debug('Here is response');
            system.debug(httpResponse);
            // Process the response
            if (httpResponse.getStatusCode() == 200) {
                // Successful response
                OmegaLawMVAResponse mvaResponse = (OmegaLawMVAResponse) JSON.deserialize(httpResponse.getBody(), OmegaLawMVAResponse.class);
                
                if (mvaResponse.success) {
                    // Store the opportunityId in the Salesforce client field "Salesforce_Response__c"
                    //client.Salesforce_Response__c = mvaResponse.opportunityId;
                    String input = String.valueof(mvaResponse);   
                    input = input.replace('OmegaLawMVAResponse:', '');
                    client.Salesforce_Response__c = input;                 
                    system.debug('Salesforce Response:' + client.Salesforce_Response__c);
                    clientsToUpdate.add(client);
                }
            } else {
                // Error response
                System.debug('Request failed with status code: ' + httpResponse.getStatusCode());
            }
        }
        
        // Update the clients to store the opportunityId
        if (!clientsToUpdate.isEmpty()) {
            update clientsToUpdate;
        }
    }
}