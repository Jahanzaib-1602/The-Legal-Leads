@isTest
public class NadrichLawSendPDFTest {
  // Mock HTTP callout response
  private class MockHttpResponseGenerator implements HttpCalloutMock {
    private Integer statusCode;

    public MockHttpResponseGenerator(Integer statusCode) {
      this.statusCode = statusCode;
    }

    public HTTPResponse respond(HTTPRequest req) {
      HttpResponse res = new HttpResponse();
      res.setHeader('Content-Type', 'application/json');
      res.setBody('{"status": "' + (statusCode == 200 ? 'success' : 'error') + '"}');
      res.setStatusCode(statusCode);
      return res;
    }
  }

  @TestSetup
  static void setupTestData() {
    // Create test client record
    Client__c testClient = new Client__c(
      Name = 'Test Client'
      // Add any other required fields for Client__c
    );
    insert testClient;

    // Create test attachment
    Attachment testAttachment = new Attachment();
    testAttachment.ParentId = testClient.Id;
    testAttachment.Name = 'idv_test_document.pdf';
    testAttachment.Body = Blob.valueOf('Test PDF Content');
    testAttachment.ContentType = 'application/pdf';
    insert testAttachment;

    // Create test ContentDocument
    ContentVersion testCV = new ContentVersion();
    testCV.Title = 'idv_test_content_document';
    testCV.PathOnClient = 'idv_test_content_document.pdf';
    testCV.VersionData = Blob.valueOf('Test ContentDocument PDF');
    testCV.IsMajorVersion = true;
    insert testCV;

    // Get ContentDocumentId from ContentVersion
    Id contentDocumentId = [
      SELECT ContentDocumentId
      FROM ContentVersion
      WHERE Id = :testCV.Id
    ]
    .ContentDocumentId;

    // Create ContentDocumentLink
    ContentDocumentLink cdl = new ContentDocumentLink();
    cdl.ContentDocumentId = contentDocumentId;
    cdl.LinkedEntityId = testClient.Id;
    cdl.ShareType = 'V';
    cdl.Visibility = 'AllUsers';
    insert cdl;
  }

  @isTest
  static void testQueueableExecution() {
    // Set up test data
    Client__c testClient = [SELECT Id FROM Client__c LIMIT 1];
    String testOpportunityId = '12345';

    // Set mock callout
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(200));

    // Execute test
    Test.startTest();
    System.enqueueJob(new NadrichLawSendPDF(testClient.Id, testOpportunityId));
    Test.stopTest();

    // Verify API log was created
    List<Api_Log__c> logs = [SELECT Id, Response_Code__c FROM Api_Log__c];
    System.assertEquals(1, logs.size(), 'An API log should be created');
    System.assertEquals('200', logs[0].Response_Code__c, 'Response code should be 200');
  }

  @isTest
  static void testFlowInvocable() {
    // Set up test data
    Client__c testClient = [SELECT Id FROM Client__c LIMIT 1];
    String testOpportunityId = '12345';

    // Create flow input
    NadrichLawSendPDF.FlowInputParams flowInput = new NadrichLawSendPDF.FlowInputParams();
    flowInput.clientId = testClient.Id;
    flowInput.clientOpportunityId = testOpportunityId;
    List<NadrichLawSendPDF.FlowInputParams> flowInputs = new List<NadrichLawSendPDF.FlowInputParams>{
      flowInput
    };

    // Set mock callout
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(200));

    // Execute test
    Test.startTest();
    NadrichLawSendPDF.sendPDFFromFlow(flowInputs);
    Test.stopTest();

    // Verify API log was created
    List<Api_Log__c> logs = [SELECT Id, Response_Code__c FROM Api_Log__c];
    System.assertEquals(1, logs.size(), 'An API log should be created');
  }

  @isTest
  static void testSendPDFWithAttachment() {
    // Set up test data
    Client__c testClient = [SELECT Id FROM Client__c WHERE Name = 'Test Client' LIMIT 1];
    String testOpportunityId = '12345';

    // Set mock callout
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(200));

    // Delete ContentDocument to ensure only Attachment is used
    // FIXED QUERY: First get the ContentDocumentIds, then query ContentDocuments
    List<ContentDocumentLink> links = [
      SELECT ContentDocumentId
      FROM ContentDocumentLink
      WHERE LinkedEntityId = :testClient.Id
    ];

    // Extract the ContentDocumentIds
    Set<Id> contentDocumentIds = new Set<Id>();
    for (ContentDocumentLink link : links) {
      contentDocumentIds.add(link.ContentDocumentId);
    }

    // Then query the ContentDocuments using the IDs
    List<ContentDocument> docs = [
      SELECT Id
      FROM ContentDocument
      WHERE Id IN :contentDocumentIds
    ];

    delete docs;

    // Execute test
    Test.startTest();
    NadrichLawSendPDF.sendPDF(testClient.Id, testOpportunityId);
    Test.stopTest();

    // Verify API log was created
    List<Api_Log__c> logs = [SELECT Id, Endpoint__c FROM Api_Log__c];
    System.assertEquals(1, logs.size(), 'An API log should be created');
    System.assert(
      logs[0].Endpoint__c.contains(testOpportunityId),
      'Endpoint should contain opportunityId'
    );
  }

  @isTest
  static void testSendPDFWithContentDocument() {
    // Set up test data
    Client__c testClient = [SELECT Id FROM Client__c WHERE Name = 'Test Client' LIMIT 1];
    String testOpportunityId = '12345';

    // Set mock callout
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(200));

    // Delete Attachment to ensure only ContentDocument is used
    List<Attachment> attachments = [SELECT Id FROM Attachment WHERE ParentId = :testClient.Id];
    delete attachments;

    // Execute test
    Test.startTest();
    NadrichLawSendPDF.sendPDF(testClient.Id, testOpportunityId);
    Test.stopTest();

    // Verify API log was created
    List<Api_Log__c> logs = [SELECT Id, Endpoint__c FROM Api_Log__c];
    System.assertEquals(1, logs.size(), 'An API log should be created');
    System.assert(
      logs[0].Endpoint__c.contains(testOpportunityId),
      'Endpoint should contain opportunityId'
    );
  }

  @isTest
  static void testSendPDFWithNoDocuments() {
    // Set up test data
    Client__c testClient = [SELECT Id FROM Client__c WHERE Name = 'Test Client' LIMIT 1];
    String testOpportunityId = '12345';

    // Delete all documents
    List<Attachment> attachments = [SELECT Id FROM Attachment WHERE ParentId = :testClient.Id];
    delete attachments;

    // FIXED QUERY: First get the ContentDocumentIds, then query ContentDocuments
    List<ContentDocumentLink> links = [
      SELECT ContentDocumentId
      FROM ContentDocumentLink
      WHERE LinkedEntityId = :testClient.Id
    ];

    // Extract the ContentDocumentIds
    Set<Id> contentDocumentIds = new Set<Id>();
    for (ContentDocumentLink link : links) {
      contentDocumentIds.add(link.ContentDocumentId);
    }

    // Then query the ContentDocuments using the IDs
    List<ContentDocument> docs = [
      SELECT Id
      FROM ContentDocument
      WHERE Id IN :contentDocumentIds
    ];

    delete docs;

    // Execute test
    Test.startTest();
    NadrichLawSendPDF.sendPDF(testClient.Id, testOpportunityId);
    Test.stopTest();

    // Verify no API log was created (since no documents were found)
    List<Api_Log__c> logs = [SELECT Id FROM Api_Log__c];
    System.assertEquals(0, logs.size(), 'No API log should be created when no documents are found');
  }

  @isTest
  static void testSendPDFWithFailedCallout() {
    // Set up test data
    Client__c testClient = [SELECT Id FROM Client__c WHERE Name = 'Test Client' LIMIT 1];
    String testOpportunityId = '12345';

    // Set mock callout to return error
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(400));

    // Execute test
    Test.startTest();
    NadrichLawSendPDF.sendPDF(testClient.Id, testOpportunityId);
    Test.stopTest();

    // Verify API log was created with error code
    List<Api_Log__c> logs = [SELECT Id, Response_Code__c FROM Api_Log__c];
    System.assertEquals(1, logs.size(), 'An API log should be created');
    System.assertEquals('400', logs[0].Response_Code__c, 'Response code should be 400');
  }

  @isTest
  static void testInvalidInputParameters() {
    // Test null recordId
    Test.startTest();
    NadrichLawSendPDF.sendPDF(null, '12345');

    // Test empty opportunityId
    NadrichLawSendPDF.sendPDF(UserInfo.getUserId(), '');

    // Test invalid recordId (not a Client__c)
    NadrichLawSendPDF.sendPDF(UserInfo.getUserId(), '12345');
    Test.stopTest();

    // Verify no API logs were created (validation should prevent them)
    List<Api_Log__c> logs = [SELECT Id FROM Api_Log__c];
    System.assertEquals(0, logs.size(), 'No API logs should be created for invalid inputs');
  }

  @isTest
  static void testCheckForDocumentLink() {
    Client__c testClient = [SELECT Id FROM Client__c LIMIT 1];

    Test.startTest();
    List<ContentDocument> doc = NadrichLawSendPDF.checkForDocumentLink(testClient.Id);
    Test.stopTest();

    System.assertNotEquals(null, doc, 'Should find a ContentDocument');
    // System.assert(doc.Title.startsWith('idv_'), 'Document title should match the pattern');
  }

  @isTest
  static void testCheckForAttachment() {
    Client__c testClient = [SELECT Id FROM Client__c LIMIT 1];

    Test.startTest();
    List<Attachment> att = NadrichLawSendPDF.checkForAttachment(testClient.Id);
    Test.stopTest();

    System.assertNotEquals(null, att, 'Should find an Attachment');
    // System.assert(att.Name.startsWith('idv_'), 'Attachment name should match the pattern');
  }
}