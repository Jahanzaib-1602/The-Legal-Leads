/**
* @File Name : ClientQAScore.cls
* @Description : Calculate the QA score for the client and ping Balto
* @Author : Shrey Patel
* @Last Modified By : Shrey Patel
* @Last Modified On : September 26, 2024
* @Modification Log :
*============================================================================== 
* Ver | Date | Author | Modification 
*============================================================================== 
* 1.0 | September 26, 2024 | Shrey Patel | Initial Version
**/

public class ClientQAScore {
    
    // Invocable method to trigger QA score calculation
    @InvocableMethod(label='Client QA Score' description='This method is used to calculate the QA score for the client')
    public static void ClientQAScore(List<Id> recordIds) {
        if (System.isBatch() == false && System.isFuture() == false) {
            calculateQAScore(recordIds[0]);
        }
    }

    // Future method to handle HTTP callouts
    @future(callout=true)
    public static void calculateQAScore(Id recordId) {
        // Query the client record
        Client__c client = [SELECT Id, Plain_Phone__c, Balto_Call__c, Retain_Date__c FROM Client__c WHERE Id =: recordId LIMIT 1];
		String result = '';
        if (client != null) {
            // Format the Retain Date
            String formattedRetainDate = String.valueOf(client.Retain_Date__c).split(' ')[0]; // Format as YYYY-MM-DD

            // Prepare the payload for Balto
            Map<String, Object> clientDataMap = new Map<String, Object>();
            clientDataMap.put('clientId', client.Id);
            clientDataMap.put('phone_number', client.Plain_Phone__c);
            clientDataMap.put('find_date', formattedRetainDate);

            Map<String, Object> pingPayloadMap = new Map<String, Object>();
            pingPayloadMap.put('start_date', formattedRetainDate);
            pingPayloadMap.put('clients', new List<Map<String,Object>>{clientDataMap});

            String pingPayload = JSON.serialize(pingPayloadMap);
            System.debug('pingPayload: ' + pingPayload);

            // Set up the HTTP request for Balto
            String pingUrl = Label.Balto_Ping_Url;
            Map<String, String> headers = new Map<String, String>();
            headers.put('Authorization', 'Bearer NkZLZmpla1FjTEJUVkpyYWozMDY6Y1lXdFlCbWk2b251ekNyb00wUnRNZTFTeE04Z0xS'); // Replace with actual token

            HttpRequest pingRequest = new HttpRequest();
            pingRequest.setEndpoint(pingUrl + '/qa_scores');
            pingRequest.setMethod('POST');
            pingRequest.setHeader('Content-Type', 'application/json');
            pingRequest.setHeader('Authorization', 'Bearer NkZLZmpla1FjTEJUVkpyYWozMDY6Y1lXdFlCbWk2b251ekNyb00wUnRNZTFTeE04Z0xS');
            pingRequest.setBody(pingPayload);

            Http pingHttp = new Http();
            HttpResponse pingResponse;

            try {
                pingResponse = pingHttp.send(pingRequest);
                System.debug('pingResponse: ' + pingResponse.getBody());

				result = pingResponse.getBody();

                // Log the API response
                Api_Log__c apiLogPing = new Api_Log__c();
                apiLogPing.Body__c = pingResponse.getBody();
                apiLogPing.Method_Type__c = 'POST';
                apiLogPing.Endpoint__c = pingUrl + '/qa_scores';
                insert apiLogPing;

            } catch (Exception e) {
                System.debug('Error during Balto ping: ' + e.getMessage());
                // Handle logging or error response
            }

            // Here, you would add the logic to calculate and update the QA score for the client
            client.Balto_Call__c = result;
            update client;
        }
    }
}