@isTest
public class PlaidCheckThisLeadEmailNotificationTest {
  private class MockHttpResponseGenerator implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
      // Assert the endpoint and method
      System.assertEquals(
        'https://idcheck.expressmarketinginc.com/status/?ID=idv_123456789',
        req.getEndpoint()
      );
      System.assertEquals('GET', req.getMethod());

      // Create a mock HTTP response
      HttpResponse res = new HttpResponse();
      res.setHeader('Content-Type', 'application/json');
      res.setBody(
        '{"result": {"kyc_check": {"address": {"type": "commercial", "po_box": "yes"}}}}'
      );
      res.setStatusCode(200);
      return res;
    }
  }

  @TestSetup
  private static void makeData() {
    Account testVendor = new Account();
    testVendor.Name = 'Test Firm';

    insert testVendor;

    Lead testLead = new Lead();
    testLead.FirstName = 'John';
    testLead.LastName = 'Doe';
    testLead.Plaid_ID__c = 'idv_123456789';
    testLead.Vendor__c = testVendor.Id;
    testLead.ID_verification_status__c = 'success';
    testLead.Plaid_Address_Type_Email_Sent__c = false;
    testLead.Company = 'PLM';

    insert testLead;
  }

  @isTest
  static void testQueueableExecution_Success() {
    // Arrange
    Lead testLead = [SELECT Id FROM Lead LIMIT 1];

    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

    Test.startTest();

    // Act
    PlaidCheckThisLeadEmailNotification queueableJob = new PlaidCheckThisLeadEmailNotification(
      testLead.Id
    );
    System.enqueueJob(queueableJob);

    Test.stopTest();

    // Assert
    Lead updatedLead = [SELECT Plaid_Address_Type_Email_Sent__c FROM Lead WHERE Id = :testLead.Id];
    System.assertEquals(
      true,
      updatedLead.Plaid_Address_Type_Email_Sent__c,
      'Email should have been sent.'
    );
  }

  @isTest
  static void testQueueableExecution_Failure() {
    // Arrange
    Lead testLead = [SELECT Id FROM Lead LIMIT 1];
    testLead.Plaid_ID__c = null; // Simulate missing Plaid ID
    update testLead;

    Test.startTest();

    // Act
    PlaidCheckThisLeadEmailNotification queueableJob = new PlaidCheckThisLeadEmailNotification(
      testLead.Id
    );
    System.enqueueJob(queueableJob);

    Test.stopTest();

    // Assert
    Lead updatedLead = [SELECT Plaid_Address_Type_Email_Sent__c FROM Lead WHERE Id = :testLead.Id];
    System.assertEquals(
      false,
      updatedLead.Plaid_Address_Type_Email_Sent__c,
      'Email should not have been sent.'
    );
  }
}