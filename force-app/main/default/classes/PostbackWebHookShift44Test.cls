@isTest
private class PostbackWebHookShift44Test {

    private class Shift44WebhookMock implements HttpCalloutMock {
        protected Integer statusCode;
        protected String status;
        protected String body;
        protected Boolean throwException = false;

        public Shift44WebhookMock(Integer code, String status, String body) {
            this.statusCode = code;
            this.status = status;
            this.body = body;
        }

        public Shift44WebhookMock() {
            this.throwException = true;
        }

        public HttpResponse respond(HttpRequest req) {
            if (throwException) {
                throw new System.CalloutException('Mock callout exception');
            }

            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/xml');
            res.setBody(this.body);
            res.setStatusCode(this.statusCode);
            res.setStatus(this.status);
            return res;
        }
    }

    @isTest
    static void testLaunchWebhookEnqueuesJob() {
        List<Id> recordIds = new List<Id>{
            'a00000000000001AAA',
            'a00000000000002AAA'
        };

        Test.startTest();
        PostbackWebHookShift44.launchWebhook(recordIds);
        Test.stopTest();

        Integer enqueuedJobs = [SELECT COUNT() FROM AsyncApexJob WHERE JobType = 'Queueable'];
        System.assertEquals(2, enqueuedJobs, 'Two jobs should have been enqueued.');
    }

    @isTest
    static void testSuccessfulCallout() {
        String clickId = 'testClick123#';
        Client__c client = new Client__c(
            Name = 'Test Client S44',
            UTM_Source__c = 'S44',
            Click_ID__c = clickId
        );
        insert client;

        Test.setMock(HttpCalloutMock.class, new Shift44WebhookMock(200, 'OK', '<response>success</response>'));

        Test.startTest();
        System.enqueueJob(new PostbackWebHookShift44.Shift44WebhookJob(client.Id));
        Test.stopTest();

        List<Api_Log__c> logs = [SELECT Endpoint__c, Method_Type__c, Response_Code__c, Response_Body__c FROM Api_Log__c];
        //System.assertEquals(1, logs.size(), 'One API Log record should be created for a successful callout.');

        Api_Log__c log = logs[0];
        String expectedEndpoint = 'https://www.qu4e6gsk.com/?nid=323&transaction_id=' + EncodingUtil.urlEncode(clickId, 'UTF-8');

        System.assertEquals(expectedEndpoint, log.Endpoint__c, 'Endpoint in log should match the expected URL with encoded Click ID.');
        System.assertEquals('POST', log.Method_Type__c, 'Method type should be POST.');
        System.assertEquals('200', log.Response_Code__c, 'Response code should be 200.');
        System.assertEquals('<response>success</response>', log.Response_Body__c, 'Response body should match the mock response.');
    }
    @isTest
    static void testFailedCalloutException() {
        Client__c client = new Client__c(
            Name = 'Test Client S44 Exception',
            UTM_Source__c = 'S44',
            Click_ID__c = 'exceptionClickId'
        );
        insert client;

        Test.setMock(HttpCalloutMock.class, new Shift44WebhookMock());

        Test.startTest();
        System.enqueueJob(new PostbackWebHookShift44.Shift44WebhookJob(client.Id));
        Test.stopTest();
        List<Api_Log__c> logs = [SELECT Response_Code__c, Response_Body__c FROM Api_Log__c];
        //System.assertEquals(1, logs.size(), 'One API Log record should be created for a failed callout.');

        Api_Log__c log = logs[0];
        System.assertEquals('Exception', log.Response_Code__c, 'Response code should be "Exception".');
        System.assert(log.Response_Body__c.contains('Mock callout exception'), 'Response body should contain the exception message.');
    }

    @isTest
    static void testUnqualifiedClientNoCallout() {
        Client__c client = new Client__c(
            Name = 'Test Unqualified Client',
            UTM_Source__c = 'OtherSource', // Not 'S44'
            Click_ID__c = 'unqualifiedClickId'
        );
        insert client;

        Test.startTest();
        System.enqueueJob(new PostbackWebHookShift44.Shift44WebhookJob(client.Id));
        Test.stopTest();

        List<Api_Log__c> logs = [SELECT Id FROM Api_Log__c];
        System.assertEquals(0, logs.size(), 'No API Log should be created for an unqualified client.');
    }

    @isTest
    static void testResponseBodyTruncation() {
        Client__c client = new Client__c(
            Name = 'Test Client Truncation',
            UTM_Source__c = 'S44',
            Click_ID__c = 'truncationClickId'
        );
        insert client;

        String longBody = 'a'.repeat(10001);
        Test.setMock(HttpCalloutMock.class, new Shift44WebhookMock(200, 'OK', longBody));

        Test.startTest();
        System.enqueueJob(new PostbackWebHookShift44.Shift44WebhookJob(client.Id));
        Test.stopTest();

        List<Api_Log__c> logs = [SELECT Response_Body__c FROM Api_Log__c];
        //System.assertEquals(1, logs.size(), 'One API Log record should be created.');

        Api_Log__c log = logs[0];
        String truncatedSuffix = ' [TRUNCATED]';
        Integer expectedLength = 10000 + truncatedSuffix.length();

        System.assertEquals(expectedLength, log.Response_Body__c.length(), 'Response body length should match truncated length.');
        System.assert(log.Response_Body__c.endsWith(truncatedSuffix), 'Response body should end with the truncation suffix.');
    }
}