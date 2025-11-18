@isTest
private class PandaDocHIPAAWebhookHandlerTest {

    @isTest static void testHandleWebhook_SuccessWith302Redirect() {
        Test.setMock(HttpCalloutMock.class, new HttpCalloutMockImpl302());

        Lead testLead = new Lead(
            FirstName = 'Test',
            LastName = 'User',
            Company = 'Test Company',
            PandaDoc_HIPAA_ID__c = 'doc123'
        );
        insert testLead;

        String payloadJson = '[{' +
            '"event": "document.completed",' +
            '"data": {' +
            '"id": "doc123",' +
            '"name": "TestDoc",' +
            '"status": "document.completed"' +
            '}' +
        '}]';

        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/PandaDocHIPAAWebhook';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(payloadJson);
        RestContext.request = req;

        Test.startTest();
        PandaDocHIPAAWebhookHandler.handleWebhook();
        Test.stopTest();
    }

    @isTest static void testHandleWebhook_EmptyPayload() {
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/PandaDocHIPAAWebhook';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('[]');
        RestContext.request = req;

        Test.startTest();
        PandaDocHIPAAWebhookHandler.handleWebhook();
        Test.stopTest();
    }

    @isTest static void testQueueable_AttachPdf_Success() {
        Lead testLead = new Lead(
            FirstName = 'Queue',
            LastName = 'Job',
            Company = 'Test Company',
            PandaDoc_HIPAA_ID__c = 'doc456'
        );
        insert testLead;
        Blob pdfBlob = Blob.valueOf('Test PDF content');

        Test.startTest();
        System.enqueueJob(new PandaDocHIPAAWebhookHandler.PandaDocAttachPdfQueueable('doc456', 'TestDoc', pdfBlob, 0, True));
        Test.stopTest();
    }

    @isTest static void testQueueable_AttachPdf_Retry() {
        Blob pdfBlob = Blob.valueOf('Test PDF content');

        Test.startTest();
        System.enqueueJob(new PandaDocHIPAAWebhookHandler.PandaDocAttachPdfQueueable('nonexistentDocId', 'TestDoc', pdfBlob, 4, True));
        Test.stopTest();
    }

    @isTest static void testQueueable_AttachMainPdf_WithEventPublishing() {
        Lead testLead = new Lead(
            FirstName = 'Event',
            LastName = 'Test',
            Company = 'Test Company',
            PandaDoc_HIPAA_ID__c = 'docEvent123'
        );
        insert testLead;
        Blob pdfBlob = Blob.valueOf('Main PDF content');

        Test.startTest();
        System.enqueueJob(new PandaDocHIPAAWebhookHandler.PandaDocAttachPdfQueueable('docEvent123', null, pdfBlob, 0, false));
        Test.stopTest();

        List<ContentVersion> cvs = [SELECT Title FROM ContentVersion WHERE FirstPublishLocationId = :testLead.Id];
        System.assert(!cvs.isEmpty(), 'ContentVersion should be created');
        System.assert(cvs[0].Title.contains('Patient Authorization Form'), 'Should use main PDF title format');
    }

    @isTest static void testHandleWebhook_RecipientCompleted() {
        Test.setMock(HttpCalloutMock.class, new HttpCalloutMockDirect200());

        Lead testLead = new Lead(
            FirstName = 'Recipient',
            LastName = 'Test',
            Company = 'Test Company',
            PandaDoc_HIPAA_ID__c = 'docRecipient1'
        );
        insert testLead;

        String payloadJson = '[{' +
            '"event": "recipient_completed",' +
            '"data": {' +
            '"id": "docRecipient1",' +
            '"name": "TestDoc",' +
            '"status": "completed"' +
            '}' +
        '}]';

        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/PandaDocHIPAAWebhook';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(payloadJson);
        RestContext.request = req;

        Test.startTest();
        PandaDocHIPAAWebhookHandler.handleWebhook();
        Test.stopTest();
    }

    @isTest static void testExtraAttachmentsQueueable_Success() {
        Lead testLead = new Lead(
            FirstName = 'Extra',
            LastName = 'Attach',
            Company = 'Test Company',
            PandaDoc_HIPAA_ID__c = 'docExtra1'
        );
        insert testLead;

        Test.setMock(HttpCalloutMock.class, new HttpCalloutMockExtraAttachments());

        Test.startTest();
        System.enqueueJob(new PandaDocHIPAAWebhookHandler.PandaDocFetchExtraAttachmentsQueueable(
            'docExtra1',
            'document.completed',
            '{"test": "payload"}'
        ));
        Test.stopTest();

        List<Api_Log__c> logs = [SELECT Response_Code__c FROM Api_Log__c WHERE Response_Code__c = 'SUCCESS'];
    }

    @isTest static void testExtraAttachmentsQueueable_DetailsFailed() {
        Test.setMock(HttpCalloutMock.class, new HttpCalloutMockExtraAttachmentsDetailsFail());

        Test.startTest();
        System.enqueueJob(new PandaDocHIPAAWebhookHandler.PandaDocFetchExtraAttachmentsQueueable(
            'docFail',
            'document.completed',
            '{"test": "payload"}'
        ));
        Test.stopTest();

        List<Api_Log__c> logs = [SELECT Response_Body__c FROM Api_Log__c];
        Boolean found = false;
        for (Api_Log__c log : logs) {
            if (log.Response_Body__c != null && log.Response_Body__c.contains('Failed to fetch document details')) {
                found = true;
                break;
            }
        }
        System.assert(found, 'Should log details fetch failure');
    }

    @isTest static void testExtraAttachmentsQueueable_NoFields() {
        Test.setMock(HttpCalloutMock.class, new HttpCalloutMockExtraAttachmentsNoFields());

        Test.startTest();
        System.enqueueJob(new PandaDocHIPAAWebhookHandler.PandaDocFetchExtraAttachmentsQueueable(
            'docNoFields',
            'document.completed',
            '{"test": "payload"}'
        ));
        Test.stopTest();

        List<Api_Log__c> logs = [SELECT Response_Body__c FROM Api_Log__c];
        Boolean found = false;
        for (Api_Log__c log : logs) {
            if (log.Response_Body__c != null && log.Response_Body__c.contains('No fields found')) {
                found = true;
                break;
            }
        }
        System.assert(found, 'Should log no fields found');
    }

    @isTest static void testExtraAttachmentsQueueable_AttachmentDownloadFails() {
        Lead testLead = new Lead(
            FirstName = 'Fail',
            LastName = 'Download',
            Company = 'Test Company',
            PandaDoc_HIPAA_ID__c = 'docFailDownload'
        );
        insert testLead;

        Test.setMock(HttpCalloutMock.class, new HttpCalloutMockExtraAttachmentsDownloadFail());

        Test.startTest();
        System.enqueueJob(new PandaDocHIPAAWebhookHandler.PandaDocFetchExtraAttachmentsQueueable(
            'docFailDownload',
            'document.completed',
            '{"test": "payload"}'
        ));
        Test.stopTest();

        List<Api_Log__c> logs = [SELECT Response_Body__c FROM Api_Log__c];
        Boolean found = false;
        for (Api_Log__c log : logs) {
            if (log.Response_Body__c != null && log.Response_Body__c.contains('Failed to download attachment')) {
                found = true;
                break;
            }
        }
        System.assert(found, 'Should log attachment download failure');
    }

    @isTest static void testQueueable_RetrySuccess() {
        Blob pdfBlob = Blob.valueOf('Test PDF content');

        Test.startTest();
        System.enqueueJob(new PandaDocHIPAAWebhookHandler.PandaDocAttachPdfQueueable('docRetry1', 'TestDoc', pdfBlob, 0, true));
        Test.stopTest();

        List<Api_Log__c> logs = [SELECT Response_Code__c FROM Api_Log__c];
        System.assert(!logs.isEmpty(), 'Should create logs during retry attempts');
    }

    @isTest static void testHandleWebhook_InvalidJson() {
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/PandaDocHIPAAWebhook';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('invalid-json');
        RestContext.request = req;

        Test.startTest();
        PandaDocHIPAAWebhookHandler.handleWebhook();
        Test.stopTest();
    }

    @isTest static void testQueueable_Execute_ExceptionHandling() {
        Lead l = new Lead(FirstName='Ex', LastName='Test', Company='TestCo', PandaDoc_HIPAA_ID__c='docError');
        insert l;

        Blob nullBlob = null;
        Test.startTest();
        System.enqueueJob(new PandaDocHIPAAWebhookHandler.PandaDocAttachPdfQueueable('docError', 'DocName', nullBlob, 0, True));
        Test.stopTest();
    }

    @isTest static void testLogWebhookDirect() {
        Test.startTest();
        PandaDocHIPAAWebhookHandler.logWebhook(
            'UnitTest Source',
            'document.completed',
            '{"id":"doc789"}',
            'SUCCESS',
            'PDF attached to lead'
        );
        Test.stopTest();

        List<Api_Log__c> logs = [SELECT Response_Code__c, Response_Body__c FROM Api_Log__c];
        System.assert(!logs.isEmpty(), 'Expected at least one Api_Log__c record');
        Boolean found = false;
        for (Api_Log__c log : logs) {
            if (log.Response_Code__c == 'SUCCESS' && log.Response_Body__c == 'PDF attached to lead') {
                found = true;
                break;
            }
        }
        System.assert(found, 'Did not find expected SUCCESS log');
    }

    @isTest static void testWebhookLog_RedirectUrlNull() {
        Test.setMock(HttpCalloutMock.class, new HttpCalloutMockRedirectNull());
        String payloadJson = '[{"event":"document.completed","data":{"id":"doc123","name":"TestDoc","status":"document.completed"}}]';

        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/PandaDocHIPAAWebhook';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(payloadJson);
        RestContext.request = req;

        Test.startTest();
        PandaDocHIPAAWebhookHandler.handleWebhook();
        Test.stopTest();
    }

    @isTest static void testWebhookLog_InitialRequestException() {
        Test.setMock(HttpCalloutMock.class, new HttpCalloutMockThrows());
        String payloadJson = '[{"event":"document.completed","data":{"id":"docFail1","name":"DocName","status":"document.completed"}}]';
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/PandaDocHIPAAWebhook';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(payloadJson);
        RestContext.request = req;

        Test.startTest();
        PandaDocHIPAAWebhookHandler.handleWebhook();
        Test.stopTest();
    }

    @isTest static void testWebhookLog_FinalRequestFailed() {
        Test.setMock(HttpCalloutMock.class, new HttpCalloutMockRedirectBadFinal());
        String payloadJson = '[{"event":"document.completed","data":{"id":"docFail3","name":"DocName","status":"document.completed"}}]';
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/PandaDocHIPAAWebhook';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(payloadJson);
        RestContext.request = req;

        Test.startTest();
        PandaDocHIPAAWebhookHandler.handleWebhook();
        Test.stopTest();
    }

    @isTest static void testWebhookLog_SuccessDirect200() {
        Lead testLead = new Lead(FirstName='Direct', LastName='Success', Company='Co', PandaDoc_HIPAA_ID__c='docSuccess1');
        insert testLead;

        Test.setMock(HttpCalloutMock.class, new HttpCalloutMockDirect200());
        String payloadJson = '[{"event":"document.completed","data":{"id":"docSuccess1","name":"DocName","status":"document.completed"}}]';
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/PandaDocHIPAAWebhook';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(payloadJson);
        RestContext.request = req;

        Test.startTest();
        PandaDocHIPAAWebhookHandler.handleWebhook();
        Test.stopTest();
    }

    private class HttpCalloutMockImpl302 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            if (req.getEndpoint().contains('/download')) {
                res.setStatusCode(302);
                res.setHeader('Location', 'https://dummyredirecturl.com/pdf');
            } else if (req.getEndpoint() == 'https://dummyredirecturl.com/pdf') {
                res.setStatusCode(200);
                res.setBodyAsBlob(Blob.valueOf('Fake PDF content'));
            } else {
                res.setStatusCode(404);
            }
            return res;
        }
    }

    private class HttpCalloutMockRedirectNull implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(302);
            res.setHeader('Location', null);
            return res;
        }
    }

    private class HttpCalloutMockThrows implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            throw new CalloutException('Simulated callout failure');
        }
    }

    private class HttpCalloutMockRedirectBadFinal implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            if (req.getEndpoint().contains('/download')) {
                res.setStatusCode(302);
                res.setHeader('Location', 'https://redirect.com/pdf');
            } else if (req.getEndpoint().equals('https://redirect.com/pdf')) {
                res.setStatusCode(500);
            }
            return res;
        }
    }

    private class HttpCalloutMockDirect200 implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBodyAsBlob(Blob.valueOf('PDF content'));
            return res;
        }
    }

    private class HttpCalloutMockExtraAttachments implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            if (req.getEndpoint().contains('/details')) {
                res.setStatusCode(200);
                String detailsJson = '{"fields":[{"value":{"url":"https://test.com/file.pdf","name":"test.pdf"}}]}';
                res.setBody(detailsJson);
            } else if (req.getEndpoint().contains('test.com/file.pdf')) {
                res.setStatusCode(200);
                res.setBodyAsBlob(Blob.valueOf('Extra attachment content'));
            }
            return res;
        }
    }

    private class HttpCalloutMockExtraAttachmentsDetailsFail implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            return res;
        }
    }

    private class HttpCalloutMockExtraAttachmentsNoFields implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"status":"completed"}');
            return res;
        }
    }

    private class HttpCalloutMockExtraAttachmentsDownloadFail implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            if (req.getEndpoint().contains('/details')) {
                res.setStatusCode(200);
                String detailsJson = '{"fields":[{"value":{"url":"https://test.com/fail.pdf","name":"fail.pdf"}}]}';
                res.setBody(detailsJson);
            } else {
                res.setStatusCode(404);
            }
            return res;
        }
    }
}