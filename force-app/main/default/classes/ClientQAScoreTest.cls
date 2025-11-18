/**
* @File Name : ClientQAScoreTest.cls
* @Description : test class for client QA Score
* @Author : Shrey Patel
* @Last Modified By : Shrey Patel
* @Last Modified On : September 26, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 26, 2024 |   | Initial Version
**/

@isTest
public class ClientQAScoreTest {
    
    @testSetup
    static void setup() {
        // Create a mock Client__c record for testing
        Client__c testClient = new Client__c(
            Phone__c = '1234567890',
            Retain_Date__c = Date.today(),
            Balto_Call__c = ''
        );
        insert testClient;

        // Create a mock custom setting or label for Balto_Ping_Url if necessary
        // CustomSetting__c cs = new CustomSetting__c(Name = 'BaltoPingUrl', URL__c = 'https://api.balto.ai');
        // insert cs;
    }

    @isTest
    static void testClientQAScore() {
        // Mocking HTTP callout
        Test.startTest();

        // Mock the HTTP response for the Balto API call
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setHeader('Content-Type', 'application/json');
        mockResponse.setBody('{"result": "QA score calculated"}');
        mockResponse.setStatusCode(200);

        // Use the HttpCalloutMock interface to mock the callout response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(mockResponse));

        // Retrieve the test Client__c record
        Client__c testClient = [SELECT Id FROM Client__c LIMIT 1];

        // Call the ClientQAScore invocable method
        List<Id> clientIds = new List<Id>{ testClient.Id };
        ClientQAScore.ClientQAScore(clientIds);

        // Since this is an asynchronous future method, we must finish the test after the call
        Test.stopTest();

        // Verify that the client record was updated with the response from the mock callout
        Client__c updatedClient = [SELECT Balto_Call__c FROM Client__c WHERE Id = :testClient.Id LIMIT 1];
        System.assertEquals('{"result": "QA score calculated"}', updatedClient.Balto_Call__c, 'QA score was not updated as expected');
    }

    // Mocking the HTTP response
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        private HttpResponse mockResponse;
        
        // Constructor to initialize the mock response
        public MockHttpResponseGenerator(HttpResponse response) {
            this.mockResponse = response;
        }

        // Implement the respond method for the HttpCalloutMock interface
        public HttpResponse respond(HttpRequest req) {
            return mockResponse;
        }
    }
}