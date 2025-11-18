@isTest
public class OmegaLawMVATest {
    // Helper class for mock HTTP callouts
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        private HttpResponse mockResponse;

        public MockHttpResponseGenerator(HttpResponse mockResponse) {
            this.mockResponse = mockResponse;
        }

        public HttpResponse respond(HttpRequest request) {
            return mockResponse;
        }
    }

    // Test method for createOmegaLawMVA
    @isTest
    public static void testCreateOmegaLawMVA() {
        // Create Firm Account
        Account firmAccount = new Account();
        firmAccount.Name = 'Omega Law Group, PC';
        insert firmAccount;
        
        // Mock the HTTP callout response
        HttpResponse mockHttpResponse = new HttpResponse();
        mockHttpResponse.setHeader('Content-Type', 'application/json');
        mockHttpResponse.setStatusCode(200);

        Map<String, Object> responseBody = new Map<String, Object>();
        responseBody.put('success', true);
        responseBody.put('opportunityId', 'MockOppId');
        responseBody.put('message', 'Mock response message');

        mockHttpResponse.setBody(JSON.serialize(responseBody));
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockHttpResponse));

        // Create test data
        List<Client__c> clients = new List<Client__c>();
        Client__c client1 = new Client__c();
        client1.First_name__c = 'Test First Name';
        client1.Last_name__c = 'Test Last Name';
        client1.Phone__c = '1234567890';
        client1.Email__c = 'test@example.com';
        client1.Firm2__c = firmAccount.Id;
        client1.Create_lead_in_Salesforce__c = true;
        client1.Salesforce_Response__c = '[message=Mock response message, opportunityId=MockOppId, success=true]';
        clients.add(client1);
        
        Client__c client2= new Client__c();
        client2.First_Name__c = 'Test First Name2';
        client2.Last_name__c = 'Test Last Name2';
        client2.Phone__c = '1234567891';
        client2.Email__c = 'test2@example.com';
        client2.Firm2__c = firmAccount.Id;
        client2.Create_lead_in_Salesforce__c = true;
        client2.Salesforce_Response__c = '[message=Mock response message, opportunityId=MockOppId, success=true]';        
        clients.add(client2);
    
        // Insert the test data
    	insert clients;
        system.debug(clients);

		// Create Firm Data
		

        // Start the test
        Test.startTest();

        // Get the client IDs
        List<Id> clientIds = new List<Id>();
        for (Client__c client : clients) {
            clientIds.add(client.Id);
        }

        // Bypass the trigger during test execution
     //   TestClientTrigger.isTriggerDisabled = true;

        // Call the method under test
        OmegaLawMVA.createOmegaLawMVA(clientIds);

	    // Verify the results
        List<Client__c> updatedClients = [SELECT Id, Salesforce_Response__c FROM Client__c WHERE Id IN :clients];
        system.debug('updatedclients:' + updatedclients);
        for (Client__c client : updatedClients) {
            system.debug('Client:' + client);
        }
        System.assertEquals('[message=Mock response message, opportunityId=MockOppId, success=true]', updatedClients[0].Salesforce_Response__c);
        System.assertEquals('[message=Mock response message, opportunityId=MockOppId, success=true]', updatedClients[1].Salesforce_Response__c);

        // Stop the test
        Test.stopTest();
    }
}