@isTest
private class GenerateRecordPDFUtilTest {
  @testSetup
  static void setupTestData() {
    // Create test client record
    Client__c testClient = new Client__c(Name = 'Test Client');
    insert testClient;
  }

  @isTest
  static void testSynchronousPDFGeneration() {
    // Get the test client
    Client__c client = [SELECT Id, Name FROM Client__c LIMIT 1];

    Test.startTest();

    // Create PDF synchronously
    GenerateRecordPDFUtil pdfUtil = new GenerateRecordPDFUtil(client.Id, 'TestPage');
    pdfUtil.generatePDFSync();

    Test.stopTest();

    // Verify PDF was created and linked
    List<ContentVersion> versions = [
      SELECT Id, Title, ContentDocumentId
      FROM ContentVersion
      WHERE Title LIKE 'Mini_App_Test_Client%'
    ];
    System.assertEquals(1, versions.size(), 'Expected one PDF to be created');

    List<ContentDocumentLink> links = [
      SELECT Id
      FROM ContentDocumentLink
      WHERE ContentDocumentId = :versions[0].ContentDocumentId AND LinkedEntityId = :client.Id
    ];
    System.assertEquals(1, links.size(), 'Expected PDF to be linked to client record');
  }

  @isTest
  static void testAsynchronousPDFGeneration() {
    // Get the test client
    Client__c client = [SELECT Id, Name FROM Client__c LIMIT 1];

    Test.startTest();

    // Create PDF asynchronously
    System.enqueueJob(new GenerateRecordPDFUtil(client.Id, 'TestPage'));

    Test.stopTest();

    // Verify PDF was created and linked
    List<ContentVersion> versions = [
      SELECT Id, Title, ContentDocumentId
      FROM ContentVersion
      WHERE Title LIKE 'Mini_App_Test_Client%'
    ];
    System.assertEquals(1, versions.size(), 'Expected one PDF to be created');

    List<ContentDocumentLink> links = [
      SELECT Id
      FROM ContentDocumentLink
      WHERE ContentDocumentId = :versions[0].ContentDocumentId AND LinkedEntityId = :client.Id
    ];
    System.assertEquals(1, links.size(), 'Expected PDF to be linked to client record');
  }

  @isTest
  static void testInvocableMethodSynchronous() {
    // Get the test client
    Client__c client = [SELECT Id, Name FROM Client__c LIMIT 1];

    Test.startTest();

    // Test invocable method with synchronous execution
    GenerateRecordPDFUtil.PDFRequest req = new GenerateRecordPDFUtil.PDFRequest();
    req.recordId = client.Id;
    req.visualforcePage = 'TestPage';
    req.runAsync = false;

    GenerateRecordPDFUtil.generatePDFFromFlow(new List<GenerateRecordPDFUtil.PDFRequest>{ req });

    Test.stopTest();

    // Verify PDF was created
    List<ContentVersion> versions = [
      SELECT Id
      FROM ContentVersion
      WHERE Title LIKE 'Mini_App_Test_Client%'
    ];
    System.assertEquals(1, versions.size(), 'Expected one PDF to be created');
  }

  @isTest
  static void testInvocableMethodAsynchronous() {
    // Get the test client
    Client__c client = [SELECT Id, Name FROM Client__c LIMIT 1];

    Test.startTest();

    // Test invocable method with asynchronous execution
    GenerateRecordPDFUtil.PDFRequest req = new GenerateRecordPDFUtil.PDFRequest();
    req.recordId = client.Id;
    req.visualforcePage = 'TestPage';
    req.runAsync = true;

    GenerateRecordPDFUtil.generatePDFFromFlow(new List<GenerateRecordPDFUtil.PDFRequest>{ req });

    Test.stopTest();

    // Verify PDF was created
    List<ContentVersion> versions = [
      SELECT Id
      FROM ContentVersion
      WHERE Title LIKE 'Mini_App_Test_Client%'
    ];
    System.assertEquals(1, versions.size(), 'Expected one PDF to be created');
  }

  @isTest
  static void testPdfNameGeneration() {
    // Get the test client
    Client__c client = [SELECT Id, Name FROM Client__c LIMIT 1];

    Test.startTest();

    // Create PDF synchronously
    GenerateRecordPDFUtil pdfUtil = new GenerateRecordPDFUtil(client.Id, 'TestPage');
    pdfUtil.generatePDFSync();

    Test.stopTest();

    // Verify PDF name format
    ContentVersion cv = [
      SELECT Title
      FROM ContentVersion
      WHERE Title LIKE 'Mini_App_Test_Client%'
      LIMIT 1
    ];

    System.assert(
      cv.Title.startsWith('Mini_App_Test_Client_'),
      'PDF name should start with Mini_App_Test_Client_'
    );
    System.assert(cv.Title.contains('_'), 'PDF name should contain underscores instead of spaces');
  }

  
}