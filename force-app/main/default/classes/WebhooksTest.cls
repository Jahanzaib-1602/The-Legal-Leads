@isTest
public class WebhooksTest
{
    private class Mock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody('{"status":"success"}');
            return res;
        }
    }
    
    private class Mock1 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody('{"status":"error","reason":"duplicate lead_id"}');
            return res;
        }
    }

    @testSetup
    public static void setup()
    {
        Client__c newClient = new Client__c();
        newClient.Name = 'Test zClient';
        newClient.First_Visit__c = Datetime.now();
        newClient.Most_Recent_Visit__c = Datetime.now();
        newClient.Average_Time_Spent_Minutes__c = 60;
        newClient.First_Page_Visited__c = 'yes';
        newClient.Days_Visited__c = 10;
        newClient.List_ID__c = '11502';
        newClient.Convoso_ID__c = 4502;
        
        insert newClient;
    }
    
    @isTest
    public static void case1()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        List<id> ids = new List<id>();
        ids.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock());
        Webhooks.pushClientCreated(ids);
        
        // Ensure that CPA_Tracker__c is updated to true after the callout
        Client__c updatedClient = [SELECT Id, CPA_Tracker__c FROM Client__c WHERE Id = :currentClient.Id];
        System.assertEquals(true, updatedClient.CPA_Tracker__c, 'CPA_Tracker__c should be true');
        Test.stopTest();
    }
    
    @isTest
    public static void case2()
    {
        Client__c currentClient = [Select Id from Client__c where name = 'Test zClient'];
        List<id> ids = new List<id>();
        ids.add(currentClient.Id);
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock1());
        Webhooks.pushClientCreated(ids);
        
        // Ensure that CPA_Tracker__c is updated to true even when the callout fails
        Client__c updatedClient = [SELECT Id, CPA_Tracker__c FROM Client__c WHERE Id = :currentClient.Id];
        System.assertEquals(true, updatedClient.CPA_Tracker__c, 'CPA_Tracker__c should be true');
        Test.stopTest();
    }
}