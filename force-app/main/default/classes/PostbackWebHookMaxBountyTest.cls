@isTest
private class PostbackWebHookMaxBountyTest {

    // Mock implementation for the API callout
    class MockMBResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"status":"success"}');
            res.setStatusCode(200);
            return res;
        }
    }

    static List<String> campaignTypes = new List<String>{
        'Depo Birth Control', 'Roundup', 'NEC', 'Paraquat', 'PFAS', 'Catheter'
    };

    @isTest
    static void testMaxBountyWebhook_allCampaignTypes() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockMBResponse());

        List<Id> testClientIds = new List<Id>();

        for (String campaign : campaignTypes) {
            Client__c testClient = new Client__c(
                Click_ID__c = 'click123_' + campaign,
                UTM_Source__c = 'MB',
                List_Name__c = 'Test List',
                Lead_Status__c = 'Approved',
                campaign_type__c = campaign
            );
            insert testClient;
            testClientIds.add(testClient.Id);

            // Invoke method directly for each client
            PostbackWebHookMaxBounty.maxBountyWebhook(new List<Id>{ testClient.Id });
        }

        Test.stopTest();

        // Optional: Assert that logs are created (if log insert is not in future context)
        List<Api_Log__c> logs = [SELECT Id FROM Api_Log__c];
        System.assert(logs.size() > 0, 'Expected API logs to be inserted for MB postbacks');
    }

    @isTest
    static void testMaxBountyWebhook_wrongSource() {
        // Should not trigger API call
        Client__c testClient = new Client__c(
            Click_ID__c = 'click456',
            UTM_Source__c = 'Other',
            List_Name__c = 'Non-MB',
            Lead_Status__c = 'Approved',
            campaign_type__c = 'Roundup'
        );
        insert testClient;

        Test.startTest();
        PostbackWebHookMaxBounty.maxBountyWebhook(new List<Id>{ testClient.Id });
        Test.stopTest();

        // Should not create a log
        List<Api_Log__c> logs = [SELECT Id FROM Api_Log__c];
        System.assertEquals(0, logs.size(), 'No logs should be created for non-MB source');
    }
}