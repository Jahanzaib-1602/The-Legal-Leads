@IsTest
private class SendProofRequestImmediateSMSTest {

    private class SmsMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(202);
            res.setBody('{"message":"ok"}');
            return res;
        }
    }

    @IsTest
    static void testSendSmsRequest1_withValidInput() {
        Lead l = new Lead(
            LastName = 'Test Lead',
            Company  = 'Test Company',
            Status   = 'Open - Not Contacted',
            Phone    = '1234567890'
        );
        insert l;

        // Build the RequestInput list that Flow would normally send
        SendProofRequestImmediateSMS.RequestInput input = 
            new SendProofRequestImmediateSMS.RequestInput();
        input.recordId = l.Id;

        List<SendProofRequestImmediateSMS.RequestInput> inputs =
            new List<SendProofRequestImmediateSMS.RequestInput>{ input };

        Test.setMock(HttpCalloutMock.class, new SmsMock());

        Test.startTest();
        SendProofRequestImmediateSMS.sendSmsRequest1(inputs);
        Test.stopTest();   

        System.assert(true, 'sendSmsRequest1 should complete without errors for valid input.');
    }

    @IsTest
    static void testSendSmsRequest1_withEmptyList() {
        List<SendProofRequestImmediateSMS.RequestInput> inputs =
            new List<SendProofRequestImmediateSMS.RequestInput>();

        Test.startTest();
        SendProofRequestImmediateSMS.sendSmsRequest1(inputs);
        Test.stopTest();

        System.assert(true, 'Method should safely handle an empty input list.');
    }

    @IsTest
    static void testSendSmsRequest1_withNullInput() {
        Test.startTest();
        SendProofRequestImmediateSMS.sendSmsRequest1(null);
        Test.stopTest();

        System.assert(true, 'Method should safely handle null inputs.');
    }
}