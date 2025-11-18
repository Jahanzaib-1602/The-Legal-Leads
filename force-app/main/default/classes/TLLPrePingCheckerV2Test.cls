/**
* @File Name : TLLPrePingCheckerV2Test.cls
* @Description : TLL Pre Ping checker V2 test class
* @Author : Shrey Patel
* @Last Modified By : Shrey Patel
* @Last Modified On : September 9, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 9, 2024 |   | Initial Version
**/
@IsTest
public class TLLPrePingCheckerV2Test {
	@IsTest
    static void testUnauthorizedRequest() {
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf('{"match_lead":{"phone_number":"1234567890"}}');
        req.addHeader('token', 'invalid_token');
        req.httpMethod = 'POST';
        RestContext.request = req;

        RestResponse res = new RestResponse();
        RestContext.response = res;

        Test.startTest();
        TLLPrePingCheckerV2.createLeadEvent();
        Test.stopTest();

        System.assertEquals(401, res.statusCode, 'Unauthorized request should return 401');
        String responseBody = res.responseBody.toString();
        System.assert(responseBody.contains('unauthorized request'), 'Response should indicate unauthorized request');
    }

    @IsTest
    static void testMissingMatchLead() {
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf('{}');
        req.addHeader('token', 'YXBpOlRMTEBjcmVhdGVsZWFkMTIz');
        req.httpMethod = 'POST';
        RestContext.request = req;

        RestResponse res = new RestResponse();
        RestContext.response = res;

        Test.startTest();
        TLLPrePingCheckerV2.createLeadEvent();
        Test.stopTest();

        System.assertEquals(400, res.statusCode, 'Missing match_lead should return 400');
        String responseBody = res.responseBody.toString();
        System.assert(responseBody.contains('No match_lead provided'), 'Response should indicate missing match_lead');
    }

    @IsTest
    static void testDuplicatePhoneNumber() {
        // Create test data
        Lead testLead = new Lead(FirstName = 'John', LastName = 'Doe', Phone = '1234567890', Company = 'TestCompany');
        insert testLead;

        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf('{"match_lead":{"phone_number":"1234567890"}}');
        req.addHeader('token', 'YXBpOlRMTEBjcmVhdGVsZWFkMTIz');
        req.httpMethod = 'POST';
        RestContext.request = req;

        RestResponse res = new RestResponse();
        RestContext.response = res;

        Test.startTest();
        TLLPrePingCheckerV2.createLeadEvent();
        Test.stopTest();

        System.assertEquals(200, res.statusCode, 'Duplicate phone number should return 200');
        String responseBody = res.responseBody.toString();
        System.assert(responseBody.contains('Lead Rejected'), 'Response should indicate lead rejected due to phone_number');
        System.assert(responseBody.contains('phone_number'), 'Response should include phone_number in matched fields');
    }

    @IsTest
    static void testDuplicateEmail() {
        // Create test data
        Lead testLead = new Lead(FirstName = 'Jane', LastName = 'Doe', Email = 'test@example.com', Company = 'TestCompany');
        insert testLead;

        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf('{"match_lead":{"email":"test@example.com"}}');
        req.addHeader('token', 'YXBpOlRMTEBjcmVhdGVsZWFkMTIz');
        req.httpMethod = 'POST';
        RestContext.request = req;

        RestResponse res = new RestResponse();
        RestContext.response = res;

        Test.startTest();
        TLLPrePingCheckerV2.createLeadEvent();
        Test.stopTest();

        System.assertEquals(200, res.statusCode, 'Duplicate email should return 200');
        String responseBody = res.responseBody.toString();
        System.assert(responseBody.contains('Lead Rejected'), 'Response should indicate lead rejected due to email');
        System.assert(responseBody.contains('email'), 'Response should include email in matched fields');
    }

    @IsTest
    static void testNoDuplicatesFound() {
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf('{"match_lead":{"phone_number":"9876543210", "email":"new@example.com", "name":"New Lead"}}');
        req.addHeader('token', 'YXBpOlRMTEBjcmVhdGVsZWFkMTIz');
        req.httpMethod = 'POST';
        RestContext.request = req;

        RestResponse res = new RestResponse();
        RestContext.response = res;

        Test.startTest();
        TLLPrePingCheckerV2.createLeadEvent();
        Test.stopTest();

        System.assertEquals(200, res.statusCode, 'No duplicates should return 200');
        String responseBody = res.responseBody.toString();
        System.assert(responseBody.contains('Lead Accepted'), 'Response should indicate lead accepted');
    }
}