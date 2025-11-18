@isTest
private class KycVerificationTest {
    private static Integer statusCode = 200;
    private static String responseBody = '';
    private static String requestEndpoint;

    /**
     * @description Mock HTTP response for testing callouts. This mock is flexible
     * and can be configured to return different status codes and bodies
     * for various test scenarios.
     */
    private class KycVerificationMock implements HttpCalloutMock {
        public String requestBody;
        public String endpoint;

        public HTTPResponse respond(HTTPRequest req) {
            // Populate the instance variables
            this.endpoint = req.getEndpoint();
            this.requestBody = req.getBody();
            requestEndpoint = req.getEndpoint();

            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(responseBody);
            res.setStatusCode(statusCode);
            return res;
        }
    }

    public static void setMockResponse(Integer code, String body) {
        statusCode = code;
        responseBody = body;
    }

    /**
     * @description Creates a standard Lead record for use in all test methods.
     */
    @TestSetup
    static void makeData() {
        Progress__c testProgress = new Progress__c(Name = 'Test Progress');
    	insert testProgress;
        
        Lead testLead = new Lead(
            LastName = 'Bernal',
            Company = 'Test Corp',
            First_Name__c = 'Alejandro',
            Last_Name__c = 'Bernal',
            Street__c = '123 Test St',
            City__c = 'Testville',
            State__c = 'CA',
            Zip_Code__c = '90210',
            Social_Security__c = '666001234',
            Email = 'test@example.com',
            Birth_Date__c = '01/15/1990',
            Phone = '555-555-5555',
            progress_bar_id__c = testProgress.Id
        );
        insert testLead;
    }

    /**
     * @description Test a successful, first-time KYC verification.
     * Verifies that the Lead record is updated with MongoDB details.
     */
    @isTest
    static void testSuccessfulKycVerificationFirstCall() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];

        String successBody = JSON.serialize(
            new Map<String, Object>{
                'mongodb_details' => new Map<String, Object>{
                    'raw_response_id' => 'mongoRawId123',
                    'compliance_checks_id' => 'mongoComplianceId456',
                    'message' => 'Verification successful'
                }
            }
        );
        setMockResponse(200, successBody);
        Test.setMock(HttpCalloutMock.class, new KycVerificationMock());

        Test.startTest();
        KycVerification.startFromLeadRecord(testLead.Id);
        Test.stopTest();

        Lead updatedLead = [
            SELECT mongo_id__c, mongo_compliance_id__c, mongo_status_message__c
            FROM Lead
            WHERE Id = :testLead.Id
        ];

        System.assertEquals('mongoRawId123', updatedLead.mongo_id__c, 'Mongo Raw ID was not updated correctly.');
        System.assertEquals('mongoComplianceId456', updatedLead.mongo_compliance_id__c, 'Mongo Compliance ID was not updated correctly.');
        System.assertEquals('Verification successful', updatedLead.mongo_status_message__c, 'Mongo status message was not updated.');
    }

    /**
     * @description Test a successful subsequent KYC verification where Mongo IDs exist.
     * Verifies that the endpoint URL is built with query parameters.
     */
    @isTest
    static void testSuccessfulKycVerificationSubsequentCall() {
        Lead testLead = [SELECT Id, mongo_id__c, mongo_compliance_id__c FROM Lead LIMIT 1];
        testLead.mongo_id__c = 'existingRawId';
        testLead.mongo_compliance_id__c = 'existingComplianceId';
        update testLead;
        
        setMockResponse(200, '{}');
        Test.setMock(HttpCalloutMock.class, new KycVerificationMock());

        Test.startTest();
        KycVerification.startFromLeadRecord(testLead.Id);
        Test.stopTest();

        String expectedEndpointSubstring =
            '?raw_response_id=existingRawId&compliance_checks_id=existingComplianceId';
        System.assert(
            requestEndpoint.contains(expectedEndpointSubstring),
            'Endpoint did not contain the expected MongoDB query parameters.'
        );
    }

    /**
     * @description Test the scenario where the API returns an error (non-200 status).
     * Verifies that the Lead record is not updated and no exceptions are thrown.
     */
    @isTest
    static void testKycVerificationApiError() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        
        setMockResponse(500, 'Internal Server Error');
        Test.setMock(HttpCalloutMock.class, new KycVerificationMock());

        Test.startTest();
        KycVerification.startFromLeadRecord(testLead.Id);
        Test.stopTest();

        Lead resultLead = [
            SELECT mongo_id__c, mongo_compliance_id__c
            FROM Lead
            WHERE Id = :testLead.Id
        ];

        System.assertEquals(null, resultLead.mongo_id__c, 'Mongo ID should be null on API failure.');
        System.assertEquals(null, resultLead.mongo_compliance_id__c, 'Mongo Compliance ID should be null on API failure.');
    }

    /**
     * @description Tests the system's behavior when a callout exception occurs.
     * Verifies the try-catch block prevents the job from crashing.
     */
    @isTest
    static void testKycVerificationCalloutException() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        Test.startTest();
        KycVerification.startFromLeadRecord(testLead.Id);
        Test.stopTest();

        Lead resultLead = [
            SELECT mongo_id__c, mongo_compliance_id__c
            FROM Lead
            WHERE Id = :testLead.Id
        ];

        System.assertEquals(null, resultLead.mongo_id__c, 'Mongo ID should be null on callout exception.');
    }

    /**
     * @description Tests the formatDateForAPI helper method with various inputs.
     */
    @isTest
    static void testFormatDateHelper() {
        String formattedDate = KycVerification.formatDateForAPI('09/15/2025');
        System.assertEquals('20250915', formattedDate, 'Valid date was not formatted correctly.');

        String nullDate = KycVerification.formatDateForAPI(null);
        System.assertEquals('', nullDate, 'Null date should return an empty string.');

        String blankDate = KycVerification.formatDateForAPI('   ');
        System.assertEquals('', blankDate, 'Blank date should return an empty string.');
        
        String invalidDate = KycVerification.formatDateForAPI('not-a-date');
        System.assertEquals('', invalidDate, 'Invalid date format should return an empty string.');
    }
    
     /**
     * @description Tests the payload creation for a Lead with no Social Security number.
     * Verifies that the 'national_id_number' key is not included in the request.
     */
    @isTest
static void testLeadWithNoSocialSecurity() {
    // Create a specific lead for this test without an SSN
    Lead leadWithoutSsn = new Lead(
        LastName = 'TestNoSsn', Company = 'Test Corp', First_Name__c = 'Jane',
        Last_Name__c = 'Doe', Street__c = '456 Blank St', City__c = 'Testville',
        State__c = 'CA', Zip_Code__c = '90210', Email = 'jane@example.com',
        Birth_Date__c = '02/20/1992', Phone = '555-123-4567', Social_Security__c = null
    );
    insert leadWithoutSsn;

    setMockResponse(200, '{}');
    KycVerificationMock mockInstance = new KycVerificationMock();
    Test.setMock(HttpCalloutMock.class, mockInstance);

    Test.startTest();
    KycVerification.startFromLeadRecord(leadWithoutSsn.Id);
    Test.stopTest();

    System.assert(mockInstance.requestBody != null, 'Request body should not be null.');
    Map<String, Object> sentPayload = (Map<String, Object>) JSON.deserializeUntyped(mockInstance.requestBody);
    System.assert(!sentPayload.containsKey('national_id_number'), 'Payload should not contain national_id_number when SSN is null.');
}

    /**
     * @description Tests how the system handles a malformed JSON response from the API.
     * Verifies that the process fails gracefully without crashing.
     */
    @isTest
    static void testResponseWithMalformedJson() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];

        setMockResponse(200, '{"key": "value", malformed}');
        Test.setMock(HttpCalloutMock.class, new KycVerificationMock());

        Test.startTest();
        KycVerification.startFromLeadRecord(testLead.Id);
        Test.stopTest();

        Lead resultLead = [SELECT mongo_id__c FROM Lead WHERE Id = :testLead.Id];
        // The process should fail gracefully, and the lead should not be updated.
        System.assertEquals(null, resultLead.mongo_id__c, 'Mongo ID should be null when JSON response is malformed.');
    }

     /**
     * @description Tests the startFromLeadRecord method when passed an invalid ID.
     */
    @isTest
    static void testStartFromInvalidLeadId() {
        Lead tempLead = new Lead(LastName = 'ToDelete', Company = 'Temp');
        insert tempLead;
        Id invalidId = tempLead.Id;
        delete tempLead;

        Test.startTest();
        KycVerification.startFromLeadRecord(invalidId);
        Test.stopTest();

        Integer leadCount = [SELECT COUNT() FROM Lead WHERE LastName = 'Bernal'];
        System.assertEquals(1, leadCount, 'The lead from TestSetup should not have been deleted.');
    }
    
    /**
     * @description Tests a successful KYC verification and ensures the
     * kyc_check_flags__c on the related Progress__c record are updated correctly.
     */
    @isTest
    static void testSuccessfulKycWithProgressUpdate() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        Progress__c testProgress = [SELECT Id FROM Progress__c LIMIT 1];

        Map<String, Object> fullResponse = new Map<String, Object>{
            'mongodb_details' => new Map<String, Object>{
                'raw_response_id' => 'mongoRawId123',
                'compliance_checks_id' => 'mongoComplianceId456',
                'message' => 'Verification successful'
            },
            'instant_id' => new Map<String, Object>{
                'review_status' => 'pass',
                'risk_rating' => 'low'
            },
            'phone_finder' => new Map<String, Object>{
                'review_status' => 'pass',
                'risk_rating' => 'low'
            },
            'email_age' => new Map<String, Object>{
                'review_status' => 'pass',
                'risk_rating' => 'low'
            },
            'phone_email_checks' => new Map<String, Object>{
                'is_phone_valid' => true,
                'num_phone_seen_in_last_year' => 1,
                'is_phone_less_than_6_months_old' => false,
                'is_email_valid' => true,
                'is_email_less_than_6_months_old' => false
            }
        };
        setMockResponse(200, JSON.serialize(fullResponse));
        Test.setMock(HttpCalloutMock.class, new KycVerificationMock());

        Test.startTest();
        KycVerification.startFromLeadRecord(testLead.Id);
        Test.stopTest();

        Progress__c updatedProgress = [SELECT kyc_check_flags__c FROM Progress__c WHERE Id = :testProgress.Id];
        System.assert(updatedProgress.kyc_check_flags__c != null, 'KYC Check Flags should not be null.');
        System.assert(updatedProgress.kyc_check_flags__c.contains('Instant Id Status: pass'), 'Instant ID status is missing or incorrect.');
        System.assert(updatedProgress.kyc_check_flags__c.contains('Valid Phone: true'), 'Phone validity is missing or incorrect.');
    }
}