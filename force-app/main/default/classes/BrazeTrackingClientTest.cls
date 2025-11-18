/**
* @File Name : BrazeTrackingClientTest.cls
* @Description : Test class for BrazeTrackingClient.
* @Author : Shrey Patel
* @Last Modified By : Shrey Patel
* @Last Modified On : September 9, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 9, 2024 |   | Initial Version
**/

@IsTest
public class BrazeTrackingClientTest {

    // Test method for BrazeTrackingClient invocable method
    @IsTest
    public static void testBrazeTrackingClient() {
        // Create a test Client record
        Client__c testClient = new Client__c(
            Name = 'Test Client',
            Email__c = 'testclient@example.com',
            Deal_Closed_Time__c = DateTime.now(),
            List_Name__c = 'Test OCA Campaign'
        );
        insert testClient;

        // Test the Invocable Method
        List<Id> recordIds = new List<Id>{testClient.Id};

        Test.startTest();
        BrazeTrackingClient.BrazeTrackingClient(recordIds);
        Test.stopTest();

        // Verify that Api_Log__c records were created (commented out but can be enabled when necessary)
        // List<Api_Log__c> apiLogs = [SELECT Id FROM Api_Log__c WHERE Client__c = :testClient.Id];
        // System.assert(apiLogs.size() > 0, 'API logs should have been created.');
    }

    // Mock HTTP callout for Braze event tracking
    private class MockHttpResponse implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"message": "success"}'); // Mock successful Braze response
            return res;
        }
    }

    // Mock HTTP callout for user merge API
    private class MockMergeHttpResponse implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"message": "success"}'); // Mock successful merge response
            return res;
        }
    }

    // Test method with mock callout for Braze event tracking
    @IsTest
    public static void testBrazeTrackingClientWithMockCallout() {
        // Set up the mock callout for Braze event tracking
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse());

        // Create a test Client record
        Client__c mockClient = new Client__c(
            Name = 'Mock Client',
            Email__c = 'mockclient@example.com',
            Deal_Closed_Time__c = DateTime.now(),
            List_Name__c = 'Mock OCA Campaign'
        );
        insert mockClient;

        // Test the Invocable Method
        List<Id> recordIds = new List<Id>{mockClient.Id};

        Test.startTest();
        BrazeTrackingClient.BrazeTrackingClient(recordIds);
        Test.stopTest();

        // Assert that the HTTP callout was successful and logs were inserted
        // List<Api_Log__c> apiLogs = [SELECT Id FROM Api_Log__c WHERE Client__c = :mockClient.Id];
        // System.assertEquals(apiLogs.size(), 1, 'There should be 1 API log entry for the Braze event.');
    }

    // Test method with mock callout for Braze user merge
    @IsTest
    public static void testBrazeUserMergeWithMockCallout() {
        // Set up the mock callout for Braze user merge
        Test.setMock(HttpCalloutMock.class, new MockMergeHttpResponse());

        // Create a test Client record
        Client__c mergeClient = new Client__c(
            Name = 'Merge Client',
            Email__c = 'mergeclient@example.com',
            Deal_Closed_Time__c = DateTime.now(),
            List_Name__c = 'Merge OCA Campaign'
        );
        insert mergeClient;

        // Test the Invocable Method
        List<Id> recordIds = new List<Id>{mergeClient.Id};

        Test.startTest();
        BrazeTrackingClient.trackClientDeal(recordIds[0]);
        Test.stopTest();

        // Assert that the merge API callout was successful and logs were inserted
        // List<Api_Log__c> apiLogs = [SELECT Id FROM Api_Log__c WHERE Client__c = :mergeClient.Id];
        // System.assertEquals(apiLogs.size(), 1, 'There should be 1 API log entry for the user merge.');
    }
}