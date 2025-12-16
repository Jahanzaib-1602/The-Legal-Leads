@IsTest
public class LeadPhotoIdQueueableTest {

    private class PhotoIdCalloutMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            String ep = req.getEndpoint();

            if (ep != null && ep.contains('callout:Tinify/shrink')) {
                res.setStatusCode(201);
                res.setHeader('Location', 'https://api.tinify.com/output/abc123');
                res.setBody('{"output":{"url":"https://api.tinify.com/output/abc123"}}');
                return res;
            }

            if (ep != null && ep.contains('callout:Tinify/output/')) {
                res.setStatusCode(200);

                Blob b = Blob.valueOf('FAKE_IMAGE_BYTES_' + String.valueOf(DateTime.now().getTime()));
                res.setBodyAsBlob(b);

                res.setHeader('Content-Type', 'image/jpeg');
                return res;
            }

            res.setStatusCode(404);
            res.setBody('Unexpected endpoint in test mock: ' + ep);
            return res;
        }
    }

    @IsTest
    static void testQueueable_Success_InsertsContentVersion() {
        Lead l = new Lead(
            LastName = 'Test Lead',
            Company  = 'Test Company',
            Photo_ID_URL__c = 'https://drive.google.com/file/d/1AbcDEFghIJ_kLmNOP-123/view?usp=drive_link'
        );
        insert l;

        Test.setMock(HttpCalloutMock.class, new PhotoIdCalloutMock());

        Test.startTest();
        System.enqueueJob(new LeadPhotoIdQueueable(l.Id));
        Test.stopTest();

        List<ContentVersion> cvs = [
            SELECT Id, Title, FirstPublishLocationId
            FROM ContentVersion
            WHERE Title = :('idv_Photo_ID_' + l.Id)
            LIMIT 10
        ];
        System.assert(!cvs.isEmpty(), 'Expected ContentVersion to be created.');
        System.assertEquals(l.Id, cvs[0].FirstPublishLocationId, 'File should be published to the Lead.');
    }

    @IsTest
    static void testQueueable_Failure_BlankUrl_DoesNotThrow() {
        Lead l = new Lead(
            LastName = 'No URL Lead',
            Company  = 'Test Company',
            Photo_ID_URL__c = null
        );
        insert l;

        Test.startTest();
        System.enqueueJob(new LeadPhotoIdQueueable(l.Id));
        Test.stopTest();

        Integer countCV = [
            SELECT COUNT()
            FROM ContentVersion
            WHERE Title = :('idv_Photo_ID_' + l.Id)
        ];
        System.assertEquals(0, countCV, 'No file should be created when URL is blank.');
    }
}