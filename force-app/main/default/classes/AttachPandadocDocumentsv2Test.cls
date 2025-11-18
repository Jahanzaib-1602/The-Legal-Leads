@isTest
public class AttachPandadocDocumentsv2Test {

    // Mock class to simulate PandaDoc callout
    class PandaDocCalloutMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/pdf');
            res.setBody('Mock PDF content');
            res.setStatusCode(200);
            return res;
        }
    }

    @isTest
    static void testAttachDocuments_success() {
        Lead testLead = new Lead(
            FirstName = 'John',
            LastName = 'Doe',
            Company = 'PLM',
            PLM_Signed_Documents__c = '[{"ID":"mockDocId1","subject":"OnlyClassActions.com - Retainer"},{"ID":"mockDocId2","subject":"OnlyClassActions.com - Disclaimer"}]'
        );
        insert testLead;

        Test.setMock(HttpCalloutMock.class, new PandaDocCalloutMock());
        Test.startTest(); // Start asynchronous processing

        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestUri = '/services/apexrest/attachPandadoc';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('{"id": "' + testLead.Id + '"}');
        RestContext.request = req;
        RestContext.response = res;

        String result = AttachPandadocDocumentsv2.attachDocuments();
        System.assertEquals('Processing documents in the background...', result, 'Expected background processing message');

        Test.stopTest(); // End asynchronous processing, allowing future methods to complete

        List<ContentVersion> versions = [SELECT Id FROM ContentVersion WHERE FirstPublishLocationId = :testLead.Id];
        System.assertEquals(2, versions.size(), 'Expected 2 documents attached');
    }

    @isTest
    static void testAttachDocuments_missingId() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestUri = '/services/apexrest/attachPandadoc';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('{}');
        RestContext.request = req;
        RestContext.response = res;

        String result = AttachPandadocDocumentsv2.attachDocuments();
        System.assertEquals('Missing ID in request body.', result);
    }

    @isTest
    static void testAttachDocuments_noDocuments() {
        Lead testLead = new Lead(
            FirstName = 'Jane',
            LastName = 'Smith',
            Company = 'Example Corp',
            PLM_Signed_Documents__c = null
        );
        insert testLead;

        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestUri = '/services/apexrest/attachPandadoc';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('{"id": "' + testLead.Id + '"}');
        RestContext.request = req;
        RestContext.response = res;

        String result = AttachPandadocDocumentsv2.attachDocuments();
        System.assertEquals('No signed documents found.', result);
    }
}