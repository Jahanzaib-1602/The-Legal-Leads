@isTest
public class MassTortDriveUploadTest {
    private class successMock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody('{"result": "success","lead_id": "test_lead_id", "msg": "test_msg", "errors": [{"error": "Invalid Campaign ID or Key"}]}');
            return res;
        }
    }

    @TestSetup
    static void setup()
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
        newClient.Salesforce_Response__c = 'test - test - test - test';
        newClient.Qualifier_Recording__c = 'test';
        insert newClient;
    }

    @isTest
    static void testMassTortDriveUpload()
    {
        Test.setMock(HttpCalloutMock.class, new successMock());
        List<Client__c> clients = [SELECT Id FROM Client__c LIMIT 1];
        List<Id> ids = new List<Id>();
        for(Client__c client : clients)
        {
            ids.add(client.Id);
        }
        Test.startTest();
        MassTortDriveUpload.uploadFiles(ids);
        Test.stopTest();
    }
}