@isTest
public class PandaDocHIPAASenderTest {

    private class PandaDocHttpMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            String endpoint = req.getEndpoint();

            if (req.getMethod() == 'POST' && endpoint.endsWith('/documents')) {
                res.setStatusCode(201);
                res.setBody('{"id":"testDocId123"}');
            }
            else if (req.getMethod() == 'GET' && endpoint.endsWith('/documents/testDocId123')) {
                res.setStatusCode(200);
                res.setBody('{"status":"document.draft"}');
            }
            else if (req.getMethod() == 'POST' && endpoint.endsWith('/send')) {
                res.setStatusCode(200);
                res.setBody('{}');
            }
            else if (req.getMethod() == 'GET' && endpoint.endsWith('/details')) {
                res.setStatusCode(200);
                res.setBody('{"recipients": [{"shared_link": "https://app.pandadoc.com/s/signing-url-123"}]}');
            }
            else if (req.getMethod() == 'POST' && endpoint.contains('/send-reminder')) {
                res.setStatusCode(200);
                res.setBody('{"status":"Reminder sent"}');
            }
            else {
                res.setStatusCode(404);
                res.setBody('{"error":"Mock endpoint not found"}');
            }
            return res;
        }
    }

    private class MessageMediaHttpMock implements HttpCalloutMock {
        boolean simulateSuccess;
        public MessageMediaHttpMock(boolean simulateSuccess) {
            this.simulateSuccess = simulateSuccess;
        }
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            if (simulateSuccess) {
                res.setStatusCode(202); // Success
                res.setBody('{"messages": [{"message_id": "sms-uuid"}]}');
            } else {
                res.setStatusCode(400); // Failure
                res.setBody('{"error": "API Error"}');
            }
            return res;
        }
    }

    @isTest static void testSendHIPAADoc_Success() {
        Lead testLead = new Lead(
            FirstName = 'Test', LastName = 'User', Email = 'testuser@example.com', Phone = '1234567890',
            vis_first_name__c = 'Test', vis_last_name__c = 'User', Company = 'Test Company'
        );
        insert testLead;

        Test.setMock(HttpCalloutMock.class, new PandaDocHttpMock());
        Test.startTest();
        PandaDocHIPAASender.PandaDocResponse response = PandaDocHIPAASender.sendHIPAADoc(testLead.Id);
        Test.stopTest();

        System.assertEquals(null, response.error, 'No error was expected.');
        System.assertEquals('Document created, sent, and details saved successfully.', response.status);

        Lead updatedLead = [SELECT PandaDoc_HIPAA_Id__c, PandaDoc_Signing_URL__c FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('testDocId123', updatedLead.PandaDoc_HIPAA_Id__c);
        System.assertEquals('https://app.pandadoc.com/s/signing-url-123', updatedLead.PandaDoc_Signing_URL__c);
    }


    @isTest static void testSendSigningUrlViaSMS_Success() {
        Lead testLead = new Lead(
            FirstName = 'Sms', LastName = 'User', Company = 'Test SMS',
            Phone = '+15551234567',
            PandaDoc_Signing_URL__c = 'http://example.com/sign'
        );
        insert testLead;

        Test.setMock(HttpCalloutMock.class, new MessageMediaHttpMock(true));

        Test.startTest();
        String result = PandaDocHIPAASender.sendSigningUrlViaSMS(testLead.Id);
        Test.stopTest();

        System.assert(result.contains('SMS sent successfully'), 'Expected a success message.');
    }

    @isTest static void testSendSigningUrlViaSMS_ApiFailure() {
        Lead testLead = new Lead(
            FirstName = 'ApiFail', LastName = 'User', Company = 'Test SMS',
            Phone = '+15551234567',
            PandaDoc_Signing_URL__c = 'http://example.com/sign'
        );
        insert testLead;

        Test.setMock(HttpCalloutMock.class, new MessageMediaHttpMock(false));

        Test.startTest();
        String result = PandaDocHIPAASender.sendSigningUrlViaSMS(testLead.Id);
        Test.stopTest();

        System.assert(result.contains('Failed to send SMS'), 'Expected a failure message.');
    }

    @isTest static void testSendSigningUrlViaSMS_MissingUrl() {
        Lead testLead = new Lead(
            FirstName = 'NoUrl', LastName = 'User', Company = 'Test SMS',
            Phone = '+15551234567',
            PandaDoc_Signing_URL__c = null // URL is missing
        );
        insert testLead;

        Test.startTest();
        String result = PandaDocHIPAASender.sendSigningUrlViaSMS(testLead.Id);
        Test.stopTest();

        System.assertEquals('Error: Lead has no PandaDoc Signing URL stored.', result);
    }
    @isTest static void testSendSigningUrlViaSMS_MissingPhone() {
        Lead testLead = new Lead(
            FirstName = 'NoPhone', LastName = 'User', Company = 'Test SMS',
            Phone = null, // Phone is missing
            PandaDoc_Signing_URL__c = 'http://example.com/sign'
        );
        insert testLead;

        Test.startTest();
        String result = PandaDocHIPAASender.sendSigningUrlViaSMS(testLead.Id);
        Test.stopTest();

        System.assertEquals('Error: Lead has no phone number.', result);
    }
    
    
    @isTest static void testSendHIPAADoc_MissingEmail() {
        // Lead is missing an email
        Lead testLead = new Lead(
            FirstName = 'Test', LastName = 'User', Company = 'Test Company'
        );
        insert testLead;
    
        Test.startTest();
        PandaDocHIPAASender.PandaDocResponse response = PandaDocHIPAASender.sendHIPAADoc(testLead.Id);
        Test.stopTest();
    
        System.assertEquals('Lead must have a valid email.', response.error);
        System.assertEquals(null, response.documentId);
	}
    
	@isTest static void testSendHIPAADoc_ReuseExistingSuccess() {
        Lead testLead = new Lead(
            FirstName = 'Test', LastName = 'User', Email = 'test@example.com', Company = 'Test Company',
            PandaDoc_HIPAA_Id__c = 'existingDoc123',
            // Set an expiry date in the future
            PandaDoc_Expiry__c = Datetime.now().addDays(10)
        );
        insert testLead;
    
        Test.setMock(HttpCalloutMock.class, new PandaDocHttpMock());
        Test.startTest();
        PandaDocHIPAASender.PandaDocResponse response = PandaDocHIPAASender.sendHIPAADoc(testLead.Id);
        Test.stopTest();
    
        System.assertEquals(null, response.error);
        System.assertEquals('Reused existing document and reminder sent successfully.', response.status);
        System.assertEquals('existingDoc123', response.documentId);
    }
    
    
    @isTest static void testSendSigningUrlViaSMS_ExpiredUrl() {
        Lead testLead = new Lead(
            FirstName = 'Sms', LastName = 'User', Company = 'Test SMS', Phone = '+15551234567',
            PandaDoc_Signing_URL__c = 'http://example.com/sign',
            PandaDoc_Expiry__c = Datetime.now().addDays(-1) // URL expired yesterday
        );
        insert testLead;
    
        Test.startTest();
        String result = PandaDocHIPAASender.sendSigningUrlViaSMS(testLead.Id);
        Test.stopTest();
    
        System.assertEquals('Error: PandaDoc Signing URL has expired, please re-generate using Send Email Button!', result);
	}
    
    @isTest static void testSendHIPAADocToSecondary_Success() {
        Lead testLead = new Lead(
            FirstName = 'Secondary', LastName = 'Email', Alternative_Contact_Email__c = 'secondary@example.com',
            vis_first_name__c = 'Secondary', vis_last_name__c = 'Email', Company = 'Test Company'
        );
        insert testLead;

        Test.setMock(HttpCalloutMock.class, new PandaDocHttpMock());
        Test.startTest();
        PandaDocHIPAASender.PandaDocResponse response = PandaDocHIPAASender.sendHIPAADocToSecondary(testLead.Id);
        Test.stopTest();

        System.assertEquals(null, response.error, 'No error was expected for secondary email.');
        System.assertEquals('Document created, sent, and details saved successfully.', response.status);
    }
    
    @isTest static void testSendHIPAADocToSecondary_MissingEmail() {
        Lead testLead = new Lead(
            FirstName = 'Secondary', LastName = 'Email', Alternative_Contact_Email__c = null,
            vis_first_name__c = 'Secondary', vis_last_name__c = 'Email', Company = 'Test Company'
        );
        insert testLead;
    
        Test.startTest();
        PandaDocHIPAASender.PandaDocResponse response = PandaDocHIPAASender.sendHIPAADocToSecondary(testLead.Id);
        Test.stopTest();
    
        System.assert(response.error.contains('must have a valid Alternative Email'), 'Expected error for missing secondary email.');
    }
    
    @isTest static void testSendSigningUrlViaSMSToSecondary_Success() {
        Lead testLead = new Lead(
            FirstName = 'SecondarySms', LastName = 'User', Company = 'Test SMS',
            MobilePhone = '+15557891234',
            PandaDoc_Signing_URL__c = 'http://example.com/sign',
            PandaDoc_Expiry__c = Datetime.now().addDays(1)
        );
        insert testLead;

        Test.setMock(HttpCalloutMock.class, new MessageMediaHttpMock(true));

        Test.startTest();
        String result = PandaDocHIPAASender.sendSigningUrlViaSMSToSecondary(testLead.Id);
        Test.stopTest();

        System.assert(result.contains('SMS sent successfully to Secondary Phone Number'), 'Expected a success message for secondary SMS.');
    }
    
    @isTest static void testSendSigningUrlViaSMSToSecondary_MissingPhone() {
        Lead testLead = new Lead(
            FirstName = 'SecondaryNoPhone', LastName = 'User', Company = 'Test SMS',
            MobilePhone = null,
            PandaDoc_Signing_URL__c = 'http://example.com/sign',
            PandaDoc_Expiry__c = Datetime.now().addDays(1)
        );
        insert testLead;
        
        Test.startTest();
        String result = PandaDocHIPAASender.sendSigningUrlViaSMSToSecondary(testLead.Id);
        Test.stopTest();
        
        System.assertEquals('Error: Lead has no Secondary Phone Number.', result);
    }

    @isTest static void testSendHIPAADoc_DeceasedTemplate_Success() {
        Lead testLead = new Lead(
            FirstName = 'Deceased', LastName = 'User', Email = 'deceased@example.com', Company = 'Test Company',
            vis_first_name__c = 'Deceased', vis_last_name__c = 'User',
            Date_Deceased__c = String.valueOf(Date.today())
        );
        insert testLead;

        Test.setMock(HttpCalloutMock.class, new PandaDocHttpMock());
        Test.startTest();
        PandaDocHIPAASender.PandaDocResponse response = PandaDocHIPAASender.sendHIPAADoc(testLead.Id);
        Test.stopTest();

        System.assertEquals(null, response.error, 'No error was expected when using the deceased template.');
        System.assertEquals('Document created, sent, and details saved successfully.', response.status);
    }

    @isTest static void testSendHIPAADoc_SomeoneElseTemplate_Success() {
        Lead testLead = new Lead(
            FirstName = 'SomeoneElse', LastName = 'User', Email = 'someoneelse@example.com', Company = 'Test Company',
            vis_first_name__c = 'SomeoneElse', vis_last_name__c = 'User',
            Calling_for_yourself_or_someone_else__c = 'someone else'
        );
        insert testLead;

        Test.setMock(HttpCalloutMock.class, new PandaDocHttpMock());
        Test.startTest();
        PandaDocHIPAASender.PandaDocResponse response = PandaDocHIPAASender.sendHIPAADoc(testLead.Id);
        Test.stopTest();

        System.assertEquals(null, response.error, 'No error was expected when using the "someone else" template.');
        System.assertEquals('Document created, sent, and details saved successfully.', response.status);
    }
    
}