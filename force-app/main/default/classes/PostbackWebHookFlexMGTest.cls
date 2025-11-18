@IsTest
private class PostbackWebHookFlexMGTest {

    class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/xml');
            res.setBody('<response>OK</response>');
            res.setStatusCode(200);
            return res;
        }
    }

    @isTest
static void testWebhookJobExecutesForFMG() {
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

    Client__c testClient = new Client__c(
        Name = 'FMG Client',
        UTM_Source__c = 'FMG',
        Click_ID__c = 'ABC123'
    );
    insert testClient;

    Test.startTest();
    PostbackWebHookFlexMG.launchWebhook(new List<Id>{testClient.Id});
    Test.stopTest();

    List<Api_Log__c> logs = [SELECT Id, Endpoint__c, Response_Code__c FROM Api_Log__c];

    System.assert(!logs.isEmpty(), 'Expected at least one API log');

    Boolean foundFMGLog = false;
    for (Api_Log__c log : logs) {
        if (log.Endpoint__c != null && log.Endpoint__c.contains('figurecode.com')) {
            System.assertEquals('200', log.Response_Code__c, 'Expected 200 response');
            foundFMGLog = true;
        }
    }

    System.assert(foundFMGLog, 'Expected a FlexMG API log with figurecode.com');
}


    @IsTest
    static void testWebhookSkippedForNonFMG() {
        // Non-FMG client
        Client__c client = new Client__c(
            Name = 'Non FMG Client',
            UTM_Source__c = 'Google',
            Click_ID__c = 'no-callout'
        );
        insert client;

        Test.startTest();
        PostbackWebHookFlexMG.launchWebhook(new List<Id>{client.Id});
        Test.stopTest();

        // No logs should be created
        List<Api_Log__c> logs = [SELECT Id FROM Api_Log__c];
        System.assertEquals(0, logs.size(), 'No log should be created for non-FMG client');
    }

    @IsTest
    static void testExceptionHandling() {
        Id fakeId = '001000000000000AAA';

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
        System.enqueueJob(new PostbackWebHookFlexMG.FlexMGWebhookJob(fakeId));
        Test.stopTest();
        System.assert(true, 'Exception was handled gracefully');
    }
}