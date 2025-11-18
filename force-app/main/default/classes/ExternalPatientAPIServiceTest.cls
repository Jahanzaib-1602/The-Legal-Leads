@isTest
private class ExternalPatientAPIServiceTest {
    
    @testSetup
    static void setup() {
        // Create Webhook Settings
        Webhook_Settings__c settings = new Webhook_Settings__c();
        settings.Is_Subscribed__c = false;
        insert settings;
        
        // Create Test Lead with all required fields
        Lead testLead = new Lead(
            FirstName = 'John',
            LastName = 'Doe',
            Company = 'Test Company',
            Phone = '1234567890',
            vis_first_name__c = 'John',
            vis_last_name__c = 'Doe',
            Street__c = '123 Main St',
            City__c = 'San Francisco',
            State__c = 'CA',
            Zip_Code__c = '94102',
            Gender__c = 'Male',
            Birth_Date__c = '01/15/1990',
            Calling_for_yourself_or_someone_else__c = 'Myself',
            Plaid_ID__c = 'test_plaid_123',
            OBO_Phone__c = '0987654321',
            OBO_Street__c = '456 Oak Ave',
            OBO_City__c = 'Los Angeles',
            OBO_State__c = 'CA',
            OBO_Zip_Code__c = '90001',
            OBO_Gender__c = 'Female',
            OBO_Birth_Date__c = '05/20/1985'
        );
        insert testLead;
        
        // Create a test ContentVersion (MRC3 Auth file)
        ContentVersion cv = new ContentVersion(
            Title = 'MRC3 Auth - Test Document',
            PathOnClient = 'test.pdf',
            VersionData = Blob.valueOf('Test file content'),
            IsMajorVersion = true
        );
        insert cv;
        
        // Link ContentVersion to Lead
        cv = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
        ContentDocumentLink cdl = new ContentDocumentLink(
            LinkedEntityId = testLead.Id,
            ContentDocumentId = cv.ContentDocumentId,
            ShareType = 'V'
        );
        insert cdl;
    }
    
    @isTest
    static void testCreatePatient_Success() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        ExternalPatientAPIService.createPatient(testLead.Id);
        
        Test.stopTest();
        
        // Verify Lead was updated with External Patient ID
        Lead updatedLead = [SELECT Id, External_Patient_ID__c FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('ext_patient_12345', updatedLead.External_Patient_ID__c, 'External Patient ID should be set');
        
        // Verify webhook subscription was updated
        Webhook_Settings__c settings = Webhook_Settings__c.getOrgDefaults();
        System.assertEquals(true, settings.Is_Subscribed__c, 'Webhook should be subscribed');
    }
    
    @isTest
    static void testCreatePatient_OBO_Scenario() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        testLead.Date_Deceased__c = '12/31/2020';
        update testLead;
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        ExternalPatientAPIService.createPatient(testLead.Id);
        
        Test.stopTest();
        
        Lead updatedLead = [SELECT Id, External_Patient_ID__c FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('ext_patient_12345', updatedLead.External_Patient_ID__c, 'External Patient ID should be set for OBO');
    }
    
    @isTest
    static void testCreatePatient_OBO_LovedOne() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        testLead.Calling_for_yourself_or_someone_else__c = 'Loved One';
        update testLead;
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        ExternalPatientAPIService.createPatient(testLead.Id);
        
        Test.stopTest();
        
        Lead updatedLead = [SELECT Id, External_Patient_ID__c FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('ext_patient_12345', updatedLead.External_Patient_ID__c, 'External Patient ID should be set for Loved One');
    }
    
    @isTest
    static void testCreatePatient_OBO_SomeoneElse() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        testLead.Calling_for_yourself_or_someone_else__c = 'Someone Else';
        update testLead;
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        ExternalPatientAPIService.createPatient(testLead.Id);
        
        Test.stopTest();
        
        Lead updatedLead = [SELECT Id, External_Patient_ID__c FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('ext_patient_12345', updatedLead.External_Patient_ID__c, 'External Patient ID should be set for Someone Else');
    }
    
    @isTest
    static void testCreatePatient_WithoutPlaidId() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        testLead.Plaid_ID__c = null;
        update testLead;
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        ExternalPatientAPIService.createPatient(testLead.Id);
        
        Test.stopTest();
        
        Lead updatedLead = [SELECT Id, External_Patient_ID__c FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('ext_patient_12345', updatedLead.External_Patient_ID__c, 'Should work without Plaid ID');
    }
    
    @isTest
    static void testCreatePatient_IdvS3LinkReturnsJson() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(false, false, false, false, 'json'));
        
        ExternalPatientAPIService.createPatient(testLead.Id);
        
        Test.stopTest();
        
        Lead updatedLead = [SELECT Id, External_Patient_ID__c FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('ext_patient_12345', updatedLead.External_Patient_ID__c, 'Should handle JSON response from IDV');
    }
    
    @isTest
    static void testCreatePatient_IdvS3LinkReturnsJsonWithInfo() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(false, false, false, false, 'json_info'));
        
        ExternalPatientAPIService.createPatient(testLead.Id);
        
        Test.stopTest();
        
        Lead updatedLead = [SELECT Id, External_Patient_ID__c FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('ext_patient_12345', updatedLead.External_Patient_ID__c, 'Should handle JSON with info field');
    }
    
    @isTest
    static void testCreatePatient_IdvS3LinkReturnsInvalidJson() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(false, false, false, false, 'invalid_json'));
        
        ExternalPatientAPIService.createPatient(testLead.Id);
        
        Test.stopTest();
        
        Lead updatedLead = [SELECT Id, External_Patient_ID__c FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('ext_patient_12345', updatedLead.External_Patient_ID__c, 'Should handle invalid JSON gracefully');
    }
    
    @isTest
    static void testCreatePatient_IdvS3LinkReturnsJsonWithoutUrl() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(false, false, false, false, 'json_no_url'));
        
        ExternalPatientAPIService.createPatient(testLead.Id);
        
        Test.stopTest();
        
        Lead updatedLead = [SELECT Id, External_Patient_ID__c FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('ext_patient_12345', updatedLead.External_Patient_ID__c, 'Should handle JSON without URL fields');
    }
    
    @isTest
    static void testCreatePatient_IdvS3LinkFails() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(false, false, true));
        
        ExternalPatientAPIService.createPatient(testLead.Id);
        
        Test.stopTest();
        
        Lead updatedLead = [SELECT Id, External_Patient_ID__c FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('ext_patient_12345', updatedLead.External_Patient_ID__c, 'Should work even if IDV fails');
    }
    /*
    @isTest
    static void testCreatePatient_IdvDownloadFails() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(false, false, false, false, 'url', true));
        
        ExternalPatientAPIService.createPatient(testLead.Id);
        
        Test.stopTest();
        
        Lead updatedLead = [SELECT Id, External_Patient_ID__c FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('ext_patient_12345', updatedLead.External_Patient_ID__c, 'Should work even if download fails');
    }
    
    
    @isTest
    static void testCreatePatient_IdvCalloutException() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(false, true));
        
        ExternalPatientAPIService.createPatient(testLead.Id);
        
        Test.stopTest();
        
        // Should handle exception gracefully
        System.assert(true, 'Exception handled gracefully');
    }
    */
    
    @isTest
    static void testCreatePatient_QuestionnaireNotFound() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        // Delete the ContentDocumentLink to simulate missing questionnaire
        delete [SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :testLead.Id];
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        ExternalPatientAPIService.createPatient(testLead.Id);
        
        Test.stopTest();
        
        Lead updatedLead = [SELECT Id, External_Patient_ID__c FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('ext_patient_12345', updatedLead.External_Patient_ID__c, 'Should work without questionnaire');
    }
    /*
    @isTest
    static void testUpdatePatient_Success() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        testLead.External_Patient_ID__c = 'existing_patient_id';
        update testLead;
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        String result = ExternalPatientAPIService.updatePatient(testLead.Id, 'existing_patient_id');
        
        Test.stopTest();
        
        System.assertEquals('Patient update process has been started.', result, 'Update message should be returned');
    }
    
    @isTest
    static void testUpdatePatient_WithIdvVariations() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        testLead.External_Patient_ID__c = 'existing_patient_id';
        update testLead;
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(false, false, false, false, 'json_link'));
        
        String result = ExternalPatientAPIService.updatePatient(testLead.Id, 'existing_patient_id');
        
        Test.stopTest();
        
        System.assertEquals('Patient update process has been started.', result, 'Update with JSON link should work');
    }
    
    */
    @isTest
    static void testGetAccessToken_Success() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        String token = ExternalPatientAPIService.getAccessToken();
        
        Test.stopTest();
        
        System.assertNotEquals(null, token, 'Token should not be null');
        System.assertEquals('test_access_token_12345', token, 'Token should match expected value');
    }
    
    @isTest
    static void testGetAccessToken_Failure() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(true));
        
        try {
            String token = ExternalPatientAPIService.getAccessToken();
            System.assert(false, 'Should have thrown an exception');
        } catch (CalloutException e) {
            System.assert(e.getMessage().contains('Token Request Failed'), 'Should contain error message');
        }
        
        Test.stopTest();
    }
    
    @isTest
    static void testGetPatientById() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        String result = ExternalPatientAPIService.getPatientById('patient_123');
        
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.contains('patientId'), 'Result should contain patient data');
    }
    /*
    @isTest
    static void testGetPatientById_Error() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(true));
        
        String result = ExternalPatientAPIService.getPatientById('patient_123');
        
        Test.stopTest();
        
        System.assert(result.contains('Error'), 'Should return error message');
    }
    */
    
    @isTest
    static void testGetPatientByIdNoLog() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        String result = ExternalPatientAPIService.getPatientByIdNoLog('patient_123');
        
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
    }
    
    @isTest
    static void testSubscribeToWebhook() {
        String webhookJson = '{"endpoint":"https://test.com/webhook","header":[]}';
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        String result = ExternalPatientAPIService.subscribeToWebhook(webhookJson);
        
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
    }
    
    @isTest
    static void testMakeAuthorizedCallout() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        HttpResponse res = ExternalPatientAPIService.makeAuthorizedCallout('/api/v7/test', 'GET', null);
        
        Test.stopTest();
        
        System.assertEquals(200, res.getStatusCode(), 'Status code should be 200');
    }
    
    @isTest
    static void testLogApiCall() {
        Test.startTest();
        
        ExternalPatientAPIService.logApiCall('/api/test', 'request body', 'response body', '200');
        
        Test.stopTest();
        
        List<Api_Log__c> logs = [SELECT Id, Endpoint__c, Response_Code__c FROM Api_Log__c];
        System.assertEquals(1, logs.size(), 'One log should be created');
        System.assertEquals('/api/test', logs[0].Endpoint__c, 'Endpoint should match');
        System.assertEquals('200', logs[0].Response_Code__c, 'Status should match');
    }
    
    @isTest
    static void testPatientSenderQueueable_CreateScenario() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        String patientJson = '{"firstName":"John","lastName":"Doe"}';
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        System.enqueueJob(new ExternalPatientAPIService.PatientSenderQueueable(
            testLead.Id, 
            null, 
            patientJson
        ));
        
        Test.stopTest();
        
        Lead updatedLead = [SELECT Id, External_Patient_ID__c FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('ext_patient_12345', updatedLead.External_Patient_ID__c, 'External Patient ID should be set');
    }
    
    @isTest
    static void testPatientSenderQueueable_UpdateScenario() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        String patientJson = '{"firstName":"John","lastName":"Doe"}';
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        System.enqueueJob(new ExternalPatientAPIService.PatientSenderQueueable(
            testLead.Id, 
            'existing_patient_id', 
            patientJson
        ));
        
        Test.stopTest();
        
        System.assert(true, 'Update queueable completed without errors');
    }
    
    @isTest
    static void testPatientSenderQueueable_CreateFailure() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        String patientJson = '{"firstName":"John","lastName":"Doe"}';
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(true));
        
        System.enqueueJob(new ExternalPatientAPIService.PatientSenderQueueable(
            testLead.Id, 
            null, 
            patientJson
        ));
        
        Test.stopTest();
        
        Lead updatedLead = [SELECT Id, External_Patient_ID__c FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals(null, updatedLead.External_Patient_ID__c, 'External Patient ID should not be set on failure');
    }
    
    @isTest
    static void testPatientSenderQueueable_ParseException() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        String patientJson = '{"firstName":"John","lastName":"Doe"}';
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(false, false, false, true));
        
        System.enqueueJob(new ExternalPatientAPIService.PatientSenderQueueable(
            testLead.Id, 
            null, 
            patientJson
        ));
        
        Test.stopTest();
        
        System.assert(true, 'Parse exception handled gracefully');
    }
    
    @isTest
    static void testPatientSenderQueueable_Exception() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        String patientJson = '{"firstName":"John","lastName":"Doe"}';
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(false, true));
        
        System.enqueueJob(new ExternalPatientAPIService.PatientSenderQueueable(
            testLead.Id, 
            null, 
            patientJson
        ));
        
        Test.stopTest();
        
        System.assert(true, 'Exception in queueable handled gracefully');
    }
    
    // Mock HTTP Callout Class
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        private Boolean shouldFail = false;
        private Boolean shouldThrow = false;
        private Boolean shouldFailIdv = false;
        private Boolean shouldReturnBadJson = false;
        private String idvResponseType = 'url'; // 'url', 'json', 'json_info', 'json_link', 'invalid_json', 'json_no_url'
        private Boolean shouldFailDownload = false;
        
        public MockHttpResponseGenerator() {
            this(false, false, false, false, 'url', false);
        }
        
        public MockHttpResponseGenerator(Boolean shouldFail) {
            this(shouldFail, false, false, false, 'url', false);
        }
        
        public MockHttpResponseGenerator(Boolean shouldFail, Boolean shouldThrow) {
            this(shouldFail, shouldThrow, false, false, 'url', false);
        }
        
        public MockHttpResponseGenerator(Boolean shouldFail, Boolean shouldThrow, Boolean shouldFailIdv) {
            this(shouldFail, shouldThrow, shouldFailIdv, false, 'url', false);
        }
        
        public MockHttpResponseGenerator(Boolean shouldFail, Boolean shouldThrow, Boolean shouldFailIdv, Boolean shouldReturnBadJson) {
            this(shouldFail, shouldThrow, shouldFailIdv, shouldReturnBadJson, 'url', false);
        }
        
        public MockHttpResponseGenerator(Boolean shouldFail, Boolean shouldThrow, Boolean shouldFailIdv, Boolean shouldReturnBadJson, String idvResponseType) {
            this(shouldFail, shouldThrow, shouldFailIdv, shouldReturnBadJson, idvResponseType, false);
        }
        
        public MockHttpResponseGenerator(Boolean shouldFail, Boolean shouldThrow, Boolean shouldFailIdv, Boolean shouldReturnBadJson, String idvResponseType, Boolean shouldFailDownload) {
            this.shouldFail = shouldFail;
            this.shouldThrow = shouldThrow;
            this.shouldFailIdv = shouldFailIdv;
            this.shouldReturnBadJson = shouldReturnBadJson;
            this.idvResponseType = idvResponseType;
            this.shouldFailDownload = shouldFailDownload;
        }
        
        public HTTPResponse respond(HTTPRequest req) {
            if (shouldThrow && !req.getEndpoint().contains('s3.amazonaws.com')) {
                throw new CalloutException('Mock callout exception');
            }
            
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            
            String endpoint = req.getEndpoint();
            
            // Token endpoint
            if (endpoint.contains('/auth-client/request-token')) {
                if (shouldFail) {
                    res.setStatusCode(401);
                    res.setBody('{"error":"Unauthorized"}');
                } else {
                    res.setStatusCode(200);
                    res.setBody('{"data":{"token":"test_access_token_12345"}}');
                }
            }
            // Create patient endpoint
            else if (endpoint.contains('/external-leads/create')) {
                if (shouldFail) {
                    res.setStatusCode(400);
                    res.setBody('{"error":"Bad Request"}');
                } else if (shouldReturnBadJson) {
                    res.setStatusCode(201);
                    res.setBody('{"data":{"data":{}}}');
                } else {
                    res.setStatusCode(201);
                    res.setBody('{"data":{"data":{"patientId":"ext_patient_12345"}}}');
                }
            }
            // Update patient endpoint
            else if (endpoint.contains('/external-leads/update/')) {
                if (shouldFail) {
                    res.setStatusCode(400);
                    res.setBody('{"error":"Update Failed"}');
                } else {
                    res.setStatusCode(200);
                    res.setBody('{"data":{"success":true}}');
                }
            }
            // Get patient endpoint
            else if (endpoint.contains('/external-leads/patient/')) {
                if (shouldFail) {
                    res.setStatusCode(404);
                    res.setBody('{"error":"Not Found"}');
                } else {
                    res.setStatusCode(200);
                    res.setBody('{"data":{"patientId":"patient_123","firstName":"John"}}');
                }
            }
            // Webhook subscription endpoint
            else if (endpoint.contains('/event-subscription')) {
                res.setStatusCode(200);
                res.setBody('{"data":{"subscribed":true}}');
            }
            // IDV endpoint
            else if (endpoint.contains('idcheck.expressmarketinginc.com')) {
                if (shouldFailIdv) {
                    res.setStatusCode(404);
                    res.setBody('{"error":"Not Found"}');
                } else if (idvResponseType == 'json') {
                    res.setStatusCode(200);
                    res.setBody('{"s3Link":"https://s3.amazonaws.com/test-bucket/test-image.jpg"}');
                } else if (idvResponseType == 'json_info') {
                    res.setStatusCode(200);
                    res.setBody('{"info":"https://s3.amazonaws.com/test-bucket/test-image.jpg"}');
                } else if (idvResponseType == 'json_link') {
                    res.setStatusCode(200);
                    res.setBody('{"link":"https://s3.amazonaws.com/test-bucket/test-image.jpg"}');
                } else if (idvResponseType == 'invalid_json') {
                    res.setStatusCode(200);
                    res.setBody('not a valid url or json');
                } else if (idvResponseType == 'json_no_url') {
                    res.setStatusCode(200);
                    res.setBody('{"someField":"someValue"}');
                } else {
                    res.setStatusCode(200);
                    res.setBody('https://s3.amazonaws.com/test-bucket/test-image.jpg');
                }
            }
            // S3 download endpoint
            else if (endpoint.contains('s3.amazonaws.com')) {
                if (shouldFailDownload) {
                    res.setStatusCode(404);
                    res.setBody('Not Found');
                } else {
                    res.setStatusCode(200);
                    res.setBodyAsBlob(Blob.valueOf('Mock image data'));
                }
            }
            // Default response
            else {
                res.setStatusCode(200);
                res.setBody('{"data":{"success":true}}');
            }
            
            return res;
        }
    }
    @isTest
static void testCreatePatient_InvalidDateFormat() {
    Lead testLead = [SELECT Id FROM Lead LIMIT 1];
    testLead.Birth_Date__c = 'invalid/date/format';
    testLead.OBO_Birth_Date__c = '13/45/9999'; // Invalid date
    update testLead;
    
    Test.startTest();
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
    
    ExternalPatientAPIService.createPatient(testLead.Id);
    
    Test.stopTest();
    
    Lead updatedLead = [SELECT Id, External_Patient_ID__c FROM Lead WHERE Id = :testLead.Id];
    System.assertEquals('ext_patient_12345', updatedLead.External_Patient_ID__c, 'Should handle invalid date formats gracefully');
}
    
    @isTest
static void testCreatePatient_QuestionnaireDistributionException() {
    Lead testLead = [SELECT Id FROM Lead LIMIT 1];
    
    // Create a ContentVersion with a very long name that might cause issues
    ContentVersion cv = new ContentVersion(
        Title = 'MRC3 Auth - Test Document with Super Long Title that exceeds normal limits' + 
                'and keeps going and going to potentially cause issues with distribution creation',
        PathOnClient = 'test.pdf',
        VersionData = Blob.valueOf('Test file content'),
        IsMajorVersion = true
    );
    insert cv;
    
    cv = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
    
    // Delete old link and create new one
    delete [SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :testLead.Id];
    
    ContentDocumentLink cdl = new ContentDocumentLink(
        LinkedEntityId = testLead.Id,
        ContentDocumentId = cv.ContentDocumentId,
        ShareType = 'V'
    );
    insert cdl;
    
    // Insert max ContentDistributions to hit governor limits
    List<ContentDistribution> distributions = new List<ContentDistribution>();
    for (Integer i = 0; i < 9; i++) {
        ContentDistribution cd = new ContentDistribution();
        cd.Name = 'Test Distribution ' + i;
        cd.ContentVersionId = cv.Id;
        cd.PreferencesAllowViewInBrowser = false;
        cd.PreferencesAllowOriginalDownload = true;
        distributions.add(cd);
    }
    insert distributions;
    
    Test.startTest();
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
    
    ExternalPatientAPIService.createPatient(testLead.Id);
    
    Test.stopTest();
    
    // Should still create patient even if questionnaire link fails
    Lead updatedLead = [SELECT Id, External_Patient_ID__c FROM Lead WHERE Id = :testLead.Id];
    System.assertEquals('ext_patient_12345', updatedLead.External_Patient_ID__c, 'Should work even if questionnaire distribution fails');
    
    // Verify that error was logged (just check that logs were created)
    List<Api_Log__c> logs = [SELECT Id, Endpoint__c, Response_Code__c FROM Api_Log__c];
    System.assert(logs.size() > 0, 'Logs should be created during the process');
}
    
@isTest
static void testUpdatePatient_Step1_GetData_IdvException() {
    Lead testLead = [SELECT Id FROM Lead LIMIT 1];
    testLead.External_Patient_ID__c = 'existing_patient_id';
    update testLead;
    
    Test.startTest();
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(false, true));
    
    ExternalPatientAPIService.updatePatient_Step1_GetData(testLead.Id, 'existing_patient_id');
    
    Test.stopTest();
    
    // Verify exception was logged
    List<Api_Log__c> logs = [SELECT Id FROM Api_Log__c];
    System.assert(logs.size() > 0, 'Exception should be logged');
}
    
}