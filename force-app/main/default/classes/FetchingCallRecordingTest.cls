@IsTest
public class FetchingCallRecordingTest {
    
    @IsTest
    static void testFetchingCallRecordings() {

        Client__c testClient = new Client__c(
            Phone__c = '1234567890', 
            Name = 'Test Client'
        );
        insert testClient;

        List<String> files = new List<String>{
            'File1 @ 10_28_2024_10_30_00 AM Dispo A',
            'File2 @ 10_28_2024_09_30_00 AM Dispo A',
            'File3 @ 10_28_2024_11_00_00 AM Dispo A'
        };
            
        List<String> sorted_files = new List<String>{
            'File2 @ 10_28_2024_09_30_00 AM Dispo A',
            'File1 @ 10_28_2024_10_30_00 AM Dispo A',
            'File3 @ 10_28_2024_11_00_00 AM Dispo A'
        };
        String dispo = 'Dispo A';
        
        List<String> recentFiles = FetchingCallRecording.fetchmostrecentfile(files, dispo);
        System.assertEquals(3, recentFiles.size(), 'Should return one file matching the disposition.');
        
        List<String> sortedFiles = FetchingCallRecording.sorteddate(files);
        System.assertEquals(sorted_files, sortedFiles, 'Should return ordered file.');
        
        Test.startTest();

        Test.setMock(HttpCalloutMock.class, new MockApiCallout());
        
        List<String> publicFiles = FetchingCallRecording.fetchpublicfilename(files, testClient.Phone__c);
        System.assertNotEquals(null, publicFiles, 'The public filenames should not be null.');

        List<Id> clientIds = new List<Id>{ testClient.Id };
        FetchingCallRecording.FetchingCallRecordings(clientIds);
        
        Test.stopTest();
    }

    class MockApiCallout implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);

            if (req.getMethod() == 'POST') {
                res.setBody('{"public_filename": ["file1.mp3", "file2.mp3"]}');
            } else if (req.getMethod() == 'GET') {
                res.setBody('{"filename": "file_dispo A_1.wav"}');
            }
            return res;
        }
    }
}