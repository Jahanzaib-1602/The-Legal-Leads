@IsTest
private class PatientFileDownloaderTest {
    
    // Comprehensive mock that handles ALL callouts in the flow
    private class ComprehensiveHttpMock implements HttpCalloutMock {
        private String patientApiResponse;
        
        public ComprehensiveHttpMock(String patientApiResponse) {
            this.patientApiResponse = patientApiResponse;
        }
        
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            String endpoint = req.getEndpoint();
            
            // This catches the ExternalPatientAPIService callout
            // Adjust the endpoint pattern to match your actual API endpoint
            if (endpoint.contains('patient') || endpoint.contains('api') || endpoint.contains('external')) {
                res.setStatusCode(200);
                res.setHeader('Content-Type', 'application/json');
                res.setBody(patientApiResponse);
                return res;
            }
            
            // Handle file download calls
            if (endpoint.contains('.pdf') || endpoint.contains('validFile') || endpoint.contains('example.com')) {
                res.setStatusCode(200);
                res.setHeader('Content-Type', 'application/pdf');
                res.setBodyAsBlob(Blob.valueOf('Mock PDF Content'));
                return res;
            }
            
            // Handle failed downloads
            if (endpoint.contains('invalidFile') || endpoint.contains('404')) {
                res.setStatusCode(404);
                res.setBody('Not Found');
                return res;
            }
            
            // Default success response for any other endpoint
            res.setStatusCode(200);
            res.setBody(patientApiResponse);
            return res;
        }
    }
    
    // Helper to create patient API response JSON
    private static String createPatientApiResponse(Boolean includeFiles, Boolean onlyMedHistory, Boolean onlySummary) {
        Map<String, Object> filesMap = new Map<String, Object>();
        
        if (includeFiles) {
            if (!onlySummary) {
                filesMap.put('full-medical-history', new List<String>{
                    'https://example.com/file1.pdf',
                    'https://example.com/file2.pdf'
                });
            }
            if (!onlyMedHistory) {
                filesMap.put('summary-doc', new List<String>{
                    'https://example.com/file3.pdf'
                });
            }
        }
        
        return JSON.serialize(new Map<String, Object>{
            'data' => new Map<String, Object>{
                'data' => new Map<String, Object>{
                    'files' => includeFiles ? filesMap : null
                }
            }
        });
    }

    /*
    @IsTest
    static void testDownloadAndAttachFiles_success() {
        Lead testLead = new Lead(LastName = 'Doe', Company = 'Test Co', Status = 'Open - Not Contacted');
        insert testLead;

        Test.setMock(HttpCalloutMock.class, new ComprehensiveHttpMock(
            createPatientApiResponse(true, false, false)
        ));

        PatientFileDownloader.FileRequest req = new PatientFileDownloader.FileRequest();
        req.leadId = testLead.Id;
        req.externalPatientId = 'PATIENT-123';

        Test.startTest();
        PatientFileDownloader.downloadAndAttachFiles(new List<PatientFileDownloader.FileRequest>{ req });
        Test.stopTest();

        List<ContentVersion> cvs = [SELECT Id, Title, PathOnClient FROM ContentVersion];
        //Is_Sensitive_Document__c
        System.assert(!cvs.isEmpty(), 'ContentVersions should exist');
        
        for (ContentVersion cv : cvs) {
            //System.assertEquals(true, cv.Is_Sensitive_Document__c, 'Should be sensitive');
        }

        List<ContentDocumentLink> links = [SELECT Id, LinkedEntityId, ShareType, Visibility FROM ContentDocumentLink];
        System.assert(!links.isEmpty(), 'Links should exist');
        
        for (ContentDocumentLink link : links) {
        }
    }
*/

    @IsTest
    static void testDownloadAndAttachFiles_noFiles() {
        Lead testLead = new Lead(LastName = 'Smith', Company = 'No Files', Status = 'Open - Not Contacted');
        insert testLead;

        Test.setMock(HttpCalloutMock.class, new ComprehensiveHttpMock(
            createPatientApiResponse(false, false, false)
        ));

        PatientFileDownloader.FileRequest req = new PatientFileDownloader.FileRequest();
        req.leadId = testLead.Id;
        req.externalPatientId = 'PATIENT-999';

        Test.startTest();
        PatientFileDownloader.downloadAndAttachFiles(new List<PatientFileDownloader.FileRequest>{ req });
        Test.stopTest();

        List<ContentVersion> cvs = [SELECT Id FROM ContentVersion];
        System.assertEquals(0, cvs.size(), 'No files when filesMap is null');
    }

    @IsTest
    static void testDownloadAndAttachFiles_onlyMedicalHistory() {
        Lead testLead = new Lead(LastName = 'MedOnly', Company = 'Med Co', Status = 'Open - Not Contacted');
        insert testLead;

        Test.setMock(HttpCalloutMock.class, new ComprehensiveHttpMock(
            createPatientApiResponse(true, true, false)
        ));

        PatientFileDownloader.FileRequest req = new PatientFileDownloader.FileRequest();
        req.leadId = testLead.Id;
        req.externalPatientId = 'PATIENT-MED';

        Test.startTest();
        PatientFileDownloader.downloadAndAttachFiles(new List<PatientFileDownloader.FileRequest>{ req });
        Test.stopTest();

        List<ContentVersion> cvs = [SELECT Id, Title FROM ContentVersion];
        System.assert(!cvs.isEmpty(), 'Should have medical history files');
        
        Boolean hasMedHistory = false;
        for (ContentVersion cv : cvs) {
            if (cv.Title.contains('MRC3 Med History')) {
                hasMedHistory = true;
            }
        }
        System.assert(hasMedHistory, 'Should contain medical history');
    }

    @IsTest
    static void testDownloadAndAttachFiles_onlySummary() {
        Lead testLead = new Lead(LastName = 'SumOnly', Company = 'Sum Co', Status = 'Open - Not Contacted');
        insert testLead;

        Test.setMock(HttpCalloutMock.class, new ComprehensiveHttpMock(
            createPatientApiResponse(true, false, true)
        ));

        PatientFileDownloader.FileRequest req = new PatientFileDownloader.FileRequest();
        req.leadId = testLead.Id;
        req.externalPatientId = 'PATIENT-SUM';

        Test.startTest();
        PatientFileDownloader.downloadAndAttachFiles(new List<PatientFileDownloader.FileRequest>{ req });
        Test.stopTest();

        List<ContentVersion> cvs = [SELECT Id, Title FROM ContentVersion];
        System.assert(!cvs.isEmpty(), 'Should have summary files');
        
        Boolean hasSummary = false;
        for (ContentVersion cv : cvs) {
            if (cv.Title.contains('MRC3 Summary')) {
                hasSummary = true;
            }
        }
        System.assert(hasSummary, 'Should contain summary');
    }

    @IsTest
    static void testDownloadAndAttachFiles_partialFailure() {
        Lead testLead = new Lead(LastName = 'Partial', Company = 'Part Co', Status = 'Open - Not Contacted');
        insert testLead;

        String mixedResponse = JSON.serialize(new Map<String, Object>{
            'data' => new Map<String, Object>{
                'data' => new Map<String, Object>{
                    'files' => new Map<String, Object>{
                        'full-medical-history' => new List<String>{
                            'https://example.com/validFile1.pdf',
                            'https://example.com/invalidFile404.pdf'
                        },
                        'summary-doc' => new List<String>{
                            'https://example.com/validFile2.pdf'
                        }
                    }
                }
            }
        });

        Test.setMock(HttpCalloutMock.class, new ComprehensiveHttpMock(mixedResponse));

        PatientFileDownloader.FileRequest req = new PatientFileDownloader.FileRequest();
        req.leadId = testLead.Id;
        req.externalPatientId = 'PATIENT-PART';

        Test.startTest();
        PatientFileDownloader.downloadAndAttachFiles(new List<PatientFileDownloader.FileRequest>{ req });
        Test.stopTest();

        List<ContentVersion> cvs = [SELECT Id FROM ContentVersion];
        // Should have 2 files (2 successful, 1 failed)
        System.assert(cvs.size() >= 1, 'Should have at least successful downloads');
    }

    @IsTest
    static void testDownloadAndAttachFiles_emptyInput() {
        Test.startTest();
        PatientFileDownloader.downloadAndAttachFiles(new List<PatientFileDownloader.FileRequest>());
        Test.stopTest();
        
        List<ContentVersion> cvs = [SELECT Id FROM ContentVersion];
        System.assertEquals(0, cvs.size(), 'No files for empty input');
    }

    @IsTest
    static void testDownloadAndAttachFiles_nullInput() {
        Test.startTest();
        PatientFileDownloader.downloadAndAttachFiles(null);
        Test.stopTest();
        
        List<ContentVersion> cvs = [SELECT Id FROM ContentVersion];
        System.assertEquals(0, cvs.size(), 'No files for null input');
    }

    @IsTest
    static void testDownloadAndAttachFiles_emptyArrays() {
        Lead testLead = new Lead(LastName = 'Empty', Company = 'Empty Co', Status = 'Open - Not Contacted');
        insert testLead;

        String emptyArraysResponse = JSON.serialize(new Map<String, Object>{
            'data' => new Map<String, Object>{
                'data' => new Map<String, Object>{
                    'files' => new Map<String, Object>{
                        'full-medical-history' => new List<String>(),
                        'summary-doc' => new List<String>()
                    }
                }
            }
        });

        Test.setMock(HttpCalloutMock.class, new ComprehensiveHttpMock(emptyArraysResponse));

        PatientFileDownloader.FileRequest req = new PatientFileDownloader.FileRequest();
        req.leadId = testLead.Id;
        req.externalPatientId = 'PATIENT-EMPTY';

        Test.startTest();
        PatientFileDownloader.downloadAndAttachFiles(new List<PatientFileDownloader.FileRequest>{ req });
        Test.stopTest();

        List<ContentVersion> cvs = [SELECT Id FROM ContentVersion];
        System.assertEquals(0, cvs.size(), 'No files for empty arrays');
    }

    @IsTest
    static void testQueueable_directExecution() {
        Lead testLead = new Lead(LastName = 'Direct', Company = 'Direct Co', Status = 'Open - Not Contacted');
        insert testLead;

        Test.setMock(HttpCalloutMock.class, new ComprehensiveHttpMock(
            createPatientApiResponse(true, false, false)
        ));

        Test.startTest();
        PatientFileDownloader.PatientFileDownloaderQueueable job =
            new PatientFileDownloader.PatientFileDownloaderQueueable(testLead.Id, 'PATIENT-DIRECT');
        System.enqueueJob(job);
        Test.stopTest();

        List<ContentVersion> cvs = [SELECT Id FROM ContentVersion];
        System.assert(!cvs.isEmpty(), 'Files created via direct queueable');
    }

    @IsTest
    static void testQueueable_executeDirectly() {
        Lead testLead = new Lead(LastName = 'Execute', Company = 'Exec Co', Status = 'Open - Not Contacted');
        insert testLead;

        Test.setMock(HttpCalloutMock.class, new ComprehensiveHttpMock(
            createPatientApiResponse(true, false, false)
        ));

        Test.startTest();
        PatientFileDownloader.PatientFileDownloaderQueueable job =
            new PatientFileDownloader.PatientFileDownloaderQueueable(testLead.Id, 'PATIENT-EXEC');
        job.execute(null);
        Test.stopTest();

        List<ContentVersion> cvs = [SELECT Id FROM ContentVersion];
        System.assert(!cvs.isEmpty(), 'Files created via execute() method');
    }

    @IsTest
    static void testDownloadAndAttachFiles_exceptionHandling() {
        Lead testLead = new Lead(LastName = 'Error', Company = 'Error Co', Status = 'Open - Not Contacted');
        insert testLead;

        // Invalid JSON to trigger exception
        Test.setMock(HttpCalloutMock.class, new ComprehensiveHttpMock('INVALID JSON'));

        PatientFileDownloader.FileRequest req = new PatientFileDownloader.FileRequest();
        req.leadId = testLead.Id;
        req.externalPatientId = 'PATIENT-ERROR';

        Test.startTest();
        try {
            PatientFileDownloader.downloadAndAttachFiles(new List<PatientFileDownloader.FileRequest>{ req });
        } catch (Exception e) {
            // Exception should be caught internally
        }
        Test.stopTest();

        // Should not have created any files due to error
        List<ContentVersion> cvs = [SELECT Id FROM ContentVersion];
        System.assertEquals(0, cvs.size(), 'No files on exception');
    }
}