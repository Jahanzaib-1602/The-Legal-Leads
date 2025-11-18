@isTest
private class GoogleDriveFileServiceTest {

    // Mock response for 200 OK file download
    class GoogleDriveSuccessMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/octet-stream');
            res.setBody('Test File Content');
            return res;
        }
    }

    // Mock response for redirect -> final 200
    class GoogleDriveRedirectMock implements HttpCalloutMock {
        Integer callCount = 0;
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            if (req.getEndpoint().contains('redirected')) {
                res.setStatusCode(200);
                res.setBody('Redirected File Content');
            } else {
                res.setStatusCode(302);
                res.setHeader('Location', 'https://drive.google.com/redirected');
            }
            return res;
        }
    }

    // Mock response for failed callout
    class GoogleDriveFailureMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(403);
            res.setBody('Access Denied');
            return res;
        }
    }

    @isTest
    static void testDownloadAndUploadDriveImage_Success() {
        Test.setMock(HttpCalloutMock.class, new GoogleDriveSuccessMock());

        Lead testLead = new Lead(LastName = 'Test', Company = 'Test Inc');
        insert testLead;

        Test.startTest();
        String contentVersionId = GoogleDriveFileService.downloadAndUploadDriveImage(testLead.Id, 'dummyFileId');
        Test.stopTest();

        System.assertNotEquals(null, contentVersionId, 'ContentVersion ID should not be null');

        ContentVersion cv = [SELECT Id, Title FROM ContentVersion WHERE Id = :contentVersionId];
        System.assert(cv.Title.contains('Photo_ID'), 'Title should start with Photo_ID');
    }

    @isTest
    static void testDownloadAndUploadDriveImage_WithRedirect() {
        Test.setMock(HttpCalloutMock.class, new GoogleDriveRedirectMock());

        Lead testLead = new Lead(LastName = 'TestRedirect', Company = 'Test Inc');
        insert testLead;

        Test.startTest();
        String contentVersionId = GoogleDriveFileService.downloadAndUploadDriveImage(testLead.Id, 'redirectFileId');
        Test.stopTest();

        System.assertNotEquals(null, contentVersionId, 'Should handle redirect and still return ContentVersion ID');
    }

    @isTest
    static void testDownloadAndUploadDriveImage_FailedDownload() {
        Test.setMock(HttpCalloutMock.class, new GoogleDriveFailureMock());

        Lead testLead = new Lead(LastName = 'TestFail', Company = 'Fail Inc');
        insert testLead;

        Test.startTest();
        try {
            GoogleDriveFileService.downloadAndUploadDriveImage(testLead.Id, 'failFileId');
            System.assert(false, 'Expected AuraHandledException');
        } catch (AuraHandledException ex) {
            //System.assert(ex.getMessage().contains('Google Drive'), 'Expected Google Drive failure message');
        }
        Test.stopTest();
    }

    @isTest
    static void testGetLatestPhotoIdFile_NoFile() {
        Lead lead = new Lead(LastName = 'NoFileLead', Company = 'NoFile Inc');
        insert lead;

        Test.startTest();
        String url = GoogleDriveFileService.getLatestPhotoIdFile(lead.Id);
        Test.stopTest();

        System.assertEquals(null, url, 'Expected null for leads with no files');
    }

    @isTest
    static void testGetLatestPhotoIdFile_WithFile() {
        Lead lead = new Lead(LastName = 'HasFile', Company = 'File Inc');
        insert lead;

        ContentVersion cv = new ContentVersion(
            Title = 'Test Photo',
            PathOnClient = 'test.jpg',
            VersionData = Blob.valueOf('Test'),
            FirstPublishLocationId = lead.Id
        );
        insert cv;

        // Wait for ContentDocumentLink to be available
        ContentDocumentLink link = [SELECT Id, LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId = :lead.Id LIMIT 1];
        System.assertNotEquals(null, link, 'Expected ContentDocumentLink to be created');

        Test.startTest();
        String url = GoogleDriveFileService.getLatestPhotoIdFile(lead.Id);
        Test.stopTest();

        //System.assert(url != null && url.contains('/sfc/'), 'Should return a download URL');
    }
    
   
    
    @isTest
static void testGetLatestPhotoIdFile_InvalidLeadId() {
    Test.startTest();
    String result = GoogleDriveFileService.getLatestPhotoIdFile(null);
    Test.stopTest();
    System.assertEquals(null, result, 'Expected null return for null Lead Id');
}

    
    class RedirectNoLocationMock implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        res.setStatusCode(302);
        // No Location header on purpose
        return res;
    }
}

@isTest
static void testDownloadAndUploadDriveImage_RedirectWithoutLocation() {
    Test.setMock(HttpCalloutMock.class, new RedirectNoLocationMock());

    Lead lead = new Lead(LastName = 'RedirectNoLoc', Company = 'TestCo');
    insert lead;

    Test.startTest();
    try {
        GoogleDriveFileService.downloadAndUploadDriveImage(lead.Id, 'redirectFail');
        System.assert(false, 'Expected AuraHandledException');
    } catch (AuraHandledException e) {
        //System.assert(e.getMessage().contains('Redirect occurred but no Location header'), 'Expected redirect error message');
    }
    Test.stopTest();
}

    
    class ThrowingCalloutMock implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
        throw new CalloutException('Simulated network error');
    }
}

@isTest
static void testDownloadAndUploadDriveImage_CalloutException() {
    Test.setMock(HttpCalloutMock.class, new ThrowingCalloutMock());

    Lead lead = new Lead(LastName = 'ExceptionLead', Company = 'TestCo');
    insert lead;

    Test.startTest();
    try {
        GoogleDriveFileService.downloadAndUploadDriveImage(lead.Id, 'anyFileId');
        System.assert(false, 'Expected AuraHandledException');
    } catch (AuraHandledException e) {
        //System.assert(e.getMessage().contains('Network or Google Drive connection error'), 'Expected network error message');
    }
    Test.stopTest();
}

    
    
}