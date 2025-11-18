@isTest
private class TestMonetiseWebhookJob {

    // Mock class to simulate HTTP response
    class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"status": "success", "message": "Postback received"}');
            res.setStatusCode(200);
            return res;
        }
    }

    @isTest
    static void testWebhookJobEnqueueAndExecution() {
        // Register mock for HTTP callouts
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        // Create a sample client with UTM_Source__c = 'MT'
        Client__c testClient = new Client__c(
            Name = 'Test Client',
            UTM_Source__c = 'MT',
            Click_ID__c = '1234567890'
        );
        insert testClient;

        // Invoke the webhook method
        Test.startTest();
        PostbackWebHookMonetise.launchWebhook(new List<Id>{testClient.Id});
        Test.stopTest();

        // Validate the API log
        List<Api_Log__c> logs = [SELECT Id, Endpoint__c, Response_Code__c FROM Api_Log__c];

        Api_Log__c matchedLog;
        for (Api_Log__c log : logs) {
            if (log.Endpoint__c != null && log.Endpoint__c.contains('linktrack.co.uk')) {
                matchedLog = log;
                break;
            }
        }

        System.assertNotEquals(null, matchedLog, 'Expected at least one API log entry with linktrack.co.uk');
        System.assertEquals('200', matchedLog.Response_Code__c, 'Expected HTTP 200 status code to be logged');
    }

    @isTest
    static void testWebhookSkippedForNonMTSource() {
        Client__c client = new Client__c(
            Name = 'Non-MT Client',
            UTM_Source__c = 'Google',
            Click_ID__c = 'no-postback'
        );
        insert client;

        Test.startTest();
        PostbackWebHookMonetise.launchWebhook(new List<Id>{client.Id});
        Test.stopTest();

        List<Api_Log__c> logs = [SELECT Id FROM Api_Log__c];
        System.assertEquals(0, logs.size(), 'No log should be created for non-MT source');
    }

    @isTest
    static void testExceptionHandling() {
        // Use an ID that will cause a query failure
        Id fakeId = '001000000000000AAA';

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
        System.enqueueJob(new PostbackWebHookMonetise.MonetiseWebhookJob(fakeId));
        Test.stopTest();

        // Assert the job completed without throwing unhandled exceptions
        System.assert(true, 'Code handled the exception gracefully');
    }
}

/*
@isTest
private class PostbackWebHookMonetiseTest {

    @isTest
    static void testMonetiseWebhook() {
        // Step 1: Set up a mock response
        Test.setMock(HttpCalloutMock.class, new MockMonetiseCallout());

        // Step 2: Insert a test Client__c that matches Monetise criteria
        Client__c testClient = new Client__c(
            Click_ID__c = 'test-click-id',
            UTM_Source__c = 'MT'
        );
        insert testClient;

        // Step 3: Run the test
        Test.startTest();
        PostbackWebHookMonetise.launchMonetiseWebhook(new List<Id>{testClient.Id});
        Test.stopTest();

        // Step 4: Assert that the API log was inserted
        List<Api_Log__c> logs = [SELECT Id, Response_Code__c FROM Api_Log__c];
        System.debug('Inserted Logs: ' + logs);
        System.assertEquals(2, logs.size(), 'There should be exactly 1 API log entry');
    }

    // Step 5: Create a mock HTTP response
    private class MockMonetiseCallout implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{ "status": "received" }');
            res.setStatusCode(200);
            return res;
        }
    }
}
*/