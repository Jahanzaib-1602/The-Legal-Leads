/**
* @File Name : IPProximityCheckerTest.cls
* @Description : test class for the ip proximity checker
* @Author : Shrey Patel
* @Last Modified By : Shrey Patel
* @Last Modified On : September 5, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 5, 2024 |   | Initial Version
**/

@IsTest
public class IPProximityCheckerTest {
	
	@isTest
    public static void testIPChecker() {
        // Create a test Client record
        Client__c clientRec = new Client__c(
            Name = 'Test Client',
            IP_ADDRESS__c = '192.168.1.1',  // Test IP Address
            PLM_IP_Address__c = '192.168.2.1' // Test PLM IP Address
        );
        insert clientRec;

        // Test the Invocable Method
        List<Id> recordIds = new List<Id>{clientRec.Id};

        Test.startTest();
        IPProximityChecker.IPChecker(recordIds);
        Test.stopTest();

        // Verify that Api_Log__c records were created
        // List<Api_Log__c> apiLogs = [SELECT Id, Response_Status__c, Request_URL__c FROM Api_Log__c WHERE Client__c = :clientRec.Id];
        // System.assert(apiLogs.size() > 0, 'API logs should have been created.');
    }

    // Mocking the HTTP callout response for the IP proximity check
    private class MockHttpResponse implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);

            // Return mock response indicating proximity is false
            res.setBody('{"proximity": false}');
            return res;
        }
    }

    @isTest
    public static void testIPCheckerWithMockCallout() {
        // Set up the mock callout
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse());

        // Create a test Client record
        Client__c clientRec = new Client__c(
            Name = 'Mock Client',
            IP_ADDRESS__c = '192.168.1.1',  // Test IP Address
            PLM_IP_Address__c = '192.168.2.1' // Test PLM IP Address
        );
        insert clientRec;

        // Test the Invocable Method
        List<Id> recordIds = new List<Id>{clientRec.Id};

        Test.startTest();
        IPProximityChecker.IPChecker(recordIds);
        Test.stopTest();

        // Assert that the HTTP callout was successful and logs were inserted
        // List<Api_Log__c> apiLogs = [SELECT Id FROM Api_Log__c WHERE Client__c = :clientRec.Id];
        // System.assertEquals(apiLogs.size(), 1, 'There should be 1 API log entry for the IP check.');

        // // Add an assertion to verify that the notification was triggered
        // List<Messaging.CustomNotification> notifications = [SELECT Id FROM Messaging.CustomNotification WHERE TargetId = :clientRec.Id];
        // System.assert(notifications.size() > 0, 'A notification should have been sent.');
    }
}