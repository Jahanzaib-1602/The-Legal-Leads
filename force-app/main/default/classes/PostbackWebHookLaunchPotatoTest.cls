@isTest
private class PostbackWebHookLaunchPotatoTest {

    @isTest
    static void testLaunchPotatoWebhook() {
        // Mock the HTTP callout
        Test.setMock(HttpCalloutMock.class, new MockApiCaller());

        // Insert a Client__c record that meets the conditions
        Client__c testClient = new Client__c(
            Click_ID__c = 'test-click-id',
            UTM_Source__c = 'LP',
            List_Name__c = 'OCA Landing - Bard Power',
            Lead_Status__c = 'Approved',
            campaign_type__c = 'Catheter'
        );
        insert testClient;

        // Prepare test context
        Test.startTest();
        PostbackWebHookLaunchPotato.launchPotatoWebhook(new List<Id>{testClient.Id});
        Test.stopTest();

        // Verify API Log was inserted
        List<Api_Log__c> logs = [SELECT Id FROM Api_Log__c];
        System.debug('This is my print:' + logs);
        System.assertEquals(2, logs.size());
    }

    // Mock class to simulate ApiCaller behavior
    private class MockApiCaller implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{ "success": true }');
            res.setStatusCode(200);

            // Simulate ApiCaller returning ApiResponse
			Api_Log__c log = new Api_Log__c(Response_Code__c = String.valueOf(200), Response_Body__c = res.getBody());

            return res;
        }
    }
}