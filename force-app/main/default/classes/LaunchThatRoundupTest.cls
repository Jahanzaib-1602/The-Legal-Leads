@isTest
private class LaunchThatRoundupTest {

    @TestSetup
    static void makeData() {
        Client__c testClient = new Client__c(
            Name = 'Test Client',
            Phone__c = '1234567890',
            Email__c = 'test@example.com',
            Diagnosis__c = 'Mesothelioma',
            Birth_Date__c = '01/01/1980',
            Street__c = '123 Test St',
            City__c = 'Testville',
            State__c = 'TS',
            Zip_Code__c = '12345',
            Transfer_TimeStamp__c = DateTime.now(),
     
            Alternative_Contact_Email__c = 'alternate@example.com',
          
            Salesforce_Response__c = null
        );
        insert testClient;
    }

    @isTest
    static void testCampaignLTRoundup_Success() {
        Client__c client = [SELECT Id FROM Client__c LIMIT 1];
        List<Id> clientIds = new List<Id>{ client.Id };
        Test.setMock(HttpCalloutMock.class, new SuccessMock());

        Test.startTest();
        LaunchThatRoundup.campaignLTRoundup(clientIds);
        Test.stopTest();

        Client__c updatedClient = [SELECT Salesforce_Response__c FROM Client__c WHERE Id = :client.Id];
        System.assertEquals('testResponseId123', updatedClient.Salesforce_Response__c, 'Client response ID should be updated on success.');

        List<Api_Log__c> logs = [SELECT Response_Code__c, Response_Body__c FROM Api_Log__c];
        System.assertEquals(1, logs.size(), 'One API log should be created.');
        System.assertEquals('200', logs[0].Response_Code__c, 'Response code should be 200 for success.');
        System.assert(logs[0].Response_Body__c.contains('success'), 'Response body in log should indicate success.');
    }
    @isTest
    static void testCampaignLTRoundup_ApiFailure() {
    
        Client__c client = [SELECT Id, Salesforce_Response__c FROM Client__c LIMIT 1];
        List<Id> clientIds = new List<Id>{ client.Id };
        String originalResponse = client.Salesforce_Response__c;
        Test.setMock(HttpCalloutMock.class, new FailureMock());

        Test.startTest();
        LaunchThatRoundup.campaignLTRoundup(clientIds);
        Test.stopTest();

        Client__c notUpdatedClient = [SELECT Salesforce_Response__c FROM Client__c WHERE Id = :client.Id];
        System.assertEquals(originalResponse, notUpdatedClient.Salesforce_Response__c, 'Client response ID should not be updated on failure.');

        List<Api_Log__c> logs = [SELECT Response_Body__c FROM Api_Log__c];
        System.assertEquals(2, logs.size(), 'Two API logs should be created on logical failure.');
        System.assert(logs[1].Response_Body__c.contains('error'), 'The second log should capture the failure response.');
    }

  
    @isTest
    static void testCampaignLTRoundup_Exception() {
        Client__c client = [SELECT Id, Salesforce_Response__c FROM Client__c LIMIT 1];
        List<Id> clientIds = new List<Id>{ client.Id };
        String originalResponse = client.Salesforce_Response__c;
        Test.setMock(HttpCalloutMock.class, new ExceptionMock());

        Test.startTest();
        LaunchThatRoundup.campaignLTRoundup(clientIds);
        Test.stopTest();

        Client__c notUpdatedClient = [SELECT Salesforce_Response__c FROM Client__c WHERE Id = :client.Id];
        System.assertEquals(originalResponse, notUpdatedClient.Salesforce_Response__c, 'Client response ID should not be updated on exception.');

        List<Api_Log__c> logs = [SELECT Response_Code__c, Response_Body__c FROM Api_Log__c];
        System.assertEquals(1, logs.size(), 'One API log should be created on exception.');
        System.assertEquals('500', logs[0].Response_Code__c, 'Response code should be 500 for an exception.');
        System.assert(logs[0].Response_Body__c.contains('Exception'), 'Response body should indicate an exception occurred.');
    }

    @isTest
    static void testCampaignLTRoundup_SingleNameClient_Bug() {
        Client__c singleNameClient = new Client__c(
            Name = 'Cher',
            Phone__c = '5555555555',
            Email__c = 'cher@example.com'
        );
        insert singleNameClient;
        List<Id> clientIds = new List<Id>{ singleNameClient.Id };
        Test.setMock(HttpCalloutMock.class, new SuccessMock());

        Test.startTest();
        LaunchThatRoundup.campaignLTRoundup(clientIds);
        Test.stopTest();

     
        List<Api_Log__c> logs = [SELECT Id FROM Api_Log__c];
        System.assertEquals(0, logs.size(), 'No log should be created when the single-name bug occurs.');
    }

    private class SuccessMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"status": "success", "id": "testResponseId123"}');
            res.setStatusCode(200);
            return res;
        }
    }

    private class FailureMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"status": "error", "message": "Missing required field"}');
            res.setStatusCode(200);
            return res;
        }
    }

    private class ExceptionMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            throw new System.CalloutException('Simulated callout failure. Endpoint unreachable.');
        }
    }
}