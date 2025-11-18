@isTest
public class PostBackWebhookTest {
    private class successMock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody('{"success": true}');
            return res;
        }
    }
    private class failureMock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(400);
            res.setBody('{"success": false}');
            return res;
        }
    }
    public class TestSchedulableContext implements SchedulableContext {
        private Id triggerId;
        // Implement the methods of SchedulableContext
        public Id getTriggerId() {
            return this.triggerId; // Return any desired trigger ID for testing
        }
        public void setTriggerId(String triggerId){
            this.triggerId = triggerId;
        }
        // Implement other methods if needed
    }

    private class baltoSuccessMock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Disposition', 'attachment; filename=text.txt');
            res.setBody('{"success": true,"intakeId": "a042E00001DPi1SQAT","call_ids": [123], "token": "1234567890", "file_size": 1234567890, "audio_file": "test.txt",'+ 
        '"id": "123", "error" :"error message"}');
            return res;
        }
    }

    @isTest
    static void testSuccessCase0()
    {
        Test.setMock(HttpCalloutMock.class, new successMock());
        SchedulableContext sc = null;
        PostBackWebhook pbwh = new PostBackWebhook('test_123',0);
        pbwh.execute(sc);
        Test.startTest();
    }
    @isTest
    static void testFailureCase0()
    {
        Test.setMock(HttpCalloutMock.class, new failureMock());
        new PostBackWebhook('test_123',0);
        Test.startTest();
    }
    @isTest
    static void testSuccessCase1()
    {
        SchedulableContext sc = null;
        PostBackWebhook pbwh = new PostBackWebhook('test_123',1);
        pbwh.execute(sc);
        Test.startTest();
    }
    @isTest
    static void testSuccessCase2()
    {
        // pbwh.execute(sc);
        Test.startTest();
        SchedulableContext sc = new TestSchedulableContext();
        // Test.startTest();
        PostBackWebhook pbwh = new PostBackWebhook('TEST',2,'TEST');
        pbwh.execute(sc);
        
        Test.stopTest();
    }
    @isTest
    static void testSuccessCase3(){
        Test.startTest();
        SchedulableContext sc = new TestSchedulableContext();
        // Test.startTest();
        PostBackWebhook pbwh = new PostBackWebhook('TEST',3,'TEST');
        pbwh.execute(sc);
        
        Test.stopTest();
    }
    @isTest
    static void testSuccessCase4(){
        Test.startTest();
        SchedulableContext sc = new TestSchedulableContext();
        // Test.startTest();
        PostBackWebhook pbwh = new PostBackWebhook('TEST',4);
        pbwh.execute(sc);
        
        Test.stopTest();
    }
    @isTest
    static void testSuccessCallCase5(){
        Test.startTest();
        SchedulableContext sc = new TestSchedulableContext();
        // Test.startTest();
        PostBackWebhook pbwh = new PostBackWebhook(5,'TEST','TEST','TEST');
        pbwh.execute(sc);
        
        Test.stopTest();
    }
    @isTest
    static void testSuccessCallCase6(){
        Test.startTest();
        SchedulableContext sc = new TestSchedulableContext();
        // Test.startTest();
        PostBackWebhook pbwh = new PostBackWebhook('TEST',6);
        pbwh.execute(sc);
        
        Test.stopTest();
    }
    @isTest
    static void testSuccessCallCase7(){
        Test.setMock(HttpCalloutMock.class, new baltoSuccessMock());
        Test.startTest();
        SchedulableContext sc = new TestSchedulableContext();
        Map<String, Object> postbackMapTranscript = new Map<String, Object>();
        postbackMapTranscript.put('clientId', 'clientId');
        postbackMapTranscript.put('phone', 'phone');
        postbackMapTranscript.put('callId', 123);
        postbackMapTranscript.put('startDate', 'startDate');
        // Test.startTest();
        PostBackWebhook pbwh = new PostBackWebhook(postbackMapTranscript,7);
        pbwh.execute(sc);
        
        Test.stopTest();
    }
    @isTest
    static void testSuccessCallCase8(){
        Test.setMock(HttpCalloutMock.class, new baltoSuccessMock());
        Test.startTest();
        SchedulableContext sc = new TestSchedulableContext();
        Map<String,Object> postbackMapAudio = new Map<String,Object>();
        postbackMapAudio.put('callId', 123);
        postbackMapAudio.put('clientId', 'clientId');
        // Test.startTest();
        PostBackWebhook pbwh = new PostBackWebhook(postbackMapAudio,8);
        pbwh.execute(sc);
        
        Test.stopTest();
    }

    @isTest
    static void testSuccessCallDefaultCase(){
        Test.startTest();
        SchedulableContext sc = new TestSchedulableContext();
        // Test.startTest();
        PostBackWebhook pbwh = new PostBackWebhook('TEST',-1);
        pbwh.execute(sc);
        
        Test.stopTest();
    }

    
}