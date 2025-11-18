@isTest
public class GeneratePlaidPdfTest {
  // Mock HTTP response for callout
  class MockHttpResponseGenerator implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
      HttpResponse res = new HttpResponse();
      res.setHeader('Content-Type', 'application/pdf');
      res.setBodyAsBlob(Blob.valueOf('Mock PDF content'));
      res.setStatusCode(200);
      return res;
    }
  }

  @TestSetup
  static void setupTestData() {
    // Create test records with various statuses

    // 1. Lead with successful verification and documentation
    Lead successLead = new Lead(
      FirstName = 'Success',
      LastName = 'Lead',
      Company = 'TestCompany',
      Plaid_ID__c = 'plaid_success',
      ID_Verification_Status__c = 'success',
      Documentation__c = 'success'
    );

    // 2. Lead with manually approved verification and documentation
    Lead approvedLead = new Lead(
      FirstName = 'Approved',
      LastName = 'Lead',
      Company = 'TestCompany',
      Plaid_ID__c = 'plaid_approved',
      ID_Verification_Status__c = 'manually_approved',
      Documentation__c = 'manually_approved'
    );

    // 3. Lead with failed verification
    Lead failedLead = new Lead(
      FirstName = 'Failed',
      LastName = 'Lead',
      Company = 'TestCompany',
      Plaid_ID__c = 'plaid_failed',
      ID_Verification_Status__c = 'failed',
      Documentation__c = 'success'
    );

    // 4. Lead with pending verification
    Lead pendingLead = new Lead(
      FirstName = 'Pending',
      LastName = 'Lead',
      Company = 'TestCompany',
      Plaid_ID__c = 'plaid_pending',
      ID_Verification_Status__c = 'pending',
      Documentation__c = 'pending'
    );

    insert new List<Lead>{ successLead, approvedLead, failedLead, pendingLead };

    // Create Client records as well
    Client__c successClient = new Client__c(
      Name = 'Success Client',
      First_Name__c = 'Success',
      Last_Name__c = 'Client',
      Plaid_ID__c = 'client_success',
      ID_Verification_Status__c = 'success',
      Documentation__c = 'success'
    );

    insert successClient;
  }

  static void createAttachmentForLead(Id leadId) {
    // Create attachment with proper naming convention
    Attachment att = new Attachment(
      Name = 'idv_testAttachment.pdf',
      Body = Blob.valueOf('test content'),
      ParentId = leadId
    );
    insert att;
  }

  static Id createContentVersionForRecord(Id recordId) {
    // Create content version
    ContentVersion cv = new ContentVersion(
      Title = 'idv_testContentVersion.pdf',
      PathOnClient = 'idv_testContentVersion.pdf',
      VersionData = Blob.valueOf('PDF data'),
      Origin = 'C',
      SharingPrivacy = 'N'
    );
    insert cv;

    // Get the ContentDocumentId
    cv = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];

    // Link ContentDocument to record
    ContentDocumentLink cdl = new ContentDocumentLink();
    cdl.LinkedEntityId = recordId;
    cdl.ContentDocumentId = cv.ContentDocumentId;
    cdl.ShareType = 'V';
    cdl.Visibility = 'AllUsers';
    insert cdl;

    // Create distribution
    ContentDistribution cd = new ContentDistribution(
      Name = 'idv_testContentDist',
      ContentVersionId = cv.Id,
      PreferencesAllowViewInBrowser = true,
      PreferencesLinkLatestVersion = true,
      PreferencesNotifyOnVisit = false,
      PreferencesPasswordRequired = false,
      PreferencesAllowOriginalDownload = true
    );
    insert cd;

    return cv.Id;
  }

  @isTest
  static void testGetExistingPlaidPDF_withAttachment() {
    Lead lead = [SELECT Id, Plaid_ID__c FROM Lead WHERE FirstName = 'Success' LIMIT 1];
    createAttachmentForLead(lead.Id);

    Test.startTest();
    String resultUrl = GeneratePlaidPdf.getExistingPlaidPDF(lead.Plaid_ID__c, lead.Id);
    Test.stopTest();

    System.debug('resultUrl: ' + resultUrl);
    // Verify URL starts with the attachment download path
    System.assert(
      resultUrl.startsWith('/servlet/servlet.FileDownload?file='),
      'Expected attachment URL pattern'
    );
  }

  @isTest
  static void testGetExistingPlaidPDF_withContentVersion() {
    Client__c client = [SELECT Id, Plaid_ID__c FROM Client__c LIMIT 1];
    Id contentVersionId = createContentVersionForRecord(client.Id);

    // Update client with ContentVersionId
    client.ContentVersionId__c = contentVersionId;
    update client;

    Test.startTest();
    String resultUrl = GeneratePlaidPdf.getExistingPlaidPDF(client.Plaid_ID__c, client.Id);
    Test.stopTest();

    // In tests, ContentDistribution URL won't have an actual value,
    // but it should be a non-null result that's not one of our special codes
    System.assertNotEquals(null, resultUrl, 'URL should not be null');
    System.assertNotEquals('PDF_PROCESSING', resultUrl, 'Should not be processing');
    System.assertNotEquals('PDF_GENERATION_BLOCKED', resultUrl, 'Should not be blocked');
  }

  @isTest
  static void testGetExistingPlaidPDF_statusBlocked() {
    Lead lead = [SELECT Id, Plaid_ID__c FROM Lead WHERE FirstName = 'Failed' LIMIT 1];

    Test.startTest();
    String result = GeneratePlaidPdf.getExistingPlaidPDF(lead.Plaid_ID__c, lead.Id);
    Test.stopTest();

    System.assertEquals(
      'PDF_GENERATION_BLOCKED',
      result,
      'Should return PDF_GENERATION_BLOCKED for failed verification'
    );
  }

  @isTest
  static void testGetExistingPlaidPDF_pendingStatus() {
    Lead lead = [SELECT Id, Plaid_ID__c FROM Lead WHERE FirstName = 'Pending' LIMIT 1];

    Test.startTest();
    String result = GeneratePlaidPdf.getExistingPlaidPDF(lead.Plaid_ID__c, lead.Id);
    Test.stopTest();

    System.assertEquals(
      'PDF_GENERATION_BLOCKED',
      result,
      'Should return PDF_GENERATION_BLOCKED for pending verification'
    );
  }

  @isTest
  static void testGetExistingPlaidPDF_noPDFWithValidStatus() {
    Lead lead = [SELECT Id, Plaid_ID__c FROM Lead WHERE FirstName = 'Success' LIMIT 1];
    // Don't create any attachments or content versions

    Test.startTest();
    String result = GeneratePlaidPdf.getExistingPlaidPDF(lead.Plaid_ID__c, lead.Id);
    Test.stopTest();

    System.assertEquals(
      'PDF_PROCESSING',
      result,
      'Should return PDF_PROCESSING when PDF generation is needed'
    );
  }

  @isTest
  static void testGetExistingPlaidPDF_invalidInput() {
    Test.startTest();
    String result = GeneratePlaidPdf.getExistingPlaidPDF(null, null);
    Test.stopTest();

    System.assertEquals(null, result, 'Expected null due to invalid input');
  }

  @isTest
  static void testGenNewPdf() {
    Lead lead = [SELECT Id, Plaid_ID__c FROM Lead WHERE FirstName = 'Success' LIMIT 1];

    Test.startTest();
    String result = GeneratePlaidPdf.genNewPdf(lead.Id, lead.Plaid_ID__c);
    Test.stopTest();

    System.assertEquals('PDF_PROCESSING', result, 'Should return PDF_PROCESSING');

    // Check that a job was enqueued (indirectly by counting async jobs)
    // We can't directly verify this in tests, but the method should complete without errors
  }

  @isTest
  static void testExecute_generatesPdf() {
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

    Lead lead = [SELECT Id, Plaid_ID__c FROM Lead WHERE FirstName = 'Success' LIMIT 1];

    Test.startTest();
    GeneratePlaidPdf job = new GeneratePlaidPdf(lead.Plaid_ID__c, lead.Id);
    System.enqueueJob(job);
    Test.stopTest();

    // Assert a content version now exists
    List<ContentVersion> versions = [
      SELECT Id
      FROM ContentVersion
      WHERE Title LIKE :(lead.Plaid_ID__c + '%')
    ];
    System.assertNotEquals(0, versions.size(), 'Expected ContentVersion to be created');

    // Check if the record has updated ContentVersionId__c
    Lead updatedLead = [SELECT ContentVersionId__c FROM Lead WHERE Id = :lead.Id];
    System.assertNotEquals(
      null,
      updatedLead.ContentVersionId__c,
      'Expected ContentVersionId__c to be populated'
    );
  }

  @isTest
  static void testDeleteExistingPdfFiles() {
    Lead lead = [SELECT Id, Plaid_ID__c FROM Lead WHERE FirstName = 'Approved' LIMIT 1];

    // Create both an attachment and a content version
    createAttachmentForLead(lead.Id);
    createContentVersionForRecord(lead.Id);

    // Count files before test
    Integer attachmentsBefore = [SELECT COUNT() FROM Attachment WHERE ParentId = :lead.Id];
    Integer contentDocsBefore = [
      SELECT COUNT()
      FROM ContentDocumentLink
      WHERE LinkedEntityId = :lead.Id
    ];

    System.assert(attachmentsBefore > 0, 'Should have at least one attachment');
    System.assert(contentDocsBefore > 0, 'Should have at least one content document');

    // Call execute which will trigger deleteExistingPdfFiles
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

    Test.startTest();
    GeneratePlaidPdf job = new GeneratePlaidPdf(lead.Plaid_ID__c, lead.Id);
    System.enqueueJob(job);
    Test.stopTest();

    // Count files after test - should be 1 new ContentVersion
    Integer attachmentsAfter = [SELECT COUNT() FROM Attachment WHERE ParentId = :lead.Id];

    // Verify existing files were deleted
    System.assertEquals(0, attachmentsAfter, 'Attachments should be deleted');

    // New content document should be created
    Integer contentDocsAfter = [
      SELECT COUNT()
      FROM ContentDocumentLink
      WHERE LinkedEntityId = :lead.Id
    ];
    System.assertNotEquals(0, contentDocsAfter, 'Should have at least one content document after');
  }
}