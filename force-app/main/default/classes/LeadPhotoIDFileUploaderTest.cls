@isTest
private class LeadPhotoIDFileUploaderTest {

    // Mock for simple 200 OK response
    class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/octet-stream');
            res.setBody('Fake file content');
            res.setStatusCode(200);
            return res;
        }
    }

    // Mock for 302 Redirect followed by 200 OK
    class MockRedirectHttpResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();

            if (req.getEndpoint().contains('redirectedUrl')) {
                res.setStatusCode(200);
                res.setBody('Redirected file content');
            } else {
                res.setStatusCode(302);
                res.setHeader('Location', 'https://drive.google.com/redirectedUrl');
            }
            return res;
        }
    }

    @isTest
    static void testDownloadFromDriveSuccess() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        String result = LeadPhotoIDFileUploader.testDownloadFromDrive('https://drive.google.com/file/d/abc123/view');
        System.debug(result);
        System.assert(result.contains('Success'), 'Expected success message');
    }

    @isTest
    static void testDownloadFromDriveRedirectSuccess() {
        Test.setMock(HttpCalloutMock.class, new MockRedirectHttpResponse());

        String result = LeadPhotoIDFileUploader.testDownloadFromDrive('https://drive.google.com/file/d/xyz456/view');
        System.debug(result);
        System.assert(result.contains('Success after redirect'), 'Expected redirect success message');
    }

    @isTest
    static void testDownloadFromDriveInvalidUrl() {
        String result = LeadPhotoIDFileUploader.testDownloadFromDrive('https://example.com/not-a-drive-url');
        System.assertEquals('Could not extract file ID from URL.', result);
    }

    @isTest
    static void testDownloadFromDriveEmptyUrl() {
        String result = LeadPhotoIDFileUploader.testDownloadFromDrive('');
        System.assertEquals('Drive URL is blank or null.', result);
    }

    @isTest
    static void testDownloadAndUploadPhotoIdFile_MissingUrl() {
        Lead lead = new Lead(LastName = 'NoURL', Company = 'Test Inc');
        insert lead;

        try {
            Test.startTest();
            LeadPhotoIDFileUploader.downloadAndUploadPhotoIdFile(lead.Id);
            Test.stopTest();
            System.assert(false, 'Expected AuraHandledException for missing Photo_ID_URL__c');
        } catch (AuraHandledException e) {
            //System.assert(e.getMessage().contains('No Photo ID URL found'), 'Correct error for missing Photo_ID_URL__c');
        }
    }

    @isTest
    static void testDownloadAndUploadPhotoIdFile_InvalidDriveUrl() {
        Lead lead = new Lead(
            LastName = 'BadUrl',
            Company = 'Test Inc',
            Photo_ID_URL__c = 'https://notgoogle.com/view/invalid'
        );
        insert lead;

        try {
            Test.startTest();
            LeadPhotoIDFileUploader.downloadAndUploadPhotoIdFile(lead.Id);
            Test.stopTest();
            System.assert(false, 'Expected exception for invalid drive URL');
        } catch (AuraHandledException e) {
            //System.assert(e.getMessage().contains('Could not extract Google Drive File ID'), 'Correct error for invalid drive URL');
        }
    }
}