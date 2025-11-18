@isTest
private class RelativeAssociateResultTest {
    private static Integer statusCode = 200;
    private static String responseBody = '';
    private static String requestBody;
    private static String requestEndpoint;

    private class RelativeAssociateMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            requestBody = req.getBody();
            requestEndpoint = req.getEndpoint();

            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(statusCode);
            res.setBody(responseBody);
            return res;
        }
    }

    private static void setMockResponse(Integer code, String body) {
        statusCode = code;
        responseBody = body;
    }

    @TestSetup
    static void makeData() {
        // Create a Client record for the test
        Client__c testClient = new Client__c(
            Name = 'John Associate'
        );
        insert testClient;

        Progress__c testProgress = new Progress__c(
            Name = 'Test Progress',
            Client__c = testClient.Id
        );
        insert testProgress;
    }

    /**
    * @description Tests the happy path with all optional IDs present on the Client.
    */
    @isTest
    static void testSuccess_WithAllIds() {
        Client__c testClient = [SELECT Id FROM Client__c LIMIT 1];
        testClient.vis_unique_id__c = 'vis_test_123';
        testClient.mongo_id__c = 'mongo_raw_456';
        update testClient;

        String successBody = JSON.serialize(new Map<String, Object>{
            'mongodb_details' => new Map<String, Object>{'message' => 'Relative Search Complete'}
        });
        setMockResponse(200, successBody);
        Test.setMock(HttpCalloutMock.class, new RelativeAssociateMock());

        Test.startTest();
        RelativeAssociateResult.startFromClientRecord(testClient.Id);
        Test.stopTest();

        Client__c updatedClient = [SELECT mongo_status_message__c FROM Client__c WHERE Id = :testClient.Id];
        System.assertEquals('Relative Search Complete', updatedClient.mongo_status_message__c, 'Mongo status message was not updated.');

        Map<String, Object> sentPayload = (Map<String, Object>)JSON.deserializeUntyped(requestBody);
        System.assertEquals('vis_test_123', sentPayload.get('unique_id'), 'Payload did not contain the correct unique_id.');
        System.assert(requestEndpoint.contains('?raw_response_id=mongo_raw_456'), 'Endpoint is missing the mongo_id query parameter.');
    }

    /**
    * @description Tests a successful call when the Client is missing optional IDs.
    */
    @isTest
    static void testSuccess_WithoutOptionalIds() {
        Client__c testClient = [SELECT Id FROM Client__c LIMIT 1];

        String successBody = JSON.serialize(new Map<String, Object>{
            'mongodb_details' => new Map<String, Object>{'message' => 'Success with minimal data'}
        });
        setMockResponse(200, successBody);
        Test.setMock(HttpCalloutMock.class, new RelativeAssociateMock());

        Test.startTest();
        RelativeAssociateResult.startFromClientRecord(testClient.Id);
        Test.stopTest();
        
        Client__c updatedClient = [SELECT mongo_status_message__c FROM Client__c WHERE Id = :testClient.Id];
        System.assertEquals('Success with minimal data', updatedClient.mongo_status_message__c);
        System.assertEquals('{}', requestBody, 'Payload should be empty when vis_unique_id is missing.');
        System.assert(!requestEndpoint.contains('?'), 'Endpoint should not have query parameters when mongo_id is missing.');
    }

    /**
    * @description Verifies that the Progress record is updated to 'Completed' on a successful API call.
    */
    @isTest
    static void testProgressUpdate_OnSuccess() {
        Client__c testClient = [SELECT Id FROM Client__c LIMIT 1];
        Progress__c testProgress = [SELECT Id FROM Progress__c LIMIT 1];

        String successBody = JSON.serialize(new Map<String, Object>{
            'mongodb_details' => new Map<String, Object>{'message' => 'Success'}
        });
        setMockResponse(200, successBody);
        Test.setMock(HttpCalloutMock.class, new RelativeAssociateMock());

        Test.startTest();
        RelativeAssociateResult.startFromClientRecord(testClient.Id);
        Test.stopTest();

        Progress__c updatedProgress = [SELECT Step_8_Status__c, Step_8_Notes__c FROM Progress__c WHERE Id = :testProgress.Id];
        System.assertEquals('Completed', updatedProgress.Step_8_Status__c, 'Progress status should be Completed.');
        System.assert(updatedProgress.Step_8_Notes__c.contains('Success'), 'Progress notes should contain the MongoDB message.');
    }

    /**
    * @description Verifies that the Progress record is updated to 'Error' when the API response is malformed.
    */
    @isTest
    static void testProgressUpdate_OnProcessingError() {
        Client__c testClient = [SELECT Id FROM Client__c LIMIT 1];
        Progress__c testProgress = [SELECT Id FROM Progress__c LIMIT 1];

        String malformedBody = '{"bad json}';
        setMockResponse(200, malformedBody);
        Test.setMock(HttpCalloutMock.class, new RelativeAssociateMock());

        Test.startTest();
        RelativeAssociateResult.startFromClientRecord(testClient.Id);
        Test.stopTest();

        Progress__c updatedProgress = [SELECT Step_8_Status__c, Step_8_Notes__c FROM Progress__c WHERE Id = :testProgress.Id];
        System.assertEquals('Error', updatedProgress.Step_8_Status__c, 'Progress status should be Error.');
        System.assert(updatedProgress.Step_8_Notes__c.contains('Error processing Relative Associate response'), 'Progress notes should contain the error message.');
    }
}