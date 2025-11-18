@IsTest
private class LaunchThatTalcumTest {
  @TestSetup
  static void setupTestData() {
    Client__c client = new Client__c(
      Name = 'Test Client',
      Phone__c = '5551234567',
      Email__c = 'test@example.com',
      Birth_Date__c = '1980-01-01',
      Street__c = '123 Test St',
      City__c = 'Test City',
      State__c = 'CA',
      Zip_Code__c = '12345',
      Gender__c = 'Male',
      Diagnosis__c = 'Mesothelioma',
      Product_Type__c = 'Johnson and Johnson',
      Date_Diagnosed_Injury_Date__c = '2020-01-01',
      Name_of_Medical_Provider_Doctor__c = 'Dr. Test'
    );
    insert client;
  }

  @IsTest
  static void testSuccessfulCallout() {
    Client__c client = [SELECT Id FROM Client__c LIMIT 1];
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseSuccess());

    Test.startTest();
    LaunchThatTalcum.campaignLTTalcum(new List<Id>{ client.Id });
    Test.stopTest();

    Api_Log__c log = [SELECT Response_Code__c FROM Api_Log__c LIMIT 1];
    System.assertEquals('200', log.Response_Code__c, 'Should log a 200');

    Client__c updated = [SELECT Salesforce_Response__c FROM Client__c WHERE Id = :client.Id];
    System.assertEquals(
      'test-response-id-123',
      updated.Salesforce_Response__c,
      'Salesforce_Response__c should match the mock ID'
    );
  }

  @IsTest
  static void testErrorHandling() {
    Client__c client = [SELECT Id FROM Client__c LIMIT 1];
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseError());

    Test.startTest();
    LaunchThatTalcum.campaignLTTalcum(new List<Id>{ client.Id });
    Test.stopTest();

    Api_Log__c log = [SELECT Response_Code__c FROM Api_Log__c LIMIT 1];
    System.assertEquals('400', log.Response_Code__c, 'Should log a 400');

    Client__c updated = [SELECT Salesforce_Response__c FROM Client__c WHERE Id = :client.Id];
    System.assertEquals(
      null,
      updated.Salesforce_Response__c,
      'Salesforce_Response__c should remain null on error'
    );
  }

  @IsTest
  static void testExceptionHandling() {
    Client__c client = [SELECT Id FROM Client__c LIMIT 1];
    Test.setMock(HttpCalloutMock.class, new ThrowingCalloutMock());

    Test.startTest();
    LaunchThatTalcum.campaignLTTalcum(new List<Id>{ client.Id });
    Test.stopTest();

    Integer count500 = [SELECT COUNT() FROM Api_Log__c WHERE Response_Code__c = '500'];
    System.assertEquals(1, count500, 'Should log a 500 on exception');
  }

  @IsTest
  static void testEmptyClientList() {
    Test.startTest();
    LaunchThatTalcum.campaignLTTalcum(new List<Id>());
    Test.stopTest();

    Integer logCount = [SELECT COUNT() FROM Api_Log__c];
    System.assertEquals(0, logCount, 'No logs when client list is empty');
  }

  // Mock HTTP callout implementations
  private class MockHttpResponseSuccess implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
      HttpResponse res = new HttpResponse();
      res.setStatusCode(200);
      res.setBody('{"status":"success","id":"test-response-id-123"}');
      return res;
    }
  }

  private class MockHttpResponseError implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
      HttpResponse res = new HttpResponse();
      res.setStatusCode(400);
      res.setBody('{"status":"error","message":"Invalid data"}');
      return res;
    }
  }

  private class ThrowingCalloutMock implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
      throw new CalloutException('Simulated callout exception');
    }
  }
}