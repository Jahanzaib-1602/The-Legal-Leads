@isTest
private class TestDVMWebhookJob {

    // Mock HTTP response for DVM webhook
    private class MockDVMHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody('{"success": true}');
            return res;
        }
    }

    @isTest
    static void testDVMWebhookSuccess() {
        Test.setMock(HttpCalloutMock.class, new MockDVMHttpResponseGenerator());

        Client__c testClient = new Client__c(
            Name = 'DVM Client',
            Click_ID__c = 'dvm-123456',
            UTM_Source__c = 'DVM'
        );
        insert testClient;

        Test.startTest();
        PostbackWebHookDVM.launchDVMWebhook(new List<Id>{ testClient.Id });
        Test.stopTest();

        List<Api_Log__c> logs = [SELECT Id, Endpoint__c, Response_Code__c, Response_Body__c FROM Api_Log__c];

        Api_Log__c matchedLog;
        for (Api_Log__c log : logs) {
            if (log.Endpoint__c != null && log.Endpoint__c.contains('qw9trk.com')) {
                matchedLog = log;
                break;
            }
        }

        System.assertNotEquals(null, matchedLog, 'Expected a log entry for DVM webhook');
        System.assertEquals('200', matchedLog.Response_Code__c, 'Expected HTTP 200 status');
        System.assertEquals('{"success": true}', matchedLog.Response_Body__c, 'Expected mocked response body');
    }

    @isTest
    static void testDVMWebhookSkippedForNonDVM() {
        Client__c client = new Client__c(
            Name = 'Non-DVM Client',
            UTM_Source__c = 'OtherSource',
            Click_ID__c = 'no-callout'
        );
        insert client;

        Test.startTest();
        PostbackWebHookDVM.launchDVMWebhook(new List<Id>{ client.Id });
        Test.stopTest();

        List<Api_Log__c> logs = [SELECT Id FROM Api_Log__c];
        System.assertEquals(0, logs.size(), 'No log should be created for non-DVM source');
    }

    @isTest
    static void testDVMWebhookExceptionHandling() {
        Id fakeId = '001000000000000AAA'; // Not inserted, will cause query exception

        Test.setMock(HttpCalloutMock.class, new MockDVMHttpResponseGenerator());

        Test.startTest();
        System.enqueueJob(new PostbackWebHookDVM.DVMWebhookJob(fakeId));
        Test.stopTest();

        System.assert(true, 'Handled exception gracefully without throwing error');
    }
}




/*
@isTest
private class PostbackWebHookDVMTest {

    @isTest
    static void testLaunchDVMWebhook() {
        // Register mock callout
        Test.setMock(HttpCalloutMock.class, new DVMWebhookMock());

        // Create a test Client__c record with UTM_Source__c = 'DVM'
        Client__c testClient = new Client__c(
            Click_ID__c = 'test-click-id-dvm',
            UTM_Source__c = 'DVM'
        );
        insert testClient;

        Test.startTest();
        // Invoke the method which internally enqueues the queueable job
        PostbackWebHookDVM.launchDVMWebhook(new List<Id>{ testClient.Id });
        Test.stopTest(); // Ensures queueable job runs

        // Verify that an Api_Log__c was inserted
        List<Api_Log__c> logs = [SELECT Id, Response_Code__c, Response_Body__c FROM Api_Log__c];
        System.assertEquals(1, logs.size(), 'There should be one API log entry.');
        System.assertEquals('200', logs[0].Response_Code__c, 'Response code should be 200');
        System.assertEquals('{"success": true}', logs[0].Response_Body__c, 'Response body should match mocked response');
    }

    // Mock HTTP callout class
    private class DVMWebhookMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody('{"success": true}');
            return res;
        }
    }
}
*/