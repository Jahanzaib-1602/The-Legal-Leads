@isTest
public class TLLPrePingCheckerTest {
  @TestSetup
  static void makeData() {
    Lead newLead = new Lead();
    newLead.FirstName = 'Test';
    newLead.LastName = 'Lead';
    newLead.Phone = '+11234567890';
    newLead.SMS_Opt_In__c = '';
    newLead.Campaign_Type__c = 'AFFF';
    newLead.Company = 'Test Company';
    newLead.Plaid_ID__c = 'idv_123xcv4569';
    insert newLead;

    Client__c clientRecord = new Client__c();
    clientRecord.Last_Name__c = 'Test1';
    clientRecord.First_Name__c = 'Duplicate';
    clientRecord.Email__c = 'testclass@gmail.com';
    clientRecord.Phone__c = '+17778884521';
    clientRecord.Campaign_Type__c = 'AFFF';
    clientRecord.SMS_Opt_In__c = '';
    insert clientRecord;
  }

  @isTest
  static void testPrePingChecker_PhoneExists() {
    // Mock the HTTP callout for both external and internal DNC services
    Test.setMock(HttpCalloutMock.class, new DNCCheckMock(true, '1234567890', 'P', null));

    // Set up the RestContext for the test
    RestContext.request = new RestRequest();
    RestContext.response = new RestResponse();

    // Ensure the token label is not null
    String token = Label.TLL_Pre_Ping_Token;
    System.assertNotEquals(null, token, 'Token label should not be null');

    RestContext.request.headers.put('token', token);

    // Construct valid JSON request body
    RestContext.request.requestBody = Blob.valueOf('{"phone_number": "+1234567890"}');

    Test.startTest();
    String result = TLLPrePingChecker.PrePingChecker();
    Test.stopTest();

    // Ensure that the phone exists after passing both DNC checks
    System.assertEquals('requested phone number exists', result);
  }

  @isTest
  static void testPrePingChecker_PhoneDoesNotExist() {
    // Mock the HTTP callout
    Test.setMock(HttpCalloutMock.class, new DNCCheckMock(true, '3105551234', 'P', null));

    // Set up the RestContext for the test
    RestContext.request = new RestRequest();
    RestContext.response = new RestResponse();
    RestContext.request.headers.put('token', Label.TLL_Pre_Ping_Token);

    // Construct valid JSON request body
    RestContext.request.requestBody = Blob.valueOf('{"phone_number": "+13105551234"}');

    Test.startTest();
    String result = TLLPrePingChecker.PrePingChecker();
    Test.stopTest();

    System.assertEquals('does not exist', result);
  }

  @isTest
  static void testPrePingChecker_DNCDidNotPass() {
    // Mock the HTTP callout where DNC fails
    Test.setMock(HttpCalloutMock.class, new DNCCheckMock(true, '1234567890', 'D', 'Litigator'));

    RestContext.request = new RestRequest();
    RestContext.response = new RestResponse();
    RestContext.request.headers.put('token', Label.TLL_Pre_Ping_Token);
    RestContext.request.requestBody = Blob.valueOf('{"phone_number":"+1234567890"}');

    Test.startTest();
    String result = TLLPrePingChecker.PrePingChecker();
    Test.stopTest();

    System.assertEquals('did not pass DNC check with code D Litigator', result);
  }

  @isTest
  static void testPrePingChecker_UnauthorizedRequest() {
    RestContext.request = new RestRequest();
    RestContext.response = new RestResponse();
    RestContext.request.requestBody = Blob.valueOf('{"phone_number":"+1234567890"}');

    Test.startTest();
    String result = TLLPrePingChecker.PrePingChecker();
    Test.stopTest();

    System.assertEquals('Unauthorized Request', result);
  }

  @isTest
  static void testPrePingChecker_PlaidPhoneMismatch() {
    // Mock the HTTP callout for Plaid Phone Number check
    Test.setMock(HttpCalloutMock.class, new PlaidPhoneCheckMock(false, true));

    RestContext.request = new RestRequest();
    RestContext.response = new RestResponse();
    RestContext.request.headers.put('token', Label.TLL_Pre_Ping_Token);
    RestContext.request.requestBody = Blob.valueOf(
      '{"phone_number":"+1234567890", "plaid_ID":"idv_123xcv4569"}'
    );

    Test.startTest();
    String result = TLLPrePingChecker.PrePingChecker();
    Test.stopTest();

    System.assertEquals('Plaid Profile Phone and Vendor Submitted Phone do not match', result);
  }

  @isTest
  static void testPrePingChecker_PlaidStatusFailed() {
    // Mock the HTTP callout with a failed Plaid status response
    Test.setMock(HttpCalloutMock.class, new PlaidStatusCheckMock(false));

    RestContext.request = new RestRequest();
    RestContext.response = new RestResponse();
    RestContext.request.headers.put('token', Label.TLL_Pre_Ping_Token);
    RestContext.request.requestBody = Blob.valueOf(
      '{"phone_number":"+1234567890", "plaid_ID":"idv_123xcv4569"}'
    );

    Test.startTest();
    String result = TLLPrePingChecker.PrePingChecker();
    Test.stopTest();

    System.assertEquals('Plaid Verification Status is not a Success or still Active, Lead will not Post.', result);
  }

  private class PlaidPhoneCheckMock implements HttpCalloutMock {
    private Boolean phoneMatch;
    private Boolean plaidCheck;

    public PlaidPhoneCheckMock(Boolean phoneMatch, Boolean plaidCheck) {
      this.phoneMatch = phoneMatch;
      this.plaidCheck = plaidCheck;
    }

    public HTTPResponse respond(HTTPRequest req) {
      HttpResponse res = new HttpResponse();
      res.setHeader('Content-Type', 'application/json');
      res.setStatusCode(200);

      if (plaidCheck) {
        if (phoneMatch) {
          res.setBody(
            '{"unixtime": 1740510726, "error": false, "message": "Match", "info": {"submitted": "3237439659", "plaid_value": "3237439659"}, "result": true}'
          );
        } else {
          res.setBody(
            '{"unixtime": 1740510726, "error": true, "message": "No Match", "info": {"submitted": "3237439659", "plaid_value": "3237439655"}, "result": false}'
          );
        }
      } else {
        res.setStatusCode(401);
        res.setBody('Unauthorized');
      }

      return res;
    }
  }

  private class PlaidStatusCheckMock implements HttpCalloutMock {
    private Boolean statusPassed;

    public PlaidStatusCheckMock(Boolean statusPassed) {
      this.statusPassed = statusPassed;
    }

    public HTTPResponse respond(HTTPRequest req) {
      HttpResponse res = new HttpResponse();
      res.setHeader('Content-Type', 'application/json');
      res.setStatusCode(200);

      // Handle different request endpoints
      if (req.getEndpoint().contains('/phone_verify/')) {
        // For the first Plaid phone check endpoint
        res.setBody(
          '{"unixtime": 1740510726, "error": false, "message": "Match", "info": {"submitted": "1234567890", "plaid_value": "1234567890"}, "result": true}'
        );
      } else if (req.getEndpoint().contains('/status/')) {
        // For the Plaid status check endpoint
        if (statusPassed) {
          res.setBody('{"unixtime": 1740510726, "status": "completed", "result": true}');
        } else {
          res.setBody('{"unixtime": 1740510726, "status": "failed", "result": false}');
        }
      } else if (req.getEndpoint().contains('dncscrub.com')) {
        // External DNC check expects comma-separated string
        res.setHeader('Content-Type', 'text/plain');
        res.setBody('OK,P,1234567890,');
      } else if (req.getEndpoint().contains('checkDNC')) {
        // Internal DNC check expects JSON
        res.setBody('{"DNC": false, "status": "OK"}');
      } else if (req.getEndpoint().contains('blacklistalliance.net')) {
        // Blacklist Alliance check expects JSON
        res.setBody('{"message": "Not Blacklisted", "code": "OK"}');
      } else {
        // Default response as JSON
        res.setBody('{}');
      }

      return res;
    }
  }
}