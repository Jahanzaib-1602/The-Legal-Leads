@isTest(SeeAllData=false)
private class GenerateReportServiceTest {

    @testSetup
    static void setupTestData() {
        Account broughtonPartnersAccount = new Account(Name = 'Broughton Partners');
        insert broughtonPartnersAccount;
    }

    private static Client__c prepareTestClient(String firstName, String lastName, String mongoId) {
        Id bpAccountId = [SELECT Id FROM Account WHERE Name = 'Broughton Partners' LIMIT 1].Id;
        
        Client__c client = new Client__c(
            First_Name__c = firstName,
            Last_Name__c = lastName,
            Mongo_ID__c = mongoId,
            Firm2__c = bpAccountId
        );
        return client;
    }

    @isTest
    static void testFetchBackgroundReport_Success() {
        Client__c client = prepareTestClient('John', 'Doe', 'mongo123');
        insert client; 
        
        Test.startTest();
        
        Test.setMock(HttpCalloutMock.class, new GenerateReportMockSuccess());
        Id contentVersionId = GenerateReportService.fetchBackgroundReport(client.Id);
        
        Test.stopTest();
        
        System.assertNotEquals(null, contentVersionId, 'ContentVersion should have been created.');
        ContentVersion cv = [SELECT Title FROM ContentVersion WHERE Id = :contentVersionId];
        System.assert(cv.Title.contains('Background Verification Report'), 'Title is incorrect.');
    }

    @isTest
    static void testFetchMedicalReport_Success() {
        Client__c client = prepareTestClient('Jane', 'Smith', 'mongo456');
        insert client;
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GenerateReportMockSuccess());
        Id contentVersionId = GenerateReportService.fetchMedicalReport(client.Id);
        Test.stopTest();

        System.assertNotEquals(null, contentVersionId, 'ContentVersion should have been created.');
        ContentVersion cv = [SELECT Title FROM ContentVersion WHERE Id = :contentVersionId];
        System.assert(cv.Title.contains('Medical Report'), 'Title is incorrect.');
    }

    @isTest
    static void testFetchBackgroundReport_NoMongoId() {
        Client__c clientNoMongo = prepareTestClient('No', 'Mongo', null);
        insert clientNoMongo;
        
        Test.startTest();
        try {
            GenerateReportService.fetchBackgroundReport(clientNoMongo.Id);
            System.assert(false, 'Expected AuraHandledException was not thrown.');
        } catch (AuraHandledException e) {
        }
        Test.stopTest();
    }
    
    @isTest
    static void testFetchReport_MongoCalloutFailure() {
        Client__c client = prepareTestClient('Mongo', 'Fail', 'mongo789');
        insert client;
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GenerateReportMockMongoFailure());
        try {
            GenerateReportService.fetchBackgroundReport(client.Id);
            System.assert(false, 'Expected AuraHandledException was not thrown.');
        } catch (AuraHandledException e) {
        }
        Test.stopTest();
    }
    
    @isTest
    static void testFetchReport_PuppeteerCalloutFailure() {
        Client__c client = prepareTestClient('Puppeteer', 'Fail', 'mongo101');
        insert client;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GenerateReportMockPuppeteerFailure());
        try {
            GenerateReportService.fetchBackgroundReport(client.Id);
            System.assert(false, 'Expected AuraHandledException was not thrown.');
        } catch (AuraHandledException e) {
        }
        Test.stopTest();
    }

    @isTest
    static void testGenerateReportsFromFlow() {
        Client__c client = prepareTestClient('Flow', 'User', 'mongoFlow');
        insert client;
        List<Id> clientIds = new List<Id>{ client.Id };
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GenerateReportMockSuccess());
        GenerateReportService.generateReportsFromFlow(clientIds);
        Test.stopTest();
        
        List<ContentDocumentLink> links = [SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :client.Id];
        System.assertEquals(2, links.size(), 'Two reports should have been attached to the client.');
    }
    
    @isTest
    static void testHasReport_ExistsAndNotExists() {
        Client__c client = prepareTestClient('Has', 'Report', 'mongoHasReport');
        insert client;

        ContentVersion cv = new ContentVersion(Title = 'Background Verification Report', VersionData = Blob.valueOf('test'), PathOnClient = 'r.pdf');
        insert cv;
        
        ContentDocumentLink cdl = new ContentDocumentLink(
            LinkedEntityId = client.Id,
            ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId,
            ShareType = 'V'
        );
        insert cdl;

        System.assertEquals(true, GenerateReportService.hasReport(client.Id, 'Background'), 'Should find background report.');
        System.assertEquals(false, GenerateReportService.hasReport(client.Id, 'Medical'), 'Should not find medical report.');
    }
    
    @isTest
    static void testHasReport_NoReports() {
        Client__c client = prepareTestClient('No', 'Report', 'mongoNoReport');
        insert client;
        
        System.assertEquals(false, GenerateReportService.hasReport(client.Id, 'Background'), 'Should not find background report.');
        System.assertEquals(false, GenerateReportService.hasReport(client.Id, 'Medical'), 'Should not find medical report.');
    }

    @isTest
    static void testFetchReport_MedicalReportMissingData() {
        Client__c client = prepareTestClient('Missing', 'Data', 'mongoMissing');
        insert client;
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GenerateReportMockMedicalMissingData());
        try {
            GenerateReportService.fetchMedicalReport(client.Id);
            System.assert(false, 'Expected AuraHandledException was not thrown.');
        } catch (AuraHandledException e) {
        }
        Test.stopTest();
    }
    
    private class GenerateReportMockSuccess implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            if (req.getEndpoint().contains('mongo/get_raw_report')) {
                res.setStatusCode(200);
                res.setBody('{"unique_id":"uid1", "medical_search_report":{"status":"complete"}}');
            } else {
                res.setStatusCode(200);
                res.setBodyAsBlob(Blob.valueOf('Mock PDF Content'));
            }
            return res;
        }
    }
    
    private class GenerateReportMockMongoFailure implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(404);
            res.setBody('Mongo record not found');
            return res;
        }
    }
    
    private class GenerateReportMockPuppeteerFailure implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            if (req.getEndpoint().contains('mongo/get_raw_report')) {
                res.setStatusCode(200);
                res.setBody('{"unique_id":"uid1"}');
            } else {
                res.setStatusCode(500);
                res.setBody('Internal server error');
            }
            return res;
        }
    }
    
    private class GenerateReportMockMedicalMissingData implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"unique_id":"uid1"}');
            return res;
        }
    }
}