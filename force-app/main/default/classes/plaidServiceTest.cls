@isTest
public class plaidServiceTest {
  @TestSetup
  static void setupTestData() {
    // Create test records once for all tests
    Lead testLead = new Lead(
      FirstName = 'Test',
      LastName = 'Lead',
      Company = 'Test Company',
      Plaid_ID__c = 'testPlaidId',
      ID_Verification_Status__c = 'success',
      Documentation__c = 'success'
    );
    insert testLead;

    Client__c testClient = new Client__c(
      First_Name__c = 'Test',
      Last_Name__c = 'Client',
      Name = 'Test Client',
      // Title = 'Test Client Title',
      Plaid_ID__c = 'testPlaidId',
      ID_Verification_Status__c = 'success',
      Documentation__c = 'success'
    );
    insert testClient;
  }

  @isTest
  static void testGetPlaidStatus() {
    // Mock HTTP response for getPlaidStatus
    Test.setMock(HttpCalloutMock.class, new PlaidServiceMock());

    // Call the method
    Test.startTest();
    Map<String, Object> result = plaidService.getPlaidStatus('testPlaidId');
    Test.stopTest();

    // Validate results
    System.assertNotEquals(null, result, 'Result should not be null');
    System.assertEquals('success', result.get('result'), 'Status result should be success');
  }

  @isTest
  static void testGetRecordData_Lead() {
    // Set up HTTP mock
    Test.setMock(HttpCalloutMock.class, new PlaidServiceMock());

    // Create instance of PDF mock
    GeneratePlaidPdfMock pdfMock = new GeneratePlaidPdfMock();
    pdfMock.returnUrl = 'https://mock-url.com/pdf';

    // Use dependency injection to set the mock
    plaidService.pdfGenerator = pdfMock;

    // Get test lead from setup
    Lead testLead = [SELECT Id FROM Lead LIMIT 1];

    // Call the method
    Test.startTest();
    plaidService.recordWrapper result = plaidService.getRecordData(testLead.Id);
    Test.stopTest();

    // Validate results
    System.assertNotEquals(null, result, 'Result should not be null');
    System.assertEquals(
      'https://mock-url.com/pdf',
      result.AttachmentLink,
      'PDF link should match mock'
    );
  }

  @isTest
  static void testGetRecordData_Client() {
    // Set up mock for GeneratePlaidPdf.getExistingPlaidPDF
    Test.setMock(HttpCalloutMock.class, new PlaidServiceMock());

    // Create instance of mock
    GeneratePlaidPdfMock pdfMock = new GeneratePlaidPdfMock();
    pdfMock.returnUrl = 'https://mock-url.com/pdf';

    // Set the mock
    plaidService.pdfGenerator = pdfMock;

    // Get test client from setup
    Client__c testClient = [SELECT Id FROM Client__c LIMIT 1];

    // Call the method
    Test.startTest();
    plaidService.recordWrapper result = plaidService.getRecordData(testClient.Id);
    Test.stopTest();

    // Validate results
    System.assertNotEquals(null, result, 'Result should not be null');
    System.assertEquals(
      'https://mock-url.com/pdf',
      result.AttachmentLink,
      'PDF link should match mock'
    );
  }

  @isTest
  static void testGetRecordData_NoPdf() {
    // Set up mock for GeneratePlaidPdf.getExistingPlaidPDF
    Test.setMock(HttpCalloutMock.class, new PlaidServiceMock());

    // Create instance of mock
    GeneratePlaidPdfMock pdfMock = new GeneratePlaidPdfMock();
    pdfMock.returnUrl = null;

    // Set the mock
    plaidService.pdfGenerator = pdfMock;

    // Get test lead from setup
    Lead testLead = [SELECT Id FROM Lead LIMIT 1];

    // Call the method
    Test.startTest();
    plaidService.recordWrapper result = plaidService.getRecordData(testLead.Id);
    Test.stopTest();

    // Validate results
    System.assertNotEquals(null, result, 'Result should not be null');
    System.assertEquals(
      null,
      result.AttachmentLink,
      'AttachmentLink should be null when no PDF exists'
    );
  }

  @isTest
  static void testGetRecordData_ProcessingPdf() {
    // Set up mock for GeneratePlaidPdf.getExistingPlaidPDF
    Test.setMock(HttpCalloutMock.class, new PlaidServiceMock());

    // Create instance of mock
    GeneratePlaidPdfMock pdfMock = new GeneratePlaidPdfMock();
    pdfMock.returnUrl = 'PDF_PROCESSING';

    // Set the mock
    plaidService.pdfGenerator = pdfMock;

    // Get test lead from setup
    Lead testLead = [SELECT Id FROM Lead LIMIT 1];

    // Call the method
    Test.startTest();
    plaidService.recordWrapper result = plaidService.getRecordData(testLead.Id);
    Test.stopTest();

    // Validate results
    System.assertNotEquals(null, result, 'Result should not be null');
    System.assertEquals(
      'PDF_PROCESSING',
      result.AttachmentLink,
      'AttachmentLink should show processing state'
    );
  }

  @isTest
  static void testGetRecordData_BlockedPdf() {
    // Set up mock for GeneratePlaidPdf.getExistingPlaidPDF
    Test.setMock(HttpCalloutMock.class, new PlaidServiceMock());

    // Create instance of mock
    GeneratePlaidPdfMock pdfMock = new GeneratePlaidPdfMock();
    pdfMock.returnUrl = 'PDF_GENERATION_BLOCKED';

    // Set the mock
    plaidService.pdfGenerator = pdfMock;

    // Get test lead from setup
    Lead testLead = [SELECT Id FROM Lead LIMIT 1];

    // Call the method
    Test.startTest();
    plaidService.recordWrapper result = plaidService.getRecordData(testLead.Id);
    Test.stopTest();

    // Validate results
    System.assertNotEquals(null, result, 'Result should not be null');
    System.assertEquals(
      'PDF_GENERATION_BLOCKED',
      result.AttachmentLink,
      'AttachmentLink should show blocked state'
    );
  }

  @isTest
  static void testUpdateProspectRecord_Client() {
    // Get test client from setup
    Client__c testClient = [SELECT Id FROM Client__c LIMIT 1];

    // Call the method with new parameters
    Test.startTest();
    plaidService.updateProspectRecord(
      testClient.Id,
      'newPlaidId',
      'success',
      'success',
      'success',
      'success',
      'success',
      'success',
      '123-45-6789',
      'CUST123',
      '1995-09-20'
    );
    Test.stopTest();

    // Verify updates
    Client__c updatedClient = [
      SELECT
        Id,
        Plaid_ID__c,
        KYC__c,
        Selfie__c,
        Documentation__c,
        Risk__c,
        Watchlist_Screening__c,
        ID_Verification_Status__c,
        Social_Security__c,
        PlaidCustomerReference__c
      FROM Client__c
      WHERE Id = :testClient.Id
    ];

    System.assertEquals('newPlaidId', updatedClient.Plaid_ID__c);
    System.assertEquals('success', updatedClient.KYC__c);
    System.assertEquals('success', updatedClient.Selfie__c);
    System.assertEquals('success', updatedClient.Documentation__c);
    System.assertEquals('success', updatedClient.Risk__c);
    System.assertEquals('success', updatedClient.Watchlist_Screening__c);
    System.assertEquals('success', updatedClient.ID_Verification_Status__c);
    System.assertEquals('123-45-6789', updatedClient.Social_Security__c);
    System.assertEquals('CUST123', updatedClient.PlaidCustomerReference__c);
    // System.assertEquals('1995-09-20', updatedClient.plaid_birthdate__c);
  }

  @isTest
  static void testGetPlaidStatusException() {
    // Mock HTTP response for getPlaidStatus to simulate an error
    Test.setMock(HttpCalloutMock.class, new PlaidServiceMockError());

    // Test data
    String plaidId = 'testPlaidId';

    // Call the method and expect no exception (graceful error handling)
    Test.startTest();
    Map<String, Object> result = plaidService.getPlaidStatus(plaidId);
    Test.stopTest();

    // Verify null is returned for error case
    System.assertEquals(null, result, 'Should return null on error');
  }

    
@isTest
static void testGetPlaidStatus_EmptyPlaidId() {
    Test.startTest();
    // Call the method with a null Plaid ID to test the initial check
    Map<String, Object> result = plaidService.getPlaidStatus(null);
    Test.stopTest();

    // Verify the method returns null gracefully
    System.assertEquals(null, result, 'Should return null when Plaid ID is empty or null.');
}

@isTest
static void testUpdateProspectRecord_DmlException() {
    // Setup: Delete a record so the update will fail, testing the try-catch block
    Lead testLead = [SELECT Id FROM Lead LIMIT 1];
    delete testLead;

    Test.startTest();
    try {
        // Attempt to update the deleted record
        plaidService.updateProspectRecord(
            testLead.Id, 'id', 's', 's', 's', 's', 's', 's', 's', 's', 's'
        );
        // The DmlException should be caught by the method's internal catch block
    } catch (Exception e) {
        // If an exception escapes to here, the handling failed
        System.assert(false, 'Method should have gracefully handled the DML exception. Got: ' + e.getMessage());
    }
    Test.stopTest();

    // Verify that no unhandled exception was thrown
    System.assert(true, 'Test completed, covering the exception handling block.');
}
       
  // Mock class for successful HTTP responses
  private class PlaidServiceMock implements HttpCalloutMock {
    public HttpResponse respond(HttpRequest request) {
      HttpResponse response = new HttpResponse();
      response.setStatusCode(200);
      if (request.getEndpoint().contains('status')) {
        response.setBody(
          '{"result": "success", "documentVerification": "success", "idVerification": "success"}'
        );
      } else if (request.getEndpoint().contains('pdf_demo_plaid')) {
        response.setHeader('Content-Type', 'application/pdf');
        response.setBodyAsBlob(Blob.valueOf('%PDF-1.4\n%MOCK PDF CONTENT'));
      }
      return response;
    }
  }

  // Mock class for error HTTP responses
  private class PlaidServiceMockError implements HttpCalloutMock {
    public HttpResponse respond(HttpRequest request) {
      HttpResponse response = new HttpResponse();
      response.setStatusCode(404);
      response.setStatus('Not Found');
      return response;
    }
  }

  // Mock for GeneratePlaidPdf.getExistingPlaidPDF
  // Replace the static mock with this instance-based version
  public class GeneratePlaidPdfMock implements plaidService.GeneratePlaidPdfInterface {
    public String returnUrl;

    public String getExistingPlaidPDF(String plaidId, Id recId) {
      return returnUrl;
    }
  }
}