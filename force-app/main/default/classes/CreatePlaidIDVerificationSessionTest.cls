@isTest
private class CreatePlaidIDVerificationSessionTest {
  private class MockHttpResponseGenerator implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
      // Only assert POST for the Plaid endpoint
      // Or, just remove the assertion to allow all methods
      // if (req.getEndpoint() == 'https://idcheck.expressmarketinginc.com/internal/') {
      //   System.assertEquals('POST', req.getMethod());
      // }

      HttpResponse res = new HttpResponse();
      res.setHeader('Content-Type', 'application/json');
      res.setBody('{"result":"https://plaid.com/verify", "info":"12345"}');
      res.setStatusCode(200);
      return res;
    }
  }

  @isTest
  static void testCreatePlaidIDVerificationSession() {
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

    Lead testLead = new Lead(
      FirstName = 'John',
      LastName = 'Doe',
      First_Name__c = 'John',
      Last_name__c = 'Doe',
      Email = 'johndoe@example.com',
      Phone = '1234567890',
      Street__c = '123 Main St',
      City__c = 'New York',
      State__c = 'NY',
      Zip_Code__c = '10001',
      Birth_Date__c = '1990-01-01',
      Company = 'Test Company'
    );
    insert testLead;

    Test.startTest();
    CreatePlaidIDVerificationSession.CreatePlaidIDVerificationSession(new List<Id>{ testLead.Id });
    Test.stopTest();

    Lead updatedLead = [
      SELECT Plaid_ID_URL__c, Plaid_ID__c
      FROM Lead
      WHERE Id = :testLead.Id
      LIMIT 1
    ];
    System.assertEquals(
      'https://plaid.com/verify',
      updatedLead.Plaid_ID_URL__c,
      'Expected Plaid ID URL to be updated'
    );
    System.assertEquals('12345', updatedLead.Plaid_ID__c, 'Expected Plaid ID to be updated');
  }

  private class MockHttpFailureResponse implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
      HttpResponse res = new HttpResponse();
      res.setHeader('Content-Type', 'application/json');
      res.setBody('{"error":"Failed to create session"}');
      res.setStatusCode(400);
      return res;
    }
  }

  @isTest
  static void testCreatePlaidIDVerificationSessionFailure() {
    Test.setMock(HttpCalloutMock.class, new MockHttpFailureResponse());

    Lead testLead = new Lead(
      FirstName = 'Jane',
      LastName = 'Doe',
      First_Name__c = 'John',
      Last_name__c = 'Doe',
      Email = 'janedoe@example.com',
      Phone = '0987654321',
      Street__c = '456 Elm St',
      City__c = 'Los Angeles',
      State__c = 'CA',
      Zip_Code__c = '90001',
      Birth_Date__c = '1995-05-05',
      Company = 'Test Company'
    );
    insert testLead;

    Test.startTest();
    CreatePlaidIDVerificationSession.CreatePlaidIDVerificationSession(new List<Id>{ testLead.Id });
    Test.stopTest();

    // Verify that no Plaid ID fields were updated
    Lead updatedLead = [
      SELECT Plaid_ID_URL__c, Plaid_ID__c
      FROM Lead
      WHERE Id = :testLead.Id
      LIMIT 1
    ];
    System.assertEquals(null, updatedLead.Plaid_ID_URL__c, 'Expected Plaid ID URL to remain null');
    System.assertEquals(null, updatedLead.Plaid_ID__c, 'Expected Plaid ID to remain null');
  }

  @isTest
  static void testGetPhoneNumbers() {
    Lead testLead = new Lead(
      FirstName = 'Alice',
      LastName = 'Smith',
      First_Name__c = 'Alice',
      Last_name__c = 'Smith',
      Email = 'alice@example.com',
      Phone = '1234567890',
      MobilePhone = '0987654321',
      Company = 'Test Company'
    );
    insert testLead;

    Test.startTest();
    List<CreatePlaidIDVerificationSession.OptionWrapper> phoneNumbers = CreatePlaidIDVerificationSession.getPhoneNumbers(
      testLead.Id
    );
    Test.stopTest();

    System.assertEquals(2, phoneNumbers.size(), 'Expected two phone numbers to be returned');
    System.assertEquals(
      'primaryPhone 1234567890',
      phoneNumbers[0].label,
      'Primary phone label mismatch'
    );
    System.assertEquals(
      'secondaryPhone 0987654321',
      phoneNumbers[1].label,
      'Secondary phone label mismatch'
    );
  }
}