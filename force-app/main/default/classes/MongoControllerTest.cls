/**
 * Unit Controller Test for MongoDB Calculations
 */
@isTest
private class MongoControllerTest {
  // Test data
  private static final String MOCK_RECORD_ID = '00Q0x0000000001AAA'; // Mock Lead ID
  private static final String MOCK_MONGO_ID = '507f1f77bcf86cd799439011';
  private static final String TEST_JSON_PAYLOAD = '{"name":"Test Name","email":"test@example.com"}';

  // Mock HTTP response class
  private class MockHttpResponseGenerator implements HttpCalloutMock {
    private Integer statusCode;
    private String body;

    public MockHttpResponseGenerator(Integer statusCode, String body) {
      this.statusCode = statusCode;
      this.body = body;
    }

    public HttpResponse respond(HttpRequest req) {
      HttpResponse res = new HttpResponse();
      res.setStatusCode(statusCode);
      res.setBody(body);
      return res;
    }
  }

  @isTest
  static void testSaveRawReport_Success() {
    // Setup test data
    String mockResponse = '{"_id":"' + MOCK_MONGO_ID + '","status":"success"}';

    // Create test Lead
    Lead testLead = new Lead(LastName = 'Test Lead', Company = 'Test Company');
    insert testLead;

    // Set mock callout
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(200, mockResponse));

    // Execute test
    Test.startTest();
    Map<String, Object> result = MongoController.saveRawReport(testLead.Id, TEST_JSON_PAYLOAD);
    Test.stopTest();

    // Verify results
    System.assertEquals('success', result.get('status'));
    System.assertEquals(MOCK_MONGO_ID, result.get('_id'));
    System.assertEquals(true, result.get('leadUpdated'));

    // Verify Lead was updated
    Lead updatedLead = [SELECT mongo_id__c FROM Lead WHERE Id = :testLead.Id];
    System.assertEquals(MOCK_MONGO_ID, updatedLead.mongo_id__c);
  }

  @isTest
  static void testSaveRawReport_ErrorResponse() {
    // Setup test data
    String mockResponse = '{"error":"Failed to save"}';

    // Set mock callout
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(500, mockResponse));

    // Execute test
    Test.startTest();
    Map<String, Object> result = MongoController.saveRawReport(MOCK_RECORD_ID, TEST_JSON_PAYLOAD);
    Test.stopTest();

    // Verify results
    System.assertEquals('error', result.get('status'));
    System.assertEquals(500, result.get('statusCode'));
    System.assertEquals('Failed to save raw report', result.get('message'));
  }

  @isTest
  static void testSaveRawReport_ParseError() {
    // Setup invalid JSON response
    String mockResponse = 'This is not valid JSON';

    // Set mock callout
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(200, mockResponse));

    // Execute test
    Test.startTest();
    Map<String, Object> result = MongoController.saveRawReport(MOCK_RECORD_ID, TEST_JSON_PAYLOAD);
    Test.stopTest();

    // Verify results
    System.assertEquals('error', result.get('status'));
    System.assertEquals('Failed to parse MongoDB response', result.get('message'));
    System.assertNotEquals(null, result.get('parseError'));
  }

  @isTest
  static void testSaveRawReport_Exception() {
    // No mock setup - will cause a callout exception

    // Execute test
    Test.startTest();
    Map<String, Object> result = MongoController.saveRawReport(MOCK_RECORD_ID, TEST_JSON_PAYLOAD);
    Test.stopTest();

    // Verify results
    System.assertEquals('error', result.get('status'));
    System.assert(((String) result.get('message')).startsWith('Error in saveRawReport:'));
  }

  @isTest
  static void testUpdateRawReportById_Success() {
    // Setup test data
    String mockResponse = '{"status":"updated","message":"Document updated successfully"}';

    // Set mock callout
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(200, mockResponse));

    // Execute test
    Test.startTest();
    String result;
    try {
      result = MongoController.updateRawReportById(MOCK_MONGO_ID, TEST_JSON_PAYLOAD);
    } catch (Exception e) {
      result = null;
    }
    Test.stopTest();

    // Verify results
    System.assertNotEquals(null, result);
    System.assertEquals(mockResponse, result);
  }

  @isTest
  static void testUpdateRawReportById_Error() {
    // Setup test data
    String mockResponse = '{"error":"Document not found"}';

    // Set mock callout
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(404, mockResponse));

    // Execute test
    Test.startTest();
    try {
      MongoController.updateRawReportById(MOCK_MONGO_ID, TEST_JSON_PAYLOAD);
      System.assert(false, 'Expected exception was not thrown');
    } catch (CalloutException e) {
      // Verify exception message
      System.assert(e.getMessage().contains('Failed to update raw report'));
    }
    Test.stopTest();
  }
}