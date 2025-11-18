@isTest
public class MassTortStrategiesRoundupApiTest {
    private class successMock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody('{"result": "success","lead_id": "test_lead_id", "msg": "test_msg", "errors": [{"error": "Duplicate"}], "id": "test_id", "url": "test_url"}');
            return res;
        }
    }

    public class failureMock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(400);
            res.setBody('{"result": "failed","msg": "test_msg", "errors": [{"error": "Duplicate"}]}');
            return res;
        }
    }
    @testSetup
    public static void setup()
    {
        Client__c newClient = new Client__c();
        newClient.Name = 'Test Client';
        newClient.First_Name__c = 'Test';
        newClient.Last_Name__c = 'Client';
        newClient.Verification_ID__c = '123';
        newClient.Phone__c = '1234567890';
        newClient.Street__c = '123 Test';
        newClient.City__c = 'Test';
        newClient.State__c = 'Test';
        newClient.Zip_Code__c = '12345';
        insert newClient;
    }

    @isTest
    static void testCampaignMassTortStrategiesRoundupFuture() {
        Test.setMock(HttpCalloutMock.class, new successMock());
        List<Id> clientIds = new List<Id>();
        List<Client__c> clients = [SELECT Id FROM Client__c LIMIT 1];
        for(Client__c client : clients) {
            clientIds.add(client.Id);
        }
        Test.startTest();
        MassTortStrategiesRoundupApi.campaignMassTortStrategiesRoundup(clientIds);
        Test.stopTest();
    }

    @isTest
    static void testCampaignMassTortStrategiesRoundupFutureFailure() {
        Test.setMock(HttpCalloutMock.class, new failureMock());
        List<Id> clientIds = new List<Id>();
        List<Client__c> clients = [SELECT Id FROM Client__c LIMIT 1];
        for(Client__c client : clients) {
            clientIds.add(client.Id);
        }
        Test.startTest();
        MassTortStrategiesRoundupApi.campaignMassTortStrategiesRoundup(clientIds);
        Test.stopTest();
    }
}