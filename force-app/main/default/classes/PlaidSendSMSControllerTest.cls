@isTest
private class PlaidSendSMSControllerTest {
  private class MockHttpResponseGenerator implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
      System.assertEquals('https://api.messagemedia.com/v1/messages', req.getEndpoint());
      System.assertEquals('POST', req.getMethod());

      HttpResponse res = new HttpResponse();
      res.setHeader('Content-Type', 'application/json');
      res.setBody('{"message":"Accepted"}');
      res.setStatusCode(202);
      return res;
    }
  }

  @isTest
  static void testSendPlaidLink() {
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

    String testPlaidURL = 'https://plaid.com/test-link';
    String testPhoneNumber = '123-456-7890';
    String name = 'John Doe';

    Test.startTest();
    String result = PlaidSendSMSController.sendPlaidLink(testPlaidURL, testPhoneNumber, name);
    Test.stopTest();

    System.assert(
      result.contains('Plaid Link sent successfully'),
      'Expected success message but got: ' + result
    );
  }

  private class MockHttpFailureResponse implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
      HttpResponse res = new HttpResponse();
      res.setHeader('Content-Type', 'application/json');
      res.setBody('{"error":"Failed to send message"}');
      res.setStatusCode(400);
      return res;
    }
  }

  @isTest
  static void testSendPlaidLinkFailure() {
    Test.setMock(HttpCalloutMock.class, new MockHttpFailureResponse());

    String testPlaidURL = 'https://plaid.com/test-link';
    String testPhoneNumber = '123-456-7890';
    String name = 'John Doe';

    Test.startTest();
    String result = PlaidSendSMSController.sendPlaidLink(testPlaidURL, testPhoneNumber, name);
    Test.stopTest();

    System.assert(
      result.contains('Failed to send Plaid Link'),
      'Expected failure message but got: ' + result
    );
  }
}