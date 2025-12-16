@isTest
private class PandadocQuestionnaireSenderTest1 {

    // Store the request body to check which template was used
    private static String pandaDocRequestBody = '';

    private class PandadocMock implements HttpCalloutMock {
        
        private Boolean failPandaDoc;
        private Boolean failSms;

        public PandadocMock(Boolean failPandaDoc, Boolean failSms) {
            this.failPandaDoc = failPandaDoc;
            this.failSms = failSms;
        }

        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            String endpoint = req.getEndpoint();

            // 1. PandaDoc: Create Document
            if (endpoint.endsWith('v1/documents') && req.getMethod() == 'POST') {
                if (failPandaDoc) {
                    res.setBody('{"detail": "Create failed"}');
                    res.setStatusCode(400);
                } else {
                    // Capture the body to verify templateId
                    pandaDocRequestBody = req.getBody();
                    res.setBody('{"id": "testDocId123", "status": "document.uploaded"}');
                    res.setStatusCode(201);
                }
            }
            // 2. PandaDoc: Poll Status
            else if (endpoint.contains('v1/documents/') && !endpoint.contains('/send') && !endpoint.contains('/details') && req.getMethod() == 'GET') {
                res.setBody('{"id": "testDocId123", "status": "document.draft"}');
                res.setStatusCode(200);
            }
            // 3. PandaDoc: Send Document
            else if (endpoint.endsWith('/send') && req.getMethod() == 'POST') {
                res.setBody('{"id": "testDocId123", "status": "document.sent"}');
                res.setStatusCode(200);
            }
            // 4. PandaDoc: Get Details / Signing URL
            else if (endpoint.endsWith('/details') && req.getMethod() == 'GET') {
                res.setBody('{"recipients": [{"shared_link": "http://mock.url/sign"}]}');
                res.setStatusCode(200);
            }
            // 5. SMS: Send Message
            else if (endpoint.contains('messagemedia.com') && req.getMethod() == 'POST') {
                if (failSms) {
                    res.setBody('{"detail": "SMS failed"}');
                    res.setStatusCode(400);
                } else {
                    res.setBody('{"message_id": "sms123"}');
                    res.setStatusCode(202);
                }
            }
            // 6 Send reminder 
            else if (req.getMethod() == 'POST' && endpoint.contains('/send-reminder')) {
                res.setStatusCode(200);
                res.setBody('{"status":"Reminder sent"}');
            }
         
            // Fallback
            else {
                res.setBody('{"detail": "Mock endpoint not found"}');
                res.setStatusCode(404);
            }
            return res;
        }
    }

    @testSetup
    static void setup() {
        List<Lead> leadsToCreate = new List<Lead>();

        // Standard Lead
        leadsToCreate.add(new Lead(
            FirstName = 'Test',
            LastName = 'Primary',
            Company = 'Test Company',
            Email = 'primary@test.com',
            Alternative_Contact_Email__c = 'secondary@test.com',
            Phone = '1111111111',
            MobilePhone = '2222222222'
        ));

        // OBO (On Behalf Of) Lead
        leadsToCreate.add(new Lead(
            FirstName = 'Test',
            LastName = 'OBO',
            Company = 'Test Company',
            Email = 'obo@test.com',
            Phone = '3333333333',
            Date_Deceased__c = '07/07/2004'
            //Date.today().addDays(-10)
        ));
        
        insert leadsToCreate;
    }


    @isTest
    static void testSendToPrimary_Success() {
        Lead l = [SELECT Id FROM Lead WHERE LastName = 'Primary' LIMIT 1];

        // Set mock for success
        Test.setMock(HttpCalloutMock.class, new PandadocMock(false, false));

        Test.startTest();
        PandadocQuestionnaireSender1.PandaDocResponse result = PandadocQuestionnaireSender1.sendToPrimary(l.Id);
        Test.stopTest();

        // Verify response
        System.assertEquals(null, result.error, 'Error should be null on success');
        System.assertEquals('testDocId123', result.documentId);
        System.assert(result.status.contains('Primary Email') && result.status.contains('Primary Phone'), 'Status message should indicate primary channels');
        
        // Verify DML update
        Lead updatedLead = [SELECT PandaDoc_CMD_HIPAA_Id__c, PandaDoc_CMD_HIPAA_URL__c FROM Lead WHERE Id = :l.Id];
        System.assertEquals('testDocId123', updatedLead.PandaDoc_CMD_HIPAA_Id__c);
        System.assertEquals('http://mock.url/sign', updatedLead.PandaDoc_CMD_HIPAA_URL__c);

        // Verify correct template was used
        System.assert(pandaDocRequestBody.contains('C5FGiM8WomXiyAwWgrfZm8'), 'Should use STANDARD_TEMPLATE');
    }

    @isTest
    static void testSendToSecondary_Success() {
        Lead l = [SELECT Id FROM Lead WHERE LastName = 'Primary' LIMIT 1];

        // Set mock for success
        Test.setMock(HttpCalloutMock.class, new PandadocMock(false, false));

        Test.startTest();
        PandadocQuestionnaireSender1.PandaDocResponse result = PandadocQuestionnaireSender1.sendToSecondary(l.Id);
        Test.stopTest();

        // Verify response
        System.assertEquals(null, result.error);
        System.assertEquals('testDocId123', result.documentId);
        System.assert(result.status.contains('Secondary Email') && result.status.contains('Secondary Phone'), 'Status message should indicate secondary channels');

        // Verify DML update
        Lead updatedLead = [SELECT PandaDoc_CMD_HIPAA_Id__c, PandaDoc_CMD_HIPAA_URL__c FROM Lead WHERE Id = :l.Id];
        System.assertEquals('testDocId123', updatedLead.PandaDoc_CMD_HIPAA_Id__c);
        System.assertEquals('http://mock.url/sign', updatedLead.PandaDoc_CMD_HIPAA_URL__c);
    }
    
    @isTest
    static void testOBO_Template_Logic() {
        Lead l = [SELECT Id FROM Lead WHERE LastName = 'OBO' LIMIT 1];
        
        Test.setMock(HttpCalloutMock.class, new PandadocMock(false, false));

        Test.startTest();
        PandadocQuestionnaireSender1.PandaDocResponse result = PandadocQuestionnaireSender1.sendToPrimary(l.Id);
        Test.stopTest();

        // Verify OBO template was in the request
        System.assert(pandaDocRequestBody.contains('Pa98nNrxJ5dooWFAADj3mB'), 'Should use OBO_TEMPLATE');
        System.assertEquals(null, result.error);
    }

    @isTest
    static void testValidation_NoEmail() {
        Lead l = [SELECT Id FROM Lead WHERE LastName = 'Primary' LIMIT 1];
        l.Email = null;
        update l;

        Test.startTest();
        PandadocQuestionnaireSender1.PandaDocResponse result = PandadocQuestionnaireSender1.sendToPrimary(l.Id);
        Test.stopTest();

        System.assertNotEquals(null, result.error, 'Error should not be null');
        System.assert(result.error.contains('Primary Email'), 'Error message should mention primary email');
        System.assertEquals(null, result.documentId);
    }

    @isTest
    static void testValidation_NoSmsPhone() {
        Lead l = [SELECT Id FROM Lead WHERE LastName = 'Primary' LIMIT 1];
        l.Phone = null;
        update l;

        Test.startTest();
        PandadocQuestionnaireSender1.PandaDocResponse result = PandadocQuestionnaireSender1.sendToPrimary(l.Id);
        Test.stopTest();

        System.assertNotEquals(null, result.error, 'Error should not be null');
        //System.assert(result.error.contains('Primary Phone'), 'Error message should mention primary phone');
        //System.assertEquals(null, result.documentId);
    }

    @isTest
    static void testApiFail_PandaDocCreate() {
        Lead l = [SELECT Id FROM Lead WHERE LastName = 'Primary' LIMIT 1];

        // Set mock to fail PandaDoc
        Test.setMock(HttpCalloutMock.class, new PandadocMock(true, false));

        Test.startTest();
        PandadocQuestionnaireSender1.PandaDocResponse result = PandadocQuestionnaireSender1.sendToPrimary(l.Id);
        Test.stopTest();

        System.assertNotEquals(null, result.error, 'Error should not be null');
        System.assert(result.error.contains('Error creating document'), 'Error message should indicate create failure');
    }

    @isTest
    static void testApiFail_SmsSend() {
        Lead l = [SELECT Id FROM Lead WHERE LastName = 'Primary' LIMIT 1];

        // Set mock to fail SMS
        Test.setMock(HttpCalloutMock.class, new PandadocMock(false, true));

        Test.startTest();
        PandadocQuestionnaireSender1.PandaDocResponse result = PandadocQuestionnaireSender1.sendToPrimary(l.Id);
        Test.stopTest();

        // Verify response
        System.assertNotEquals(null, result.error, 'Error should not be null');
        System.assert(result.status.contains('SMS failed'), 'Status message should indicate SMS failure');
        System.assert(result.error.contains('Failed to send SMS'), 'Error message should indicate SMS failure');
        
        Lead updatedLead = [SELECT PandaDoc_CMD_HIPAA_Id__c, PandaDoc_CMD_HIPAA_URL__c FROM Lead WHERE Id = :l.Id];
        System.assertEquals('testDocId123', updatedLead.PandaDoc_CMD_HIPAA_Id__c, 'PandaDoc ID should still be saved');
        System.assertEquals('http://mock.url/sign', updatedLead.PandaDoc_CMD_HIPAA_URL__c, 'PandaDoc URL should still be saved');
    }
    
    @isTest static void testSendHIPAAQuestionAire_ReuseExistingSuccess() {
        Lead testLead = new Lead(
            FirstName = 'Test', LastName = 'User', Email = 'test@example.com', Company = 'Test Company',
            PandaDoc_CMD_HIPAA_Id__c = 'existingDoc123',
            // Set an expiry date in the future
            PandaDoc_CMD_Expiry__c = Datetime.now().addDays(10)
        );
        insert testLead;
    
        Test.setMock(HttpCalloutMock.class, new PandadocMock(false, false));
        Test.startTest();
        PandadocQuestionnaireSender1.PandaDocResponse response = PandadocQuestionnaireSender1.sendToPrimary(testLead.Id);
        Test.stopTest();
    
        System.assertEquals(null, response.error);
        System.assertEquals('Reused existing document and reminder sent successfully.', response.status);
        System.assertEquals('existingDoc123', response.documentId);
    }
    
    
}