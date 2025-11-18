@isTest
public class MassTortPrePingTest {

    // Mock class for simulating HTTP callouts
    private class Mock1 implements HttpCalloutMock {
            public HTTPResponse respond(HTTPRequest request)
       	 {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
           	res.setBody('{"success": "true", "duplicate": false, "message": "no duplicate", "id": "1234567890"}');
            return res;
        }
    }

    @testSetup
    public static void setup()
    {
        Lead newClient = new Lead();
        newClient.LastName = 'Client';
        newClient.Verification_ID__c = '123';
        newClient.Phone = '1234567890';
        newClient.Street__c = '123 Test';
        newClient.City__c = 'Test';
        newClient.State__c = 'Test';
        newClient.Zip_Code__c = '12345';
        newclient.Company = 'PLM';
        newClient.Email = 'test@test.com';
        newClient.Campaign_Type__c = 'Roundup';
        insert newClient;
        
        Lead newClient1 = new Lead();
        newClient1.LastName = 'Client2';
        newClient1.Verification_ID__c = '123';
        newClient1.Phone = '1234567891';
        newClient1.Street__c = '123 Test';
        newClient1.City__c = 'Test';
        newClient1.State__c = 'Test';
        newClient1.Zip_Code__c = '12345';
        newClient1.Email = 'test1@test.com';
        newClient1.Campaign_Type__c = 'Camp Lejeune';
        newclient1.Company = 'PLM';
        insert newClient1;
        
        Lead newClient2 = new Lead();
        newClient2.LastName = 'Client3';
        newClient2.Verification_ID__c = '123';
        newClient2.Street__c = '123 Test';
        newClient2.City__c = 'Test';
        newClient2.State__c = 'Test';
        newClient2.Zip_Code__c = '12345';
        newclient2.Company = 'PLM';
        newClient2.Email = 'test2@test.com';
        newClient2.Campaign_Type__c = 'AFFF';
        insert newClient2;
    }

    @isTest
    private static void runPrePingFutureTest1() {
        Lead client = [Select Id from Lead where LastName = 'Client' Limit 1];
        List<id> ids1 = new List<id>();
        ids1.add(client.Id);
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock1());
        MassTortPrePingCheck.campaignMassTortStrategiesCampLPrePing(ids1);
        Test.stopTest();
    }
    
    @isTest
    private static void runPrePingFutureTest2() {
        Lead client = [Select Id from Lead where LastName = 'Client2' Limit 1];
        List<id> ids1 = new List<id>();
        ids1.add(client.Id);
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock1());
        MassTortPrePingCheck.campaignMassTortStrategiesCampLPrePing(ids1);
        Test.stopTest();
    }
    
    @isTest
    private static void runPrePingFutureTest3() {
        Lead client = [Select Id from Lead where LastName = 'Client3' Limit 1];
        List<id> ids1 = new List<id>();
        ids1.add(client.Id);
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock1());
        MassTortPrePingCheck.campaignMassTortStrategiesCampLPrePing(ids1);
        Test.stopTest();
    }
}