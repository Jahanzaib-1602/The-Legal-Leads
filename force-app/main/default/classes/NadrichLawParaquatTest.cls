@isTest
private class NadrichLawParaquatTest {
  @TestSetup
  static void makeData() {
    Client__c testClient = new Client__c(
      Name = 'Test Client',
      Phone__c = '1234567890',
      Email__c = 'test@email.com',
      Gender__c = 'Male',
      Birth_Date__c = '01/15/1980',
      Diagnosis__c = 'Parkinson\'s Disease',
      Date_Diagnosed_Injury_Date__c = '06/10/2020',
      Product_Type__c = 'Paraquat',
      State_Injured__c = 'CA',
      Emergency_contact_name__c = 'Emergency Contact',
      Emergency_contact_phone__c = '9876543210',
      Notes__c = 'Test notes for client'
    );
    insert testClient;
  }

  @isTest
  static void testClientSubmission() {
    // Create mock response
    HttpCalloutMock mock = new HttpCalloutMockImpl();
    Test.setMock(HttpCalloutMock.class, mock);

    // Get test client
    Client__c client = [SELECT Id FROM Client__c WHERE Name = 'Test Client' LIMIT 1];

    Test.startTest();
    NadrichLawParaquat.campaignNLCParaquat(new List<Id>{ client.Id });
    Test.stopTest();

    // Verify results
    client = [SELECT Salesforce_Response__c FROM Client__c WHERE Id = :client.Id];
    System.assertNotEquals(null, client.Salesforce_Response__c, 'Response ID should be populated');
  }

  @isTest
  static void testFailedSubmission() {
    // Create mock response for failure
    HttpCalloutMock mock = new FailedHttpCalloutMockImpl();
    Test.setMock(HttpCalloutMock.class, mock);

    // Get test client
    Client__c client = [SELECT Id FROM Client__c WHERE Name = 'Test Client' LIMIT 1];

    Test.startTest();
    String result = NadrichLawParaquat.campaignNLCParaquatProcess(client.Id);
    Test.stopTest();

    // Verify results
    System.assert(result.startsWith('Failed:'), 'Result should indicate a failure');

    // Verify API Log was created - don't filter by Response_Body__c
    List<Api_Log__c> logs = [
      SELECT Id, Response_Body__c, Response_Code__c
      FROM Api_Log__c
      WHERE Response_Code__c = '400'
    ];
    System.assertEquals(1, logs.size(), 'API log should be created for failed submission');
    System.assert(
      logs[0].Response_Body__c.contains('Invalid request'),
      'Response body should contain the error message'
    );
  }

  @isTest
  static void testExceptionHandling() {
    // Create mock that throws an exception
    HttpCalloutMock mock = new ExceptionHttpCalloutMockImpl();
    Test.setMock(HttpCalloutMock.class, mock);

    // Get test client
    Client__c client = [SELECT Id FROM Client__c WHERE Name = 'Test Client' LIMIT 1];

    Test.startTest();
    String result = NadrichLawParaquat.campaignNLCParaquatProcess(client.Id);
    Test.stopTest();

    // Verify results
    System.assert(result.startsWith('Error:'), 'Result should indicate an error');

    // Verify API Log was created - don't filter by Response_Body__c
    List<Api_Log__c> logs = [
      SELECT Id, Response_Body__c, Response_Code__c
      FROM Api_Log__c
      WHERE Response_Code__c = '500'
    ];
    System.assertEquals(1, logs.size(), 'API log should be created for exception');
    System.assert(
      logs[0].Response_Body__c.contains('Exception'),
      'Response body should indicate an exception occurred'
    );
  }

  // Mock implementation for failed response
  private class FailedHttpCalloutMockImpl implements HttpCalloutMock {
    public HttpResponse respond(HttpRequest req) {
      HttpResponse res = new HttpResponse();
      res.setStatusCode(400);
      res.setBody('{"success":false,"message":"Invalid request: Missing required fields"}');
      return res;
    }
  }

  // Mock implementation that throws exception
  private class ExceptionHttpCalloutMockImpl implements HttpCalloutMock {
    public HttpResponse respond(HttpRequest req) {
      throw new CalloutException('Simulated callout exception');
    }
  }

  // Mock implementation class
  private class HttpCalloutMockImpl implements HttpCalloutMock {
    public HttpResponse respond(HttpRequest req) {
      HttpResponse res = new HttpResponse();
      res.setStatusCode(200);
      res.setBody('{"success":true,"opportunityId":11024}');
      return res;
    }
  }
}