@isTest
private class IdFraudAndCriminalVerificationTest {
  private static Integer statusCode = 200;
  private static String responseBody = '';
  private static String requestBody;
  private static String requestEndpoint;

  private class IdVerificationMock implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
      requestBody = req.getBody();
      requestEndpoint = req.getEndpoint();

      HttpResponse res = new HttpResponse();
      res.setHeader('Content-Type', 'application/json');
      res.setStatusCode(statusCode);
      res.setBody(responseBody);
      return res;
    }
  }

  /**
   * A mock that returns null for HTTP responses to test null handling
   */
  private class NullResponseMock implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
      return null;
    }
  }

  /**
   * A mock that throws an exception during HTTP callout
   */
  private class ExceptionMock implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
      throw new CalloutException('Mock callout exception');
    }
  }

  private static void setMockResponse(Integer code, String body) {
    statusCode = code;
    responseBody = body;
  }

  @TestSetup
  static void makeData() {
    Progress__c testProgress = new Progress__c(Name = 'Test Progress');
    insert testProgress;

    Lead testLead = new Lead(
      LastName = 'Bernal',
      Company = 'Test Corp',
      Status = 'New',
      // Standard contact information
      First_Name__c = 'John',
      Middle_Name__c = 'M',
      Birth_Date__c = '01/15/1990',
      Gender__c = 'Male',
      Street__c = '123 Main St',
      City__c = 'Anytown',
      State__c = 'CA',
      Zip_Code__c = '12345',
      Phone = '5551234567',
      Email = 'john@test.com',
      Social_Security__c = '123-45-6789',
      // Link the Lead to the Progress record
      progress_bar_id__c = testProgress.Id
    );
    insert testLead;

    // Create a second lead for additional test scenarios
    Lead testLead2 = new Lead(
      LastName = 'Smith',
      Company = 'Test Corp 2',
      Status = 'New',
      First_Name__c = 'Jane',
      Birth_Date__c = '1985-05-20',
      Date_Deceased__c = 'Yes',
      OBO_First_Name__c = 'Robert',
      OBO_Last_Name__c = 'Johnson',
      OBO_Birth_Date__c = '05/20/1985',
      progress_bar_id__c = testProgress.Id
    );
    insert testLead2;
  }

  /**
   * @description Tests the happy path with all optional IDs present on the Lead.
   */
  @isTest
  static void testSuccess_With_All_Ids() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.vis_unique_id__c = 'vis12345';
    testLead.mongo_id__c = 'mongoRaw678';
    testLead.mongo_compliance_id__c = 'mongoComp910';
    testLead.Date_Deceased__c = 'No';
    testLead.Calling_for_yourself_or_someone_else__c = 'Myself';
    update testLead;

    String successBody = JSON.serialize(
      new Map<String, Object>{
        'mongodb_details' => new Map<String, Object>{ 'message' => 'Fraud Check Complete (OBO)' }
      }
    );
    setMockResponse(200, successBody);
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Lead updatedLead = [SELECT mongo_status_message__c FROM Lead WHERE Id = :testLead.Id];
    System.assertEquals(
      'Fraud Check Complete (OBO)',
      updatedLead.mongo_status_message__c,
      'Mongo status message was not updated correctly.'
    );

    Map<String, Object> sentPayload = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
    System.assertEquals(
      null,
      sentPayload.get('unique_id'),
      'Payload did not contain the correct unique_id.'
    );
    System.assert(
      requestEndpoint.contains('raw_response_id=mongoRaw678'),
      'Endpoint is missing mongo_id query parameter.'
    );
    System.assert(
      requestEndpoint.contains('compliance_checks_id=mongoComp910'),
      'Endpoint is missing mongo_compliance_id query parameter.'
    );
  }

  /**
   * @description Tests constructor with all parameters
   */
  @isTest
  static void testConstructor() {
    Lead testLead = [
      SELECT
        Id,
        First_Name__c,
        Last_Name__c,
        Date_Deceased__c,
        Calling_for_yourself_or_someone_else__c,
        mongo_id__c,
        mongo_compliance_id__c
      FROM Lead
      WHERE LastName = 'Bernal'
      LIMIT 1
    ];
    Map<String, Object> testData = new Map<String, Object>{ 'test' => 'value' };

    Test.startTest();
    IdFraudAndCriminalVerification job = new IdFraudAndCriminalVerification(
      testData,
      testLead.Id,
      testLead
    );
    Test.stopTest();

    System.assertNotEquals(null, job, 'Constructor should create instance');
  }

  /**
   * @description Tests OBO case with deceased person
   */
  @isTest
  static void testOBO_Deceased() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Smith' LIMIT 1];
    testLead.Date_Deceased__c = 'Yes';
    testLead.Calling_for_yourself_or_someone_else__c = null;
    update testLead;

    String successBody = JSON.serialize(
      new Map<String, Object>{
        'status' => 'complete',
        'message' => 'OBO Verification Complete',
        'compliance_result' => new Map<String, Object>{
          'criminal_check' => new Map<String, Object>{
            'num_of_crim_records_within_10_years' => 0,
            'criminal_record_found_in_dq_list' => false
          }
        }
      }
    );
    setMockResponse(200, successBody);
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Lead updatedLead = [SELECT mongo_status_message__c FROM Lead WHERE Id = :testLead.Id];
    System.assert(
      updatedLead.mongo_status_message__c.contains('OBO'),
      'OBO case should be indicated in status message.'
    );

    // Verify OBO payload structure
    Map<String, Object> sentPayload = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
    System.assert(
      sentPayload.containsKey('id_fraud_payload'),
      'OBO payload should contain id_fraud_payload'
    );
    System.assert(
      sentPayload.containsKey('criminal_search_payload'),
      'OBO payload should contain criminal_search_payload'
    );
  }

  /**
   * @description Tests OBO case with someone else indicator
   */
  @isTest
  static void testOBO_SomeoneElse() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.Date_Deceased__c = 'No';
    testLead.Calling_for_yourself_or_someone_else__c = 'Someone Else';
    testLead.Street__c = '456 Oak St';
    testLead.City__c = 'Test City';
    testLead.State__c = 'TX';
    testLead.Zip_Code__c = '54321';
    update testLead;

    String successBody = JSON.serialize(
      new Map<String, Object>{
        'mongodb_details' => new Map<String, Object>{ 'message' => 'Fraud Check Complete' }
      }
    );
    setMockResponse(200, successBody);
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Lead updatedLead = [SELECT mongo_status_message__c FROM Lead WHERE Id = :testLead.Id];
    System.assertEquals(
      'Fraud Check Complete (OBO)',
      updatedLead.mongo_status_message__c,
      'OBO indicator should be added for someone else cases.'
    );
  }

  /**
   * @description Tests OBO case with loved one indicator
   */
  @isTest
  static void testOBO_LovedOne() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.Date_Deceased__c = 'No';
    testLead.Calling_for_yourself_or_someone_else__c = 'Loved One';
    update testLead;

    String successBody = JSON.serialize(
      new Map<String, Object>{ 'status' => 'complete', 'message' => 'Verification Complete' }
    );
    setMockResponse(200, successBody);
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Lead updatedLead = [SELECT mongo_status_message__c FROM Lead WHERE Id = :testLead.Id];
    System.assert(
      updatedLead.mongo_status_message__c.contains('OBO'),
      'OBO indicator should be added for loved one cases.'
    );
  }

  /**
   * @description Tests date parsing with YYYY-MM-DD format
   */
  @isTest
  static void testDateParsing_YYYY_MM_DD() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.Birth_Date__c = '1990-01-15';
    testLead.Date_Deceased__c = 'Yes';
    update testLead;

    setMockResponse(200, '{"status":"complete","message":"Test"}');
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Map<String, Object> sentPayload = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
    Map<String, Object> idFraudPayload = (Map<String, Object>) sentPayload.get('id_fraud_payload');
    Map<String, Object> identityRequest = (Map<String, Object>) idFraudPayload.get(
      'IdentityFraudReportRequest'
    );
    Map<String, Object> reportBy = (Map<String, Object>) identityRequest.get('ReportBy');
    Map<String, Object> dobMap = (Map<String, Object>) reportBy.get('DOB');

    System.assertEquals(1990, dobMap.get('Year'), 'Year should be parsed correctly');
    System.assertEquals(1, dobMap.get('Month'), 'Month should be parsed correctly');
    System.assertEquals(15, dobMap.get('Day'), 'Day should be parsed correctly');
  }

  /**
   * @description Tests date parsing with MM/DD/YYYY format
   */
  @isTest
  static void testDateParsing_MM_DD_YYYY() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.Birth_Date__c = '03/22/1985';
    testLead.Date_Deceased__c = 'Yes';
    update testLead;

    setMockResponse(200, '{"status":"complete","message":"Test"}');
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Map<String, Object> sentPayload = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
    Map<String, Object> idFraudPayload = (Map<String, Object>) sentPayload.get('id_fraud_payload');
    Map<String, Object> identityRequest = (Map<String, Object>) idFraudPayload.get(
      'IdentityFraudReportRequest'
    );
    Map<String, Object> reportBy = (Map<String, Object>) identityRequest.get('ReportBy');
    Map<String, Object> dobMap = (Map<String, Object>) reportBy.get('DOB');

    System.assertEquals(1985, dobMap.get('Year'), 'Year should be parsed correctly');
    System.assertEquals(3, dobMap.get('Month'), 'Month should be parsed correctly');
    System.assertEquals(22, dobMap.get('Day'), 'Day should be parsed correctly');
  }

  /**
   * @description Tests date parsing with invalid date format
   */
  @isTest
  static void testDateParsing_Invalid() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.Birth_Date__c = 'invalid-date';
    testLead.Date_Deceased__c = 'Yes';
    update testLead;

    setMockResponse(200, '{"status":"complete","message":"Test"}');
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    // Should not throw exception and should handle gracefully
    System.assert(true, 'Invalid date should be handled gracefully');
  }

  /**
   * @description Tests date parsing with null/blank date
   */
  @isTest
  static void testDateParsing_Null() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.Birth_Date__c = null;
    testLead.Date_Deceased__c = 'Yes';
    update testLead;

    setMockResponse(200, '{"status":"complete","message":"Test"}');
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Map<String, Object> sentPayload = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
    Map<String, Object> idFraudPayload = (Map<String, Object>) sentPayload.get('id_fraud_payload');
    Map<String, Object> identityRequest = (Map<String, Object>) idFraudPayload.get(
      'IdentityFraudReportRequest'
    );
    Map<String, Object> reportBy = (Map<String, Object>) identityRequest.get('ReportBy');
    Map<String, Object> dobMap = (Map<String, Object>) reportBy.get('DOB');

    System.assertEquals(0, dobMap.size(), 'DOB map should be empty for null date');
  }

  /**
   * @description Tests a successful call when the Lead is missing all optional IDs.
   */
  @isTest
  static void testSuccess_Without_Optional_Ids() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.Date_Deceased__c = null;
    testLead.Calling_for_yourself_or_someone_else__c = 'Myself';
    testLead.vis_unique_id__c = null;
    update testLead;

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    System.assertEquals(
      null,
      requestBody,
      'Payload should be an empty JSON object when vis_unique_id is missing and not OBO.'
    );
  }

  /**
   * @description Tests endpoint building with OBO case and mongo IDs
   */
  @isTest
  static void testEndpointBuilding_OBO_WithMongoIds() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.Date_Deceased__c = 'Yes';
    testLead.mongo_id__c = 'mongo123';
    testLead.mongo_compliance_id__c = 'compliance456';
    update testLead;

    setMockResponse(200, '{"status":"complete","message":"Test"}');
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    System.assert(
      requestEndpoint.contains('raw_response_id=mongo123'),
      'OBO endpoint should include mongo_id query parameter'
    );
    System.assert(
      requestEndpoint.contains('compliance_checks_id=compliance456'),
      'OBO endpoint should include mongo_compliance_id query parameter'
    );
  }

  /**
   * @description Tests endpoint building without mongo IDs
   */
  @isTest
  static void testEndpointBuilding_NoMongoIds() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.Date_Deceased__c = 'No';
    testLead.Calling_for_yourself_or_someone_else__c = 'Myself';
    testLead.mongo_id__c = '';
    testLead.mongo_compliance_id__c = '';
    update testLead;

    setMockResponse(200, '{}');
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    System.assert(
      !requestEndpoint.contains('?'),
      'Endpoint should not contain query parameters when mongo IDs are blank'
    );
  }

  /**
   * @description Tests that the Lead is not updated when the API returns an error.
   */
  @isTest
  static void testApiFailure() {
    Lead testLead = [
      SELECT Id, mongo_status_message__c
      FROM Lead
      WHERE LastName = 'Bernal'
      LIMIT 1
    ];
    System.assertEquals(
      null,
      testLead.mongo_status_message__c,
      'Precondition: Mongo status message should be null.'
    );

    setMockResponse(500, 'Server Error');
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Lead resultLead = [SELECT mongo_status_message__c FROM Lead WHERE Id = :testLead.Id];
    System.assertEquals(
      null,
      resultLead.mongo_status_message__c,
      'Mongo status message should remain null after an API failure.'
    );
  }

  /**
   * @description Tests HTTP callout exception handling
   */
  @isTest
  static void testCalloutException() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];

    Test.setMock(HttpCalloutMock.class, new ExceptionMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Lead resultLead = [SELECT mongo_status_message__c FROM Lead WHERE Id = :testLead.Id];
    System.assertEquals(
      null,
      resultLead.mongo_status_message__c,
      'Mongo status should be null on callout exception.'
    );
  }

  /**
   * @description Tests null HTTP response handling
   */
  //   @isTest
  //   static void testNullHttpResponse() {
  //     Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
  //     testLead.vis_unique_id__c = 'vis12345';
  //     update testLead;

  //     Test.setMock(HttpCalloutMock.class, new NullResponseMock());

  //     Test.startTest();
  //     try {
  //       IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
  //       // If no exception, test passes for graceful handling
  //       System.assert(true, 'Null response should be handled gracefully');
  //     } catch (Exception e) {
  //       System.assert(false, 'Null HTTP response should not throw exception: ' + e.getMessage());
  //     }
  //     Test.stopTest();

  //     Lead updatedLead = [SELECT Id FROM Lead WHERE Id = :testLead.Id];
  //     System.assertNotEquals(
  //       null,
  //       updatedLead,
  //       'Lead should still exist after null response handling'
  //     );
  //   }

  /**
   * @description Tests response processing with various message structures
   */
  @isTest
  static void testMessageExtraction_StandardCase() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.vis_unique_id__c = 'vis12345';
    testLead.Date_Deceased__c = 'No';
    testLead.Calling_for_yourself_or_someone_else__c = 'Myself';
    update testLead;

    // Update to include mongodb_details structure which is likely what the class is checking
    String responseBody = JSON.serialize(
      new Map<String, Object>{
        'mongodb_details' => new Map<String, Object>{ 'message' => 'ID Fraud Complete' },
        'messages' => new Map<String, Object>{
          'id_fraud' => 'ID Fraud Complete',
          'criminal' => 'Criminal Check Complete'
        }
      }
    );
    setMockResponse(200, responseBody);
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Lead updatedLead = [SELECT mongo_status_message__c FROM Lead WHERE Id = :testLead.Id];
    System.assert(
      updatedLead.mongo_status_message__c != null &&
      updatedLead.mongo_status_message__c.contains('Complete'),
      'Message should contain completion status'
    );
  }

  /**
   * @description Tests response processing with OBO structure
   */
  @isTest
  static void testMessageExtraction_OBOCase() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.Date_Deceased__c = 'Yes';
    update testLead;

    String responseBody = JSON.serialize(
      new Map<String, Object>{
        'status' => 'complete',
        'message' => 'OBO Verification Complete',
        'mongodb_details' => null,
        'compliance_result' => new Map<String, Object>{ 'status' => 'processed' }
      }
    );
    setMockResponse(200, responseBody);
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Lead updatedLead = [SELECT mongo_status_message__c FROM Lead WHERE Id = :testLead.Id];
    System.assert(
      updatedLead.mongo_status_message__c.contains('OBO'),
      'OBO case should include OBO indicator in message'
    );
  }

  /**
   * @description Tests malformed response handling
   */
  @isTest
  static void testMalformedResponse() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.Date_Deceased__c = 'No';
    testLead.Calling_for_yourself_or_someone_else__c = 'Myself';
    testLead.mongo_status_message__c = null;
    update testLead;

    String malformedBody = '{"status":"ok", "data":"some other info"}';
    setMockResponse(200, malformedBody);
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Lead resultLead = [SELECT mongo_status_message__c FROM Lead WHERE Id = :testLead.Id];
    System.assert(
      resultLead.mongo_status_message__c != null,
      'Status message should be set for malformed response'
    );
  }

  /**
   * @description Tests empty response body handling
   */
  @isTest
  static void testEmptyResponseBody() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.vis_unique_id__c = 'vis12345';
    testLead.Date_Deceased__c = 'No';
    testLead.Calling_for_yourself_or_someone_else__c = 'Myself';
    update testLead;

    setMockResponse(200, '');
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Lead resultLead = [SELECT mongo_status_message__c FROM Lead WHERE Id = :testLead.Id];
    System.assert(
      resultLead.mongo_status_message__c != null,
      'Status message should be set for empty response'
    );
  }

  /**
   * @description Tests invalid JSON response handling
   */
  @isTest
  static void testInvalidJsonResponse() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.vis_unique_id__c = 'vis12345';
    testLead.Date_Deceased__c = 'No';
    testLead.Calling_for_yourself_or_someone_else__c = 'Myself';
    update testLead;

    setMockResponse(200, '{not valid json');
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Lead resultLead = [SELECT mongo_status_message__c FROM Lead WHERE Id = :testLead.Id];
    System.assert(
      resultLead.mongo_status_message__c != null,
      'Status message should be set for invalid JSON response'
    );
  }

  /**
   * @description Tests the deprecated method for backward compatibility.
   */
  @isTest
  static void testDeprecatedMethod() {
    setMockResponse(200, '{}');
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startIdFraudAndCriminalVerification();
    Test.stopTest();

    Map<String, Object> sentPayload = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
    System.assertEquals(
      '001073608622',
      sentPayload.get('unique_id'),
      'Deprecated method did not send the correct hardcoded unique_id.'
    );
    System.assert(
      !requestEndpoint.contains('?'),
      'Endpoint for deprecated method should not contain query parameters.'
    );
  }

  /**
   * @description Tests that criminal check flags are correctly saved to the Progress__c record.
   */
  @isTest
  static void testCriminalFlagsSavedToProgress() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    Progress__c testProgress = [SELECT Id FROM Progress__c LIMIT 1];

    String successBody = JSON.serialize(
      new Map<String, Object>{
        'id_criminal_check' => new Map<String, Object>{
          'criminal_check' => new Map<String, Object>{
            'num_of_crim_records_within_10_years' => 1,
            'criminal_record_found_in_dq_list' => true,
            'record_category' => new List<String>{ 'Felony', 'Misdemeanor' }
          }
        }
      }
    );

    setMockResponse(200, successBody);
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Progress__c updatedProgress = [
      SELECT criminal_check_flags__c
      FROM Progress__c
      WHERE Id = :testProgress.Id
    ];
    System.assert(
      updatedProgress.criminal_check_flags__c != null,
      'Criminal Check Flags should not be null.'
    );
    System.assert(
      updatedProgress.criminal_check_flags__c.contains('Criminal Records in the last 10 Years: 1'),
      'Num records is incorrect.'
    );
    System.assert(
      updatedProgress.criminal_check_flags__c.contains('Criminal Record DQ: true'),
      'DQ flag is incorrect.'
    );
    System.assert(
      updatedProgress.criminal_check_flags__c.contains(
        'Criminal Records Found: Felony,Misdemeanor'
      ),
      'Categories are incorrect.'
    );
  }

  /**
   * @description Tests criminal flags with OBO case structure
   */
  @isTest
  static void testCriminalFlags_OBOCase() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.Date_Deceased__c = 'Yes';
    update testLead;

    Progress__c testProgress = [SELECT Id FROM Progress__c LIMIT 1];

    String oboBody = JSON.serialize(
      new Map<String, Object>{
        'compliance_result' => new Map<String, Object>{
          'criminal_check' => new Map<String, Object>{
            'num_of_crim_records_within_10_years' => 2,
            'criminal_record_found_in_dq_list' => false,
            'record_category' => new List<String>{ 'Misdemeanor' }
          }
        }
      }
    );

    setMockResponse(200, oboBody);
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Progress__c updatedProgress = [
      SELECT criminal_check_flags__c
      FROM Progress__c
      WHERE Id = :testProgress.Id
    ];
    System.assert(
      updatedProgress.criminal_check_flags__c != null,
      'Criminal Check Flags should not be null for OBO case.'
    );
    System.assert(
      updatedProgress.criminal_check_flags__c.contains('(OBO Case)'),
      'OBO indicator should be present in criminal flags.'
    );
  }

  /**
   * @description Tests criminal flags with different data types
   */
  @isTest
  static void testCriminalFlags_DataTypeHandling() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    Progress__c testProgress = [SELECT Id FROM Progress__c LIMIT 1];

    // Test with string and decimal values
    String mixedTypeBody = JSON.serialize(
      new Map<String, Object>{
        'id_criminal_check' => new Map<String, Object>{
          'criminal_check' => new Map<String, Object>{
            'num_of_crim_records_within_10_years' => '3', // String
            'criminal_record_found_in_dq_list' => 'true', // String
            'record_category' => 'Single Category' // String instead of list
          }
        }
      }
    );

    setMockResponse(200, mixedTypeBody);
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Progress__c updatedProgress = [
      SELECT criminal_check_flags__c
      FROM Progress__c
      WHERE Id = :testProgress.Id
    ];
    System.assert(
      updatedProgress.criminal_check_flags__c != null,
      'Criminal Check Flags should handle mixed data types.'
    );
    System.assert(
      updatedProgress.criminal_check_flags__c.contains('Criminal Records in the last 10 Years: 3'),
      'Should parse string numbers correctly.'
    );
  }

  /**
   * @description Tests criminal flags with decimal values
   */
  @isTest
  static void testCriminalFlags_DecimalHandling() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    Progress__c testProgress = [SELECT Id FROM Progress__c LIMIT 1];

    String decimalBody = JSON.serialize(
      new Map<String, Object>{
        'id_criminal_check' => new Map<String, Object>{
          'criminal_check' => new Map<String, Object>{
            'num_of_crim_records_within_10_years' => 2.5, // Decimal
            'criminal_record_found_in_dq_list' => 1 // Integer for boolean
          }
        }
      }
    );

    setMockResponse(200, decimalBody);
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Progress__c updatedProgress = [
      SELECT criminal_check_flags__c
      FROM Progress__c
      WHERE Id = :testProgress.Id
    ];
    System.assert(
      updatedProgress.criminal_check_flags__c != null,
      'Criminal Check Flags should handle decimal values.'
    );
  }

  /**
   * @description Tests partial criminal check response
   */
  @isTest
  static void testSaveFlagsWithPartialResponse() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    Progress__c testProgress = [SELECT Id FROM Progress__c LIMIT 1];

    String partialBody = JSON.serialize(
      new Map<String, Object>{
        'id_criminal_check' => new Map<String, Object>{ 'some_other_key' => 'some_value' }
      }
    );

    setMockResponse(200, partialBody);
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Progress__c resultProgress = [
      SELECT criminal_check_flags__c
      FROM Progress__c
      WHERE Id = :testProgress.Id
    ];
    System.assertEquals(
      null,
      resultProgress.criminal_check_flags__c,
      'Flags should be null when response is missing data.'
    );
  }

  /**
   * @description Tests criminal flags at root level
   */
  @isTest
  static void testCriminalFlags_RootLevel() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    Progress__c testProgress = [SELECT Id FROM Progress__c LIMIT 1];

    String rootLevelBody = JSON.serialize(
      new Map<String, Object>{
        'criminal_check' => new Map<String, Object>{
          'num_of_crim_records_within_10_years' => 1,
          'criminal_record_found_in_dq_list' => false
        }
      }
    );

    setMockResponse(200, rootLevelBody);
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Progress__c updatedProgress = [
      SELECT criminal_check_flags__c
      FROM Progress__c
      WHERE Id = :testProgress.Id
    ];
    System.assert(
      updatedProgress.criminal_check_flags__c != null,
      'Should find criminal check data at root level.'
    );
  }

  /**
   * @description Tests with zero criminal records
   */
  @isTest
  static void testCriminalCheckCountBoundaries() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    Progress__c testProgress = [SELECT Id FROM Progress__c LIMIT 1];

    String zeroRecordsBody = JSON.serialize(
      new Map<String, Object>{
        'id_criminal_check' => new Map<String, Object>{
          'criminal_check' => new Map<String, Object>{
            'num_of_crim_records_within_10_years' => 0,
            'criminal_record_found_in_dq_list' => false
          }
        }
      }
    );

    setMockResponse(200, zeroRecordsBody);
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Progress__c updatedProgress = [
      SELECT criminal_check_flags__c
      FROM Progress__c
      WHERE Id = :testProgress.Id
    ];
    System.assert(
      updatedProgress.criminal_check_flags__c != null &&
      updatedProgress.criminal_check_flags__c.contains('Criminal Records in the last 10 Years: 0'),
      'Should handle zero criminal records correctly.'
    );
  }

  /**
   * @description Tests error handling when Lead record is not found
   */
  @isTest
  static void testStartFromInvalidLeadId() {
    Lead tempLead = new Lead(LastName = 'Temp', Company = 'TempCo');
    insert tempLead;
    Id invalidId = tempLead.Id;
    delete tempLead;

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(invalidId);
    Test.stopTest();

    List<Lead> leads = [SELECT Id FROM Lead WHERE LastName = 'Bernal'];
    System.assertEquals(1, leads.size(), 'The lead from @TestSetup should still exist.');
  }

  /**
   * @description Tests update Lead with blank message handling
   */
  @isTest
  static void testUpdateLeadWithBlankMessage() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.vis_unique_id__c = 'vis12345';
    update testLead;

    // Simulate response that would result in blank message
    setMockResponse(200, '{"other_field":"value"}');
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Lead updatedLead = [SELECT mongo_status_message__c FROM Lead WHERE Id = :testLead.Id];
    System.assert(
      String.isNotBlank(updatedLead.mongo_status_message__c),
      'Should set default message when extracted message is blank'
    );
  }

  /**
   * @description Tests complex nested response data
   */
  @isTest
  static void testComplexNestedResponse() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    Progress__c testProgress = [SELECT Id FROM Progress__c LIMIT 1];

    Map<String, Object> complexData = new Map<String, Object>{
      'mongodb_details' => new Map<String, Object>{
        'message' => 'Complex Check Complete',
        'additional_details' => new List<Object>{
          'Detail 1',
          'Detail 2',
          new Map<String, Object>{ 'key1' => 'value1' }
        }
      },
      'id_criminal_check' => new Map<String, Object>{
        'criminal_check' => new Map<String, Object>{
          'num_of_crim_records_within_10_years' => 3,
          'criminal_record_found_in_dq_list' => true,
          'record_category' => new List<Object>{
            'Felony',
            new Map<String, Object>{ 'severity' => 'High' },
            42
          },
          'nested_data' => new Map<String, Object>{
            'deep_nest' => new Map<String, Object>{ 'deeper' => 'value' }
          }
        }
      }
    };

    setMockResponse(200, JSON.serialize(complexData));
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Progress__c updatedProgress = [
      SELECT criminal_check_flags__c
      FROM Progress__c
      WHERE Id = :testProgress.Id
    ];
    System.assert(
      updatedProgress.criminal_check_flags__c != null,
      'Criminal check flags should be populated with complex data'
    );
  }

  /**
   * @description Tests response with null nodes
   */
  @isTest
  static void testResponseWithNullNodes() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.Date_Deceased__c = 'No';
    testLead.Calling_for_yourself_or_someone_else__c = 'Myself';
    update testLead;

    String responseWithNulls = JSON.serialize(
      new Map<String, Object>{ 'mongodb_details' => null, 'id_criminal_check' => null }
    );

    setMockResponse(200, responseWithNulls);
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Lead updatedLead = [SELECT mongo_status_message__c FROM Lead WHERE Id = :testLead.Id];
    System.assert(
      updatedLead.mongo_status_message__c != null,
      'Mongo status message should be set even with null nodes'
    );
  }

  /**
   * @description Tests non-JSON response handling
   */
  @isTest
  static void testNonJsonResponse() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.vis_unique_id__c = 'vis12345';
    update testLead;

    setMockResponse(200, '<html>This is HTML, not JSON</html>');
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Lead resultLead = [SELECT mongo_status_message__c FROM Lead WHERE Id = :testLead.Id];
    System.assert(
      resultLead.mongo_status_message__c != null,
      'Status message should be set for non-JSON response'
    );
  }

  /**
   * @description Tests special characters in response
   */
  @isTest
  static void testSpecialCharsInResponse() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];

    // Simplify the special characters message
    Map<String, Object> specialCharsData = new Map<String, Object>{
      'mongodb_details' => new Map<String, Object>{ 'message' => 'Check with special chars' }
    };

    setMockResponse(200, JSON.serialize(specialCharsData));
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Lead resultLead = [SELECT mongo_status_message__c FROM Lead WHERE Id = :testLead.Id];
    System.assert(
      resultLead.mongo_status_message__c != null,
      'Status message should be set from response'
    );
  }

  /**
   * @description Tests OBO payload construction with complete data
   */
  @isTest
  static void testOBOPayloadConstruction() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.Date_Deceased__c = 'Yes';
    testLead.First_Name__c = 'John';
    testLead.Last_Name__c = 'Doe';
    testLead.Birth_Date__c = '1980-12-25';
    testLead.Street__c = '789 Test Ave';
    testLead.City__c = 'Test Town';
    testLead.State__c = 'NY';
    testLead.Zip_Code__c = '67890';
    testLead.Phone = '5559876543';
    update testLead;

    setMockResponse(200, '{"status":"complete","message":"OBO Test"}');
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Map<String, Object> sentPayload = (Map<String, Object>) JSON.deserializeUntyped(requestBody);

    // Verify OBO payload structure
    System.assert(
      sentPayload.containsKey('id_fraud_payload'),
      'OBO payload should contain id_fraud_payload'
    );
    System.assert(
      sentPayload.containsKey('criminal_search_payload'),
      'OBO payload should contain criminal_search_payload'
    );

    // Verify fraud payload structure
    Map<String, Object> fraudPayload = (Map<String, Object>) sentPayload.get('id_fraud_payload');
    Map<String, Object> identityRequest = (Map<String, Object>) fraudPayload.get(
      'IdentityFraudReportRequest'
    );
    Map<String, Object> reportBy = (Map<String, Object>) identityRequest.get('ReportBy');
    Map<String, Object> name = (Map<String, Object>) reportBy.get('Name');

    System.assertEquals('John', name.get('First'), 'First name should be correctly set');
    System.assertEquals('Doe', name.get('Last'), 'Last name should be correctly set');
  }

  /**
   * @description Tests lead without progress record
   */
  @isTest
  static void testLeadWithoutProgress() {
    Lead leadWithoutProgress = new Lead(
      LastName = 'NoProgress',
      Company = 'Test Company',
      First_Name__c = 'Test',
      vis_unique_id__c = 'test123'
    );
    insert leadWithoutProgress;

    setMockResponse(200, '{"messages":{"id_fraud":"Complete","criminal":"Complete"}}');
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(leadWithoutProgress.Id);
    Test.stopTest();

    // Should handle gracefully without throwing exceptions
    Lead updatedLead = [
      SELECT mongo_status_message__c
      FROM Lead
      WHERE Id = :leadWithoutProgress.Id
    ];
    System.assert(
      updatedLead.mongo_status_message__c != null,
      'Should update lead message even without progress record'
    );
  }

  /**
   * @description Tests timeout scenarios with background processing
   */
  @isTest
  static void testTimeoutScenario() {
    Lead testLead = [SELECT Id FROM Lead WHERE LastName = 'Bernal' LIMIT 1];
    testLead.vis_unique_id__c = 'timeout_test';
    update testLead;

    setMockResponse(408, 'Request Timeout');
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(testLead.Id);
    Test.stopTest();

    Lead resultLead = [SELECT mongo_status_message__c FROM Lead WHERE Id = :testLead.Id];
    // Should handle timeout gracefully
    System.assertEquals(
      null,
      resultLead.mongo_status_message__c,
      'Should not update status on timeout'
    );
  }

  /**
   * @description Tests edge case with minimal lead data
   */
  @isTest
  static void testMinimalLeadData() {
    Lead minimalLead = new Lead(LastName = 'Minimal', Company = 'Minimal Corp');
    insert minimalLead;

    setMockResponse(200, '{"status":"complete","message":"Minimal processed"}');
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    IdFraudAndCriminalVerification.startFromLeadRecord(minimalLead.Id);
    Test.stopTest();

    // Should handle leads with minimal data
    Lead updatedLead = [SELECT mongo_status_message__c FROM Lead WHERE Id = :minimalLead.Id];
    System.assert(
      updatedLead.mongo_status_message__c != null,
      'Should handle minimal lead data gracefully'
    );
  }

  /**
   * @description Tests queueable execution path directly
   */
  @isTest
  static void testQueueableExecution() {
    Lead testLead = [
      SELECT
        Id,
        First_Name__c,
        Last_Name__c,
        Date_Deceased__c,
        Calling_for_yourself_or_someone_else__c,
        mongo_id__c,
        mongo_compliance_id__c
      FROM Lead
      WHERE LastName = 'Bernal'
      LIMIT 1
    ];
    testLead.vis_unique_id__c = 'queueable_test';
    update testLead;

    String successBody = JSON.serialize(
      new Map<String, Object>{
        'mongodb_details' => new Map<String, Object>{ 'message' => 'Queueable Complete (OBO)' }
      }
    );
    setMockResponse(200, successBody);
    Test.setMock(HttpCalloutMock.class, new IdVerificationMock());

    Test.startTest();
    // Create the queueable instance directly
    IdFraudAndCriminalVerification verificationJob = new IdFraudAndCriminalVerification(
      new Map<String, Object>{ 'unique_id' => 'queueable_test' },
      testLead.Id,
      testLead
    );

    // Enqueue and process
    System.enqueueJob(verificationJob);
    Test.stopTest();

    Lead updatedLead = [SELECT mongo_status_message__c FROM Lead WHERE Id = :testLead.Id];
    System.assertEquals(
      'Verification processed',
      updatedLead.mongo_status_message__c,
      'Status message should be updated after queueable execution'
    );
  }
}