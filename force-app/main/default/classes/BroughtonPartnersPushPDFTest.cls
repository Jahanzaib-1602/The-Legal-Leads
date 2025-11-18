@isTest
public class BroughtonPartnersPushPDFTest {
    @testSetup
    static void setupTestData() {
        Lead prospectRecord = new Lead();
        prospectRecord.lastName = 'Prospect';
        prospectRecord.First_Name__c = 'Duplicate';
        prospectRecord.Last_Name__c = 'Prospect';
        prospectRecord.Company = 'Test Company';
        prospectRecord.Status = 'New';
        prospectRecord.Email = 'testclass@gmail.com';
        prospectRecord.Phone = '7778884523';
        prospectRecord.Campaign_Type__c = 'Paraquat';
        prospectRecord.Plaid_ID__c = '12345';
        insert prospectRecord;
        
        Attachment testAttachment = new Attachment(
            Name = 'idv_test.pdf',
            Body = Blob.valueOf('Test PDF Content'),
            ParentId = prospectRecord.Id
        );
        insert testAttachment;

        Client__c testClient = new Client__c(
            First_Name__c = 'Duplicate',
            Last_Name__c = 'Prospect',
            Plaid_ID__c = '12345',
            Campaign_Type__c = 'Paraquat'
        );
        insert testClient;

        ContentVersion contentVersion = new ContentVersion(
            Title = 'idv_test_document',
            PathOnClient = 'test_document.pdf',
            VersionData = Blob.valueOf('Test content'),
            IsMajorVersion = true
        );
        insert contentVersion;
        ContentVersion cv = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id];
        ContentDocument contentDoc = [SELECT Id FROM ContentDocument WHERE Id = :cv.ContentDocumentId LIMIT 1];
        
        
        
        // Create a ContentDocumentLink to associate the document with the Account
        ContentDocumentLink docLink = new ContentDocumentLink(
            LinkedEntityId = testClient.Id,
            ContentDocumentId = contentDoc.Id,
            ShareType = 'I' // Inferred permission
        );
        insert docLink;

    }
    
    @isTest
    static void testcheckForAttachment() {
        Test.startTest();
        Client__c testClient = [Select Id from Client__c where Plaid_ID__c = '12345'];
        BroughtonPartnersPushPDF.checkForAttachment(testClient.Id);
        Test.stopTest();
    }
    @isTest
    static void testcheckForDocumentLink(){
        Test.startTest();
        Client__c testClient = [Select Id from Client__c where Plaid_ID__c = '12345'];
        BroughtonPartnersPushPDF.checkForDocumentLink(testClient.Id);
        Test.stopTest();
    }

    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse response = new HttpResponse();
            response.setHeader('Content-Type', 'application/pdf');
            response.setBodyAsBlob(Blob.valueOf('Mock PDF Content'));
            response.setStatusCode(200);
            return response;
        }
    }
    
    @isTest
    static void testGeneratePDF() {
        // Set mock callout
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        // Execute method
        Test.startTest();
        Blob result = BroughtonPartnersPushPDF.generatePDF('12345');
        Test.stopTest();
    }
    
    @isTest
    static void testGeneratePDFWithEmptyPlaidID() {
        Test.startTest();
        Blob result = BroughtonPartnersPushPDF.generatePDF('');
        Test.stopTest();
    }

    
    private class MockHttpResponseGenerator404 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse response = new HttpResponse();
            response.setStatusCode(404);
            response.setBody('Error');
            return response;
        }
    }
    
    @isTest
    static void testMakePostToBroughtonAPI() {
        // Set up mock callout
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        // Test data
        String endpoint = 'https://api.broughton.com/upload';
        String bpId = '12345';
        String token = 'testToken';
        String fileName = 'test.pdf';
        Blob pdfBlob = Blob.valueOf('Mock PDF Content');
        
        // Execute method
        Test.startTest();
        BroughtonPartnersPushPDF.makePostToBroughtonAPI(endpoint, bpId, token, fileName, pdfBlob);
        Test.stopTest();
        
    }
    @isTest
    static void testMakePostToBroughtonAPI404() {
        // Set up mock callout
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator404());
        
        // Test data
        String endpoint = 'https://api.broughton.com/upload';
        String bpId = '12345';
        String token = 'testToken';
        String fileName = 'test.pdf';
        Blob pdfBlob = Blob.valueOf('Mock PDF Content');
        
        // Execute method
        Test.startTest();
        BroughtonPartnersPushPDF.makePostToBroughtonAPI(endpoint, bpId, token, fileName, pdfBlob);
        Test.stopTest();
        
    }
    
    @isTest
    static void testQueueableExecution() {
        Test.startTest();
        
        Client__c testClient = [SELECT Id FROM Client__c LIMIT 1];
        BroughtonPartnersPushPDF queueableJob = new BroughtonPartnersPushPDF(testClient.Id, 'BP12345');
        System.enqueueJob(queueableJob);
        
        Test.stopTest();
    }
}