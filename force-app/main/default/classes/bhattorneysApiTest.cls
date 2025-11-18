@isTest
public class bhattorneysApiTest {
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

    // Test method for createbhattorneysApi
    @isTest
    public static void testCreatebhattorneysApi() {
        // Create Firm Account
        Account firmAccount = new Account();
        firmAccount.Name = 'bhattorneys';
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
        client1.First_Name__c = 'TestOne First';
        client1.Last_name__c = 'TestOne Last';
        client1.Phone__c = '2023082400';
        client1.Email__c = 'testOne@bhattorneys.com';
        client1.City__c = 'Los Tesles';
        client1.State__c = 'TE';
        client1.Zip_Code__c = '99999';
        client1.Street__c = '5050 This Ave';
        client1.Date_of_Birth__c = '09/19/1999';
        client1.Type_of_Personal_Injury__c = 'Motorcycle Accident';
        client1.Date_of_Accident__c = '08/24/2023';
        client1.Brief_Description_of_Accident__c = 'I got accident';
        client1.Transported_to_a_Hospital__c = 'Yes';
        client1.Transported_by_an_ambulance__c = 'Yes';
        // Sep 11
        // client1.Does_the_Injured_Party_Have_an_Attorney__c = 'Yes';
        client1.Injury_Description__c = 'I break my leg in the accident';
        client1.Medical_Treatment__c = 'No';
        client1.Driver_or_Passenger__c = 'Driver';
        client1.People_in_your_car_injured__c = 'No';
        client1.Number_of_people_in_your_car__c = 1;
        client1.Are_you_insured__c = 'Yes';
        client1.Policy_Number__c = 'NB0000000000';
        client1.Claim_Number__c = 'CL0000000000';
        client1.Obtain_other_drivers_info__c = 'Yes';
        client1.Number_of_people_in_the_other_car__c = 1;
        client1.How_much_in_car_damage_for_your_car__c = 'Front window';
        client1.Have_you_filed_claim__c = 'Yes';
        client1.Informed_insurance_of_injuries__c = 'No';
        client1.Other_driver_vehicle_description__c = 'Volve';
        client1.Do_you_have_witnesses__c = 'No';
        client1.Have_pictures__c = 'No';
        client1.Other_driver_insurance_company__c = 'This Company';
        client1.Policy_Type__c = 'General';
        client1.Severity_of_Injury__c = 'Deep Tissue';
        // TODO: Do we need to create lead in this case?
        client1.Location_and_Time_of_Accident__c = '2 miles from DT Los Tesles, 8:00pm';
        client1.BDandJ_Response__c = '[message=Mock response message, opportunityId=MockOppId, success=true]';
        clients.add(client1);
        
        Client__c client2 = new Client__c();
        client2.First_Name__c = 'TestTwo First';
        client2.Last_name__c = 'TestTwo Last';
        client2.Phone__c = '1234567890';
        client2.Email__c = 'testTwo@bhattorneys.com';
        client2.City__c = 'San Tesles';
        client2.State__c = 'TE';
        client2.Zip_Code__c = '88888';
        client2.Date_of_Birth__c = '09/19/1979';
        client2.Type_of_Personal_Injury__c = 'Other';
        client2.Date_of_Accident__c = '05/24/2023';
        client2.Brief_Description_of_Accident__c = 'I got a car accident';
        client2.Transported_to_a_Hospital__c = 'Yes';
        client2.Transported_by_an_ambulance__c = 'No';
        // Sep 11
        // client2.Does_the_Injured_Party_Have_an_Attorney__c = 'No';
        client2.Injury_Description__c = 'Car crash and I have headache';
        client2.Medical_Treatment__c = 'No';
        client2.Driver_or_Passenger__c = 'Passenger';
        client2.People_in_your_car_injured__c = 'Yes';
        client2.Number_of_people_in_your_car__c = 2;
        client2.Are_you_insured__c = 'Yes';
        client2.Policy_Number__c = 'NB11111111';
        client2.Claim_Number__c = 'CL11111111111';
        client2.Obtain_other_drivers_info__c = 'No';
        client2.Number_of_people_in_the_other_car__c = 1;
        client2.How_much_in_car_damage_for_your_car__c = 'Car crashed';
        client2.Have_you_filed_claim__c = 'Yes';
        client2.Informed_insurance_of_injuries__c = 'Yes';
        client2.Other_driver_vehicle_description__c = 'Volve';
        client2.Do_you_have_witnesses__c = 'Yes';
        client2.Have_pictures__c = 'Yes';
        client1.Other_driver_insurance_company__c = 'That Company';
        client1.Policy_Type__c = 'General';
        client1.Severity_of_Injury__c = 'Soft Tissue';
        // TODO: Do we need to create lead in this case?
        client2.Location_and_Time_of_Accident__c = '5 miles from DT San Tesles, 3:00pm';
        client2.BDandJ_Response__c = '[message=Mock response message, opportunityId=MockOppId, success=true]';
        clients.add(client2);
        
        // Insert the test data
        insert clients;
        system.debug(clients);
        
        // Create Firm Data
        
        // Start the test
        Test.startTest();
        
        // Call the method under test
        bhattorneysApi.submitLead(client1.Id);
        
		// Call the bdjmva
		List<Id> clientId = new List<Id>();
        clientId.add(client1.Id);
        clientId.add(client2.Id);
        bhattorneysApi.bdjmva(clientId);
            
	    // Verify the results
        List<Client__c> updatedClients = [SELECT Id, BDandJ_Response__c FROM Client__c WHERE Id IN :clients];
        system.debug('updatedclients:' + updatedclients);
        for (Client__c client : updatedClients) {
            system.debug('Client:' + client);
        }
        System.assertEquals('[message=Mock response message, opportunityId=MockOppId, success=true]', updatedClients[0].BDandJ_Response__c);
        System.assertEquals('[message=Mock response message, opportunityId=MockOppId, success=true]', updatedClients[1].BDandJ_Response__c);

        // Stop the test
        Test.stopTest();
        
    }
}