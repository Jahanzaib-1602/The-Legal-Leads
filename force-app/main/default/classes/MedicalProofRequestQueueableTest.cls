@IsTest
private class MedicalProofRequestQueueableTest {

    private static HttpRequest lastRequest;

    private class SmsMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            MedicalProofRequestQueueableTest.lastRequest = req;

            HttpResponse res = new HttpResponse();
            res.setStatusCode(202);
            res.setBody('{"message":"ok"}');
            return res;
        }
    }

    @IsTest
    static void testQueueable_WithPhoneNumber() {
        Lead l = new Lead(
            LastName = 'Test Lead',
            Company  = 'Test Company',
            Status   = 'Open - Not Contacted',
            Phone    = '1234567890'  
        );
        insert l;

        lastRequest = null;
        Test.setMock(HttpCalloutMock.class, new SmsMock());

        Test.startTest();
        Id jobId = System.enqueueJob(new MedicalProofRequestQueueable(l.Id));
        Test.stopTest(); // This executes the queued job

        System.assertNotEquals(
            null,
            lastRequest,
            'The queueable should make an HTTP callout when a phone number exists.'
        );

        // extra optional checks
        System.assertEquals('POST', lastRequest.getMethod());
        System.assertEquals(
            'https://api.messagemedia.com/v1/messages',
            lastRequest.getEndpoint()
        );

        String body = lastRequest.getBody();
        System.assert(
            body.contains('+11234567890'),
            'Request body should contain destination_number with +1 prefix.'
        );
    }

    @IsTest
    static void testQueueable_WithoutPhoneNumber() {
        Lead l = new Lead(
            LastName = 'No Phone Lead',
            Company  = 'Test Company',
            Status   = 'Open - Not Contacted'
        );
        insert l;

        lastRequest = null;
        Test.setMock(HttpCalloutMock.class, new SmsMock());

        Test.startTest();
        System.enqueueJob(new MedicalProofRequestQueueable(l.Id));
        Test.stopTest();

        System.assertEquals(
            null,
            lastRequest,
            'No HTTP callout should be made when phone number is blank.'
        );
    }
}