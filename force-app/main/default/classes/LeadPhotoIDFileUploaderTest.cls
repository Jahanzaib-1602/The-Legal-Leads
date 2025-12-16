@IsTest
private class LeadPhotoIDFileUploaderTest {

    private static Lead makeLead(String photoUrl) {
        Lead l = new Lead(
            LastName = 'Test',
            Company  = 'TestCo',
            Photo_ID_URL__c = photoUrl
        );
        insert l;
        return l;
    }

    private static Integer countIdvFiles(Id leadId) {
        return [
            SELECT COUNT()
            FROM ContentVersion
            WHERE FirstPublishLocationId = :leadId
            AND Title = :('idv_Photo_ID_' + leadId)
        ];
    }


    // 200 OK
    class Mock200Ok implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/octet-stream');
            res.setBody('Fake file content');
            return res;
        }
    }

    // 500 error
    class Mock500Fail implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('Server error');
            return res;
        }
    }

    // 302 redirect WITHOUT Location header
    class Mock302NoLocation implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(302);
            // no Location
            return res;
        }
    }

    // 302 redirect then second call not 200
    class Mock302Then404 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();

            if (req.getEndpoint() != null && req.getEndpoint().contains('redirectedUrl')) {
                res.setStatusCode(404);
                res.setBody('Not found');
                return res;
            }

            res.setStatusCode(302);
            res.setHeader('Location', 'https://drive.google.com/redirectedUrl');
            return res;
        }
    }

    // 302 redirect then 200 OK
    class Mock302Then200 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();

            if (req.getEndpoint() != null && req.getEndpoint().contains('redirectedUrl')) {
                res.setStatusCode(200);
                res.setBody('Redirected file content');
                return res;
            }

            res.setStatusCode(302);
            res.setHeader('Location', 'https://drive.google.com/redirectedUrl');
            return res;
        }
    }

    // Tinify OK (generic)
    class TinifyOkMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            String ep = req.getEndpoint();
            String m  = req.getMethod();

            if (ep != null && ep.contains('callout:Tinify/shrink') && m == 'POST') {
                res.setStatusCode(201);
                res.setHeader('Location', 'https://api.tinify.com/output/ok');
                return res;
            }

            if (ep != null && ep.contains('callout:Tinify/output/ok') && m == 'GET') {
                res.setStatusCode(200);
                res.setHeader('Content-Type', 'image/jpeg');
                res.setBodyAsBlob(Blob.valueOf('FAKE_IMAGE_BYTES'));
                return res;
            }

            // if resize ever called (safe)
            if (ep != null && ep.contains('callout:Tinify/output/ok') && m == 'POST') {
                res.setStatusCode(200);
                res.setHeader('Content-Type', 'image/jpeg');
                res.setBodyAsBlob(Blob.valueOf('RESIZED_BYTES'));
                return res;
            }

            // default
            res.setStatusCode(404);
            res.setBody('Unexpected: ' + m + ' ' + ep);
            return res;
        }
    }

    // Tinify OK + asserts Dropbox dl=1 is present in Tinify shrink request body
    class TinifyAssertsDropboxDl1Mock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            String ep = req.getEndpoint();
            String m  = req.getMethod();

            if (ep != null && ep.contains('callout:Tinify/shrink') && m == 'POST') {
                String body = req.getBody();
                if (body == null || !body.contains('dl=1')) {
                    res.setStatusCode(400);
                    res.setBody('{"error":"Dropbox url not normalized to dl=1"}');
                    return res;
                }
                res.setStatusCode(201);
                res.setHeader('Location', 'https://api.tinify.com/output/ok');
                return res;
            }

            if (ep != null && ep.contains('callout:Tinify/output/ok') && m == 'GET') {
                res.setStatusCode(200);
                res.setHeader('Content-Type', 'image/jpeg');
                res.setBodyAsBlob(Blob.valueOf('DBX_OK'));
                return res;
            }

            res.setStatusCode(404);
            res.setBody('Unexpected: ' + m + ' ' + ep);
            return res;
        }
    }

  class OneDriveGraphFailThenTinifyOkMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            String ep = req.getEndpoint();
            String m  = req.getMethod();

            // Graph resolve share
            if (ep != null && ep.contains('callout:Microsoft_Graph/v1.0/shares/') && ep.contains('/driveItem') && m == 'GET') {
                res.setStatusCode(400);
                res.setHeader('Content-Type', 'application/json');
                res.setBody('{"error":{"code":"BadRequest","message":"Tenant does not have SPO license"}}');
                return res;
            }

            // Tinify shrink
            if (ep != null && ep.contains('callout:Tinify/shrink') && m == 'POST') {
                res.setStatusCode(201);
                res.setHeader('Location', 'https://api.tinify.com/output/ok');
                return res;
            }

            // Tinify output
            if (ep != null && ep.contains('callout:Tinify/output/ok') && m == 'GET') {
                res.setStatusCode(200);
                res.setHeader('Content-Type', 'image/jpeg');
                res.setBodyAsBlob(Blob.valueOf('ONEDRIVE_OK'));
                return res;
            }

            res.setStatusCode(404);
            res.setBody('Unexpected: ' + m + ' ' + ep);
            return res;
        }
    }

    @IsTest
    static void testDownloadFromDriveSuccess_200() {
        Test.setMock(HttpCalloutMock.class, new Mock200Ok());

        String result = LeadPhotoIDFileUploader.testDownloadFromDrive('https://drive.google.com/file/d/abc123/view');
        System.assert(result.contains('Success! Downloaded file size'), 'Expected success message');
    }

    @IsTest
    static void testDownloadFromDriveRedirectSuccess_302_then_200() {
        Test.setMock(HttpCalloutMock.class, new Mock302Then200());

        String result = LeadPhotoIDFileUploader.testDownloadFromDrive('https://drive.google.com/file/d/xyz456/view');
        System.assert(result.contains('Success after redirect'), 'Expected redirect success message');
    }

    @IsTest
    static void testDownloadFromDriveRedirectMissingLocation() {
        Test.setMock(HttpCalloutMock.class, new Mock302NoLocation());

        String result = LeadPhotoIDFileUploader.testDownloadFromDrive('https://drive.google.com/file/d/xyz456/view');
        System.assertEquals('Redirect failed or missing location.', result);
    }

    @IsTest
    static void testDownloadFromDriveRedirectSecondNot200() {
        Test.setMock(HttpCalloutMock.class, new Mock302Then404());

        String result = LeadPhotoIDFileUploader.testDownloadFromDrive('https://drive.google.com/file/d/xyz456/view');
        System.assertEquals('Redirect failed or missing location.', result);
    }

    @IsTest
    static void testDownloadFromDriveFailed_500() {
        Test.setMock(HttpCalloutMock.class, new Mock500Fail());

        String result = LeadPhotoIDFileUploader.testDownloadFromDrive('https://drive.google.com/file/d/abc123/view');
        System.assert(result.contains('Failed: HTTP 500'), 'Expected 500 failure path');
    }

    @IsTest
    static void testDownloadFromDriveProviderNotGoogle() {
        String result = LeadPhotoIDFileUploader.testDownloadFromDrive('https://www.dropbox.com/s/abc/photo.jpg?dl=0');
        System.assertEquals('This test method only supports Google Drive URLs.', result);
    }

    @IsTest
    static void testDownloadFromDriveEmptyUrl() {
        String result = LeadPhotoIDFileUploader.testDownloadFromDrive('');
        System.assertEquals('Drive URL is blank or null.', result);
    }

    @IsTest
    static void testDownloadAndUploadPhotoIdFile_google_success() {
        // Tinify mock covers the callout:Tinify/*
        Test.setMock(HttpCalloutMock.class, new TinifyOkMock());

        Lead l = makeLead('https://drive.google.com/file/d/abc123/view');

        Test.startTest();
        String result = LeadPhotoIDFileUploader.downloadAndUploadPhotoIdFile(l.Id);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Should return ContentVersion Id or status JSON');
        System.assertEquals(1, countIdvFiles(l.Id), 'Should insert one ContentVersion on lead');
    }

    @IsTest
    static void testDownloadAndUploadPhotoIdFile_dropbox_success_and_normalized() {
        // Asserts dl=1 appears in Tinify shrink body
        Test.setMock(HttpCalloutMock.class, new TinifyAssertsDropboxDl1Mock());

        Lead l = makeLead('https://www.dropbox.com/s/abc123/photo.jpg?dl=0');

        Test.startTest();
        String result = LeadPhotoIDFileUploader.downloadAndUploadPhotoIdFile(l.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(1, countIdvFiles(l.Id), 'Should insert ContentVersion for dropbox path');
    }

    @IsTest
    static void testDownloadAndUploadPhotoIdFile_onedrive_graphFails_but_tinify_ok() {
        // Graph call returns 400 -> buildTinifySourceUrl catches -> continues with original url -> Tinify ok
        Test.setMock(HttpCalloutMock.class, new OneDriveGraphFailThenTinifyOkMock());

        Lead l = makeLead('https://1drv.ms/u/s!fakeShareLink?e=abc');

        Test.startTest();
        String result = LeadPhotoIDFileUploader.downloadAndUploadPhotoIdFile(l.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(1, countIdvFiles(l.Id), 'Should still insert ContentVersion even if Graph resolve fails');
    }

    @IsTest
    static void testDownloadAndUploadPhotoIdFile_direct_unknown_url_success() {
        Test.setMock(HttpCalloutMock.class, new TinifyOkMock());

        Lead l = makeLead('https://example.com/someimage.jpg');

        Test.startTest();
        String result = LeadPhotoIDFileUploader.downloadAndUploadPhotoIdFile(l.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(1, countIdvFiles(l.Id), 'Should insert ContentVersion for direct provider');
    }
}