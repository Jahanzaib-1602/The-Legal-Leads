@IsTest
public class GoogleDriveFileServiceTest {

    // =========================================================
    // Test Data Helpers
    // =========================================================
    private static Lead makeLead() {
        Lead l = new Lead(LastName = 'Test', Company = 'TestCo');
        insert l;
        return l;
    }

    private static ContentVersion attachFileToLead(Id leadId) {
        ContentVersion cv = new ContentVersion();
        cv.Title = 'idv_Photo_ID_' + leadId;
        cv.PathOnClient = 'Photo_ID.jpg';
        cv.VersionData = Blob.valueOf('dummy');
        cv.FirstPublishLocationId = leadId;
        insert cv;
        return cv;
    }

    // Build a Blob > 5MB for resize-path testing
    private static Blob makeLargeBlob(Integer bytes) {
        // Create a 10k chunk and join 600 times => ~6MB
        String chunk = '';
        // 10k chars
        for (Integer i = 0; i < 1000; i++) {
            chunk += '0123456789'; // 10 chars -> 10,000 total
        }
        Integer repeats = (Integer)Math.ceil(bytes / 10000.0);
        List<String> parts = new List<String>();
        for (Integer i = 0; i < repeats; i++) {
            parts.add(chunk);
        }
        String big = String.join(parts, '');
        return Blob.valueOf(big);
    }

    // =========================================================
    // Mocks
    // =========================================================

    // 1) Tinify success + output > 5MB => triggers resize => returns small blob
    private class TinifyResizePathMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            String ep = req.getEndpoint();
            String m  = req.getMethod();

            if (ep.contains('callout:Tinify/shrink') && m == 'POST') {
                res.setStatusCode(201);
                res.setHeader('Location', 'https://api.tinify.com/output/big');
                return res;
            }

            // tinifyDownloadOutput(out) => GET
            if (ep.contains('callout:Tinify/output/big') && m == 'GET') {
                res.setStatusCode(200);
                res.setHeader('Content-Type', 'image/jpeg');
                res.setBodyAsBlob(makeLargeBlob(5 * 1024 * 1024 + 200)); // > 5MB
                return res;
            }

            // tinifyResizeFitFromLastOutput => POST to same output path
            if (ep.contains('callout:Tinify/output/big') && m == 'POST') {
                res.setStatusCode(200);
                res.setHeader('Content-Type', 'image/jpeg');
                res.setBodyAsBlob(Blob.valueOf('RESIZED_OK')); // < 5MB
                return res;
            }

            res.setStatusCode(404);
            res.setBody('Unexpected: ' + m + ' ' + ep);
            return res;
        }
    }

    // 2) Dropbox: assert dl=1 is inside Tinify shrink body
    private class TinifyShrinkAssertsDropboxDl1Mock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            String ep = req.getEndpoint();
            String m  = req.getMethod();

            if (ep.contains('callout:Tinify/shrink') && m == 'POST') {
                String body = req.getBody();
                if (body == null || !body.contains('dl=1')) {
                    res.setStatusCode(400);
                    res.setBody('{"error":"Dropbox url not normalized to dl=1"}');
                    return res;
                }
                res.setStatusCode(201);
                res.setHeader('Location', 'https://api.tinify.com/output/dropbox_ok');
                return res;
            }

            if (ep.contains('callout:Tinify/output/dropbox_ok') && m == 'GET') {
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

    // 3) Tinify returns 201 but missing Location => forces fallback HEAD/GET
    private class TinifyMissingLocationThenFallbackMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            String ep = req.getEndpoint();
            String m  = req.getMethod();

            if (ep.contains('callout:Tinify/shrink') && m == 'POST') {
                res.setStatusCode(201);
                // NO Location header on purpose
                res.setBody('{"ok":true}');
                return res;
            }

            if (m == 'HEAD') {
                res.setStatusCode(200);
                res.setHeader('Content-Length', String.valueOf(1024 * 200)); // 200KB
                return res;
            }

            if (m == 'GET') {
                res.setStatusCode(200);
                res.setHeader('Content-Type', 'image/jpeg');
                res.setBodyAsBlob(Blob.valueOf('FALLBACK_OK'));
                return res;
            }

            res.setStatusCode(404);
            res.setBody('Unexpected: ' + m + ' ' + ep);
            return res;
        }
    }

    // 4) Tinify fails -> fallback: HEAD redirect + GET redirect + final image
    private class HeadAndGetRedirectFallbackMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            String ep = req.getEndpoint();
            String m  = req.getMethod();

            if (ep.contains('callout:Tinify/shrink') && m == 'POST') {
                res.setStatusCode(415);
                res.setBody('{"error":"tinify fail"}');
                return res;
            }

            // HEAD redirect 1
            if (m == 'HEAD' && ep == 'https://example.com/file') {
                res.setStatusCode(302);
                res.setHeader('Location', 'https://example.com/file2');
                return res;
            }

            // HEAD redirect target => provides Content-Length small
            if (m == 'HEAD' && ep == 'https://example.com/file2') {
                res.setStatusCode(200);
                res.setHeader('Content-Length', String.valueOf(1024 * 300)); // 300KB
                return res;
            }

            // GET redirect 1
            if (m == 'GET' && ep == 'https://example.com/file') {
                res.setStatusCode(302);
                res.setHeader('Location', 'https://example.com/final.jpg');
                return res;
            }

            // GET final
            if (m == 'GET' && ep == 'https://example.com/final.jpg') {
                res.setStatusCode(200);
                res.setHeader('Content-Type', 'image/jpeg');
                res.setBodyAsBlob(Blob.valueOf('REDIRECT_OK'));
                return res;
            }

            res.setStatusCode(404);
            res.setBody('Unexpected: ' + m + ' ' + ep);
            return res;
        }
    }

    // 5) Tinify fails -> fallback GET returns non-image => should return FAILED JSON
    private class NonImageFallbackMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            String ep = req.getEndpoint();
            String m  = req.getMethod();

            if (ep.contains('callout:Tinify/shrink') && m == 'POST') {
                res.setStatusCode(400);
                res.setBody('{"error":"tinify fail"}');
                return res;
            }

            if (m == 'HEAD') {
                res.setStatusCode(200);
                res.setHeader('Content-Length', String.valueOf(1000));
                return res;
            }

            if (m == 'GET') {
                res.setStatusCode(200);
                res.setHeader('Content-Type', 'text/html'); // not image/*
                res.setBody('<html>not an image</html>');
                return res;
            }

            res.setStatusCode(404);
            res.setBody('Unexpected: ' + m + ' ' + ep);
            return res;
        }
    }

    // 6) Tinify fails -> HEAD says >5MB => returns TOO_LARGE JSON
    private class TinifyFailTooLargeHeadMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            String ep = req.getEndpoint();
            String m  = req.getMethod();

            if (ep.contains('callout:Tinify/shrink') && m == 'POST') {
                res.setStatusCode(400);
                res.setBody('{"error":"Tinify failed"}');
                return res;
            }

            if (m == 'HEAD') {
                res.setStatusCode(200);
                res.setHeader('Content-Length', String.valueOf(8 * 1024 * 1024)); // 8MB
                return res;
            }

            res.setStatusCode(404);
            res.setBody('Unexpected: ' + m + ' ' + ep);
            return res;
        }
    }

    // 7) Tinify success for google/direct and OneDrive Graph pre-auth success
    private class TinifySuccessAndGraphMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            String ep = req.getEndpoint();
            String m  = req.getMethod();

            // OneDrive Graph: resolve share -> driveItem
            if (ep != null && ep.contains('callout:Microsoft_Graph/v1.0/shares/') && ep.contains('/driveItem') && m == 'GET') {
                res.setStatusCode(200);
                res.setHeader('Content-Type', 'application/json');
                res.setBody('{"id":"ITEM123","parentReference":{"driveId":"DRIVE123"}}');
                return res;
            }

            // OneDrive Graph: /content returns 302 with Location
            if (ep != null && ep.contains('callout:Microsoft_Graph/v1.0/drives/DRIVE123/items/ITEM123/content') && m == 'GET') {
                res.setStatusCode(302);
                res.setHeader('Location', 'https://download.onedrive.com/preauth/file.jpg');
                return res;
            }

            // Tinify shrink
            if (ep != null && ep.contains('callout:Tinify/shrink') && m == 'POST') {
                res.setStatusCode(201);
                res.setHeader('Location', 'https://api.tinify.com/output/ok');
                return res;
            }

            // Tinify output download
            if (ep != null && ep.contains('callout:Tinify/output/ok') && m == 'GET') {
                res.setStatusCode(200);
                res.setHeader('Content-Type', 'image/jpeg');
                res.setBodyAsBlob(Blob.valueOf('FAKE_IMAGE_BYTES'));
                return res;
            }

            res.setStatusCode(404);
            res.setBody('Unexpected: ' + m + ' ' + ep);
            return res;
        }
    }

    // =========================================================
    // Tests - getLatestPhotoIdFile
    // =========================================================

    @IsTest
    static void test_getLatestPhotoIdFile_noFiles_returnsNull() {
        Lead l = makeLead();

        Test.startTest();
        String url = GoogleDriveFileService.getLatestPhotoIdFile(l.Id);
        Test.stopTest();

        System.assertEquals(null, url, 'Should return null when no file is linked.');
    }

    @IsTest
    static void test_getLatestPhotoIdFile_returnsRenditionUrl() {
        Lead l = makeLead();
        ContentVersion cv = attachFileToLead(l.Id);

        Test.startTest();
        String url = GoogleDriveFileService.getLatestPhotoIdFile(l.Id);
        Test.stopTest();

        System.assertNotEquals(null, url, 'Should return a URL.');
        System.assert(url.contains('renditionDownload'), 'Should be shepherd rendition URL.');
        System.assert(url.contains('versionId=' + cv.Id), 'Should include latest ContentVersion Id.');
    }

    // =========================================================
    // Tests - downloadAndUploadDriveImage coverage boosters
    // =========================================================

    @IsTest
    static void test_google_provider_fileId_tinifySuccess_insertsFile() {
        Lead l = makeLead();
        Test.setMock(HttpCalloutMock.class, new TinifySuccessAndGraphMock());

        Test.startTest();
        // NOT an http url => should build https://drive.google.com/uc?...id=
        String cvId = GoogleDriveFileService.downloadAndUploadDriveImage(l.Id, 'GOOGLE_FILE_ID_123', 'google');
        Test.stopTest();

        System.assertNotEquals(null, cvId);
        System.assertEquals(1, [SELECT COUNT() FROM ContentVersion WHERE Id = :cvId]);
    }

    @IsTest
    static void test_google_provider_fullUrl_passthrough_tinifySuccess_insertsFile() {
        Lead l = makeLead();
        Test.setMock(HttpCalloutMock.class, new TinifySuccessAndGraphMock());

        Test.startTest();
        // Starts with http => your code returns it as-is
        String cvId = GoogleDriveFileService.downloadAndUploadDriveImage(
            l.Id,
            'https://drive.google.com/uc?export=download&id=SOMEID',
            'google'
        );
        Test.stopTest();

        System.assertNotEquals(null, cvId);
        System.assertEquals(1, [SELECT COUNT() FROM ContentVersion WHERE Id = :cvId]);
    }

    @IsTest
    static void test_dropbox_normalize_dl0_to_dl1_and_tinify_success() {
        Lead l = makeLead();
        Test.setMock(HttpCalloutMock.class, new TinifyShrinkAssertsDropboxDl1Mock());

        Test.startTest();
        String cvId = GoogleDriveFileService.downloadAndUploadDriveImage(
            l.Id,
            'https://www.dropbox.com/s/abc123/photo.jpg?dl=0',
            'dropbox'
        );
        Test.stopTest();

        System.assertNotEquals(null, cvId, 'Should upload after dropbox normalization');
    }

    @IsTest
    static void test_tinify_missing_location_fallback_uploads() {
        Lead l = makeLead();
        Test.setMock(HttpCalloutMock.class, new TinifyMissingLocationThenFallbackMock());

        Test.startTest();
        String cvId = GoogleDriveFileService.downloadAndUploadDriveImage(
            l.Id,
            'https://example.com/file',
            'direct'
        );
        Test.stopTest();

        System.assertNotEquals(null, cvId, 'Should fallback download and upload');
    }

    @IsTest
    static void test_tinify_resize_path_uploads() {
        Lead l = makeLead();
        Test.setMock(HttpCalloutMock.class, new TinifyResizePathMock());

        Test.startTest();
        String cvId = GoogleDriveFileService.downloadAndUploadDriveImage(
            l.Id,
            'https://example.com/file',
            'direct'
        );
        Test.stopTest();

        System.assertNotEquals(null, cvId, 'Resize path should upload');
    }

    @IsTest
    static void test_redirect_paths_head_and_get_followed() {
        Lead l = makeLead();
        Test.setMock(HttpCalloutMock.class, new HeadAndGetRedirectFallbackMock());

        Test.startTest();
        String cvId = GoogleDriveFileService.downloadAndUploadDriveImage(
            l.Id,
            'https://example.com/file',
            'direct'
        );
        Test.stopTest();

        System.assertNotEquals(null, cvId, 'Should follow redirects and upload');
    }

    @IsTest
    static void test_fallback_non_image_returns_failed_json() {
        Lead l = makeLead();
        Test.setMock(HttpCalloutMock.class, new NonImageFallbackMock());

        Test.startTest();
        String result = GoogleDriveFileService.downloadAndUploadDriveImage(
            l.Id,
            'https://example.com/file',
            'direct'
        );
        Test.stopTest();

        System.assert(result != null && result.contains('"status"') && result.contains('FAILED'),
            'Should return FAILED JSON for non-image content type');
    }

    @IsTest
    static void test_tinifyFail_headTooLarge_returnsJson_noInsert() {
        Lead l = makeLead();
        Test.setMock(HttpCalloutMock.class, new TinifyFailTooLargeHeadMock());

        Test.startTest();
        String result = GoogleDriveFileService.downloadAndUploadDriveImage(
            l.Id,
            'https://example.com/file',
            'direct'
        );
        Test.stopTest();

        System.assert(result != null && result.contains('"status"') && result.contains('TOO_LARGE'),
            'Should return TOO_LARGE JSON when HEAD shows > 5MB.');

        Integer cnt = [SELECT COUNT() FROM ContentVersion WHERE Title = :('idv_Photo_ID_' + l.Id)];
        System.assertEquals(0, cnt, 'Should NOT insert ContentVersion when too large.');
    }

    @IsTest
    static void test_onedrive_graphFlow_tinifySuccess_insertsFile() {
        Lead l = makeLead();
        Test.setMock(HttpCalloutMock.class, new TinifySuccessAndGraphMock());

        Test.startTest();
        String cvId = GoogleDriveFileService.downloadAndUploadDriveImage(
            l.Id,
            'https://1drv.ms/u/s!fakeShareLink?e=abc',
            'onedrive'
        );
        Test.stopTest();

        System.assertNotEquals(null, cvId);
        System.assertEquals(1, [SELECT COUNT() FROM ContentVersion WHERE Id = :cvId]);
    }
}