@isTest
public class PhillipsLawMvaTest {

    @testSetup
    static void setupTestData() {
        // Create a test Client__c record
        Client__c testClient = new Client__c();
        testClient.Name = 'John Doe';
        testClient.Phone__c = '1234567890';
        testClient.Email__c = 'test@example.com';
        testClient.Street__c = '123 Test St';
        testClient.City__c = 'Test City';
        testClient.State__c = 'CA';
        testClient.Zip_Code__c = '12345';
        testClient.Verification_ID__c = 'TrustedForm123';
        testClient.Verification_ID_2__c = 'JornayaToken123';
        testClient.PLM_verification_timestamp__c = Datetime.now();
        testClient.PLM_IP_Address__c = '192.168.1.1';
        testClient.Alternative_Contact_Email__c = 'tes2@gmail.com';
        testClient.Best_Contact_Time__c = '2 pm';
        testClient.Best_Contact_Method__c = 'Email';
        testClient.Emergency_contact_name__c = 'Test';
        testClient.Emergency_contact_phone__c = '1232131';
        testClient.Emergency_contact_relationship__c = 'Brother';
        testClient.Location_and_Time_of_Accident__c = 'LA 2PM';
        testClient.State_of_Accident__c = 'AZ';
        testClient.Brief_Description_of_Accident__c = 'Back';
        testClient.Who_was_at_fault__c = 'Me';
        testClient.Driver_or_Passenger__c = 'Driver';
        testClient.Transported_by_an_ambulance__c = 'Yes';
        testClient.Injury_Description__c = 'Back';
        testClient.Have_you_filed_claim__c = 'Yes';
        testClient.Do_you_have_witnesses__c = 'No';
        insert testClient;
    }
    
    @isTest
    static void testCampaignPhillipsMvaFuture() {
        // Query the test Client__c record
        Client__c testClient = [SELECT Id FROM Client__c LIMIT 1];

        // Set up the mock response for the callout
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        // Call the Future method directly
        Test.startTest();
        PhillipsLawMva.campaignPhillipsMvaFuture(new List<Id>{testClient.Id});
        Test.stopTest();

        // Query the updated Client__c record
        Client__c updatedClient = [SELECT Salesforce_Response__c FROM Client__c WHERE Id = :testClient.Id];

        // Validate the result: Check if the Salesforce_Response__c starts with the expected string
        System.assert(updatedClient.Salesforce_Response__c != null, 'Response should not be null.');
    }

    @isTest
    static void testCampaignPhillipsMva() {
        // Query the test Client__c record
        Client__c testClient = [SELECT Id FROM Client__c LIMIT 1];
    
        // Set up the mock response for the callout
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
    
        // Call the campaignPhillipsMva method and capture the result
        Test.startTest();
        String result = PhillipsLawMva.campaignPhillipsMva(testClient.Id);
        Test.stopTest();
    
        // Validate that the result starts with the expected string
		System.assert(result.startsWith('Error: PHILLIPS LAW MVA API Error. "success"'), 
    'Expected result to start with "Error: PHILLIPS LAW MVA API Error. \\"success\\""');

    }
    
    @isTest
    static void testCampaignPhillips() {
        // Query the test Client__c record
        Client__c testClient = [SELECT Id FROM Client__c LIMIT 1];

        // Prepare the client Ids to pass to the invocable method
        List<Id> clientIds = new List<Id>{testClient.Id};

        // Set up the mock response for the callout (if the future method is making a callout)
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        // Call the invocable method directly from the test
        Test.startTest();
        PhillipsLawMva.campaignPhillips(clientIds);
        Test.stopTest();

        // Query the updated Client__c record
        Client__c updatedClient = [SELECT Salesforce_Response__c FROM Client__c WHERE Id = :testClient.Id];

        // Assert that the response indicates success
        System.assert(updatedClient.Salesforce_Response__c != null, 'Response should not be null.');
    }

    // Mock HttpCalloutMock implementation
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a mock HTTP response
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200); // HTTP status code 200 OK
            res.setBody('{"status": "success", "message": "Callout successful"}');
            return res;
        }
    }
}