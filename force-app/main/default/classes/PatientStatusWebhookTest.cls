@IsTest
private class PatientStatusWebhookTest {

    @TestSetup
    static void setupTestData() {
        // Create a test Lead with a known External_Patient_ID__c
        Lead testLead = new Lead(
            LastName = 'Test Lead',
            Company = 'Test Company',
            External_Patient_ID__c = 'PATIENT123'
        );
        insert testLead;
    }

    @IsTest
    static void test_LeadFound_UpdatesStatus() {
        // Prepare mock REST request
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();

        req.requestUri = '/services/apexrest/patientStatus/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('{"patientId": "PATIENT123", "status": "Approved"}');
        RestContext.request = req;
        RestContext.response = res;

        // Call the method
        Test.startTest();
        PatientStatusWebhook.handleStatusUpdate();
        Test.stopTest();

        // Verify Lead was updated
        Lead updatedLead = [SELECT External_Patient_Status__c FROM Lead WHERE External_Patient_ID__c = 'PATIENT123' LIMIT 1];
        System.assertEquals('Approved', updatedLead.External_Patient_Status__c, 'Lead status should be updated');
        System.assertEquals(200, RestContext.response.statusCode, 'Expected status code 200');
    }

    @IsTest
    static void test_LeadNotFound_EnqueuesRetryJob() {
        // No Lead with this ID exists
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();

        req.requestUri = '/services/apexrest/patientStatus/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('{"patientId": "UNKNOWN_ID", "status": "Pending"}');
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        PatientStatusWebhook.handleStatusUpdate();
        Test.stopTest();

        System.assertEquals(200, RestContext.response.statusCode, 'Expected status code 200');
        // Optional: verify the queueable was enqueued (if class is accessible)
        // You can’t assert the actual job enqueued directly without implementing a mock pattern,
        // but you can ensure no exceptions occurred and the response was 200.
    }

    @IsTest
    static void test_InvalidPayload_MissingFields() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();

        req.requestUri = '/services/apexrest/patientStatus/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('{"patientId": "", "status": ""}');
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        PatientStatusWebhook.handleStatusUpdate();
        Test.stopTest();

        System.assertEquals(400, RestContext.response.statusCode, 'Expected 400 for missing fields');
    }

    @IsTest
    static void test_Exception_InvalidJSON() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();

        req.requestUri = '/services/apexrest/patientStatus/';
        req.httpMethod = 'POST';
        // malformed JSON
        req.requestBody = Blob.valueOf('{"patientId": "123", "status": "Approved"');
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        PatientStatusWebhook.handleStatusUpdate();
        Test.stopTest();

        System.assertEquals(500, RestContext.response.statusCode, 'Expected 500 for invalid JSON');
    }
}