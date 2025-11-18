@isTest
global class ManualReportSenderTest {

    global static Integer statusCode = 200;
    global static String status = 'OK';
    global static String body = '{"status":"success"}';
    global static Boolean throwException = false;
    global static HttpRequest capturedRequest;

    global static void resetMock() {
        statusCode = 200;
        status = 'OK';
        body = '{"status":"success"}';
        throwException = false;
        capturedRequest = null;
    }
    global class ManualReportSenderMock implements HttpCalloutMock {
        global HttpResponse respond(HttpRequest req) {
            capturedRequest = req;

            if (throwException) {
                throw new System.CalloutException('Test Exception: Callout failed');
            }

            HttpResponse res = new HttpResponse();
            res.setStatusCode(statusCode);
            res.setStatus(status);
            res.setBody(body);
            return res;
        }
    }

    private static Client__c createClient(Boolean withBpId) {
        Client__c client = new Client__c(
            Name = 'Test Client',
            Salesforce_Response__c = withBpId ? 'test-bp-id-123' : null
        );
        insert client;
        return client;
    }

    private static ContentVersion createContentVersion(Id parentId, String title, Blob body) {
        ContentVersion cv = new ContentVersion(
            Title = title,
            PathOnClient = title + '.pdf',
            VersionData = body,
            IsMajorVersion = true
        );
        insert cv;
        
        cv = [SELECT Id, ContentDocumentId, Title, VersionData 
              FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
        
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = cv.ContentDocumentId,
            LinkedEntityId = parentId,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert cdl;
        return cv;
    }

    private static Attachment createAttachment(Id parentId, String name, Blob body) {
        Attachment att = new Attachment(
            ParentId = parentId,
            Name = name,
            Body = body
        );
        insert att;
        return att;
    }
    @isTest
    static void testSendMedicalReport_ContentVersion_Success() {

        resetMock();
        Test.setMock(HttpCalloutMock.class, new ManualReportSenderMock());
        
        Client__c client = createClient(true);
        ContentVersion cv = createContentVersion(client.Id, 'Medical Report 123', Blob.valueOf('test medical data'));

        Test.startTest();
        ManualReportSender.sendLatestReport(client.Id, 'Medical');
        Test.stopTest();

        
        List<Api_Log__c> logs = [SELECT Id, Response_Code__c, Response_Body__c FROM Api_Log__c];
        System.assertEquals(1, logs.size(), 'One API log should be created.');
        System.assertEquals('200', logs[0].Response_Code__c, 'Response code should be 200.');
        System.assertEquals(body, logs[0].Response_Body__c, 'Response body should be logged.');

        System.assertEquals(client.Salesforce_Response__c, capturedRequest.getHeader('bpId'));
        
        System.assertEquals(cv.Title + '.pdf', capturedRequest.getHeader('fileName'));

    }

    @isTest
    static void testSendBackgroundReport_Attachment_Success() {

        resetMock();
        Test.setMock(HttpCalloutMock.class, new ManualReportSenderMock());
        
        Client__c client = createClient(true);
        Attachment att = createAttachment(client.Id, 'Background Verification Report XYZ.pdf', Blob.valueOf('test background data'));

        Test.startTest();
        ManualReportSender.sendLatestReport(client.Id, 'Background');
        Test.stopTest();


        List<Api_Log__c> logs = [SELECT Id, Response_Code__c FROM Api_Log__c];
        System.assertEquals(1, logs.size(), 'One API log should be created.');
        System.assertEquals('200', logs[0].Response_Code__c, 'Response code should be 200.');
        
        System.assertEquals(att.Name, capturedRequest.getHeader('fileName'));
        System.assertEquals(att.Body, capturedRequest.getBodyAsBlob());
    }

    @isTest
static void testFileComparison_PicksNewerFile() {

    resetMock();
    Test.setMock(HttpCalloutMock.class, new ManualReportSenderMock());

    Client__c client = createClient(true);
    Attachment oldAtt = createAttachment(client.Id, 'Medical Report Old.pdf', Blob.valueOf('old data'));

    Test.startTest();
        ContentVersion newFile = createContentVersion(client.Id, 'Medical Report New', Blob.valueOf('new data'));
        
        ManualReportSender.sendLatestReport(client.Id, 'Medical');
    Test.stopTest();

    System.assertEquals(
        EncodingUtil.base64Encode(newFile.VersionData), 
        EncodingUtil.base64Encode(capturedRequest.getBodyAsBlob())
    );
}

    @isTest
    static void testNoBpId_ShouldNotSend() {
     
        resetMock();
        Test.setMock(HttpCalloutMock.class, new ManualReportSenderMock());
        
        Client__c client = createClient(false); 
        createContentVersion(client.Id, 'Medical Report 123', Blob.valueOf('test data'));

        Test.startTest();
        ManualReportSender.sendLatestReport(client.Id, 'Medical');
        Test.stopTest();

        System.assertEquals(0, Limits.getCallouts(), 'No callout should be made if bpId is missing.');
        System.assertEquals(0, [SELECT COUNT() FROM Api_Log__c], 'No API log should be created.');
    }

    @isTest
    static void testInvalidReportType_ShouldNotSend() {
   
        resetMock();
        Test.setMock(HttpCalloutMock.class, new ManualReportSenderMock());
        Client__c client = createClient(true);

        Test.startTest();
        ManualReportSender.sendLatestReport(client.Id, 'Financial Report');
        Test.stopTest();

        System.assertEquals(0, Limits.getCallouts(), 'No callout should be made for an invalid report type.');
        System.assertEquals(0, [SELECT COUNT() FROM Api_Log__c], 'No API log should be created.');
    }

    @isTest
    static void testNoFileFound_ShouldNotSend() {

        resetMock();
        Test.setMock(HttpCalloutMock.class, new ManualReportSenderMock());
        Client__c client = createClient(true);

        Test.startTest();
        ManualReportSender.sendLatestReport(client.Id, 'Medical');
        Test.stopTest();

        System.assertEquals(0, Limits.getCallouts(), 'No callout should be made if no file is found.');
        System.assertEquals(0, [SELECT COUNT() FROM Api_Log__c], 'No API log should be created.');
    }

    @isTest
    static void testApiCalloutException_ShouldLogException() {

        resetMock();
        throwException = true; 
        Test.setMock(HttpCalloutMock.class, new ManualReportSenderMock());
        
        Client__c client = createClient(true);
        createContentVersion(client.Id, 'Medical Report 123', Blob.valueOf('test data'));

        Test.startTest();
        ManualReportSender.sendLatestReport(client.Id, 'Medical');
        Test.stopTest();
        
        List<Api_Log__c> logs = [SELECT Id, Response_Code__c, Response_Body__c FROM Api_Log__c];
        System.assertEquals(1, logs.size(), 'One API log should be created for the exception.');
        System.assertEquals(null, logs[0].Response_Code__c, 'Response code should be null for an exception.');
        System.assert(logs[0].Response_Body__c.contains('Test Exception'), 'Log body should contain the exception message.');
    }
}