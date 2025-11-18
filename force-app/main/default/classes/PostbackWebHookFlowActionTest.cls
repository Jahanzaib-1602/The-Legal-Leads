@isTest
public class PostbackWebHookFlowActionTest {
    @TestSetup
    static void makeData(){
        Client__c c = new Client__c();
        c.Name = 'Test_webhook_Tywne';
        c.Lead_Status__c = 'Approved';
        c.Click_ID__c = 'test_id';
        c.Prospect_Status__c = 'SM Gen Lead';
        c.List_Name__c = 'SM - Ozempic';
        insert c;

        Client__c c1 = new Client__c();
        c1.Name = 'Test_webhook_HasTraffic';
        c1.Lead_Status__c = 'Approved';
        c1.Click_ID__c = 'test_id';
        c1.UTM_Source__c = 'HasT';
        insert c1;

        Client__c c2 = new Client__c();
        c2.Name = 'Test_webhook_AFFF';
        c2.Lead_Status__c = 'Approved';
        c2.Click_ID__c = 'test_id';
        c2.List_Name__c = 'SM - AFFF';
        insert c2;
        
        Client__c c3 = new Client__c();
        c3.Name = 'Test_webhook_ZT';
        c3.Lead_Status__c = 'Approved';
        c3.Click_ID__c = 'test_id';
        c3.List_Name__c = 'ZT - Gen Cancer';
        insert c3;
    }

    private class successMock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody('{"success": true}');
            return res;
        }
    }

    @isTest
    static void successCall() {
        Client__c c = [SELECT Id FROM Client__c WHERE Name = 'Test_webhook_Tywne' LIMIT 1];
        List<id> ids1 = new List<id>();
        ids1.add(c.Id);
        c.Lead_Status__c = 'Approved';
        c.Click_ID__c = 'test_id';
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new successMock());
        update c;
        PostbackWebHookFlowAction.postbackWebHookFlowAction(ids1);
        Test.stopTest();
        List<CronTrigger> queudJobs = [SELECT Id FROM CronTrigger where CronJobDetail.Name = 'test_id_client' or CronJobDetail.Name = 'test_id_lead'];
        for(CronTrigger ct : queudJobs){
            System.abortJob(ct.Id);
        } 
    }
    @isTest
    static void successCallHasTraffic() {
        Client__c c = [SELECT Id FROM Client__c WHERE Name = 'Test_webhook_HasTraffic' LIMIT 1];
        List<id> ids1 = new List<id>();
        ids1.add(c.Id);
        c.Lead_Status__c = 'Approved';
        c.Click_ID__c = 'test_id';
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new successMock());
        update c;
        PostbackWebHookFlowAction.postbackWebHookFlowAction(ids1);
        Test.stopTest();
        List<CronTrigger> queudJobs = [SELECT Id FROM CronTrigger where CronJobDetail.Name = 'test_id_client' or CronJobDetail.Name = 'test_id_lead'];
        for(CronTrigger ct : queudJobs){
            System.abortJob(ct.Id);
        } 
    }
    @isTest
    static void successCallSMAFFF() {
        Client__c c = [SELECT Id FROM Client__c WHERE Name = 'Test_webhook_AFFF' LIMIT 1];
        List<id> ids1 = new List<id>();
        ids1.add(c.Id);
        c.Lead_Status__c = 'Approved';
        c.Click_ID__c = 'test_id';
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new successMock());
        update c;
        PostbackWebHookFlowAction.postbackWebHookFlowAction(ids1);
        Test.stopTest();
        List<CronTrigger> queudJobs = [SELECT Id FROM CronTrigger where CronJobDetail.Name = 'test_id_client' or CronJobDetail.Name = 'test_id_lead'];
        for(CronTrigger ct : queudJobs){
            System.abortJob(ct.Id);
        } 
    }
    @isTest
    static void successCallZT() {
        Client__c c = [SELECT Id FROM Client__c WHERE Name = 'Test_webhook_ZT' LIMIT 1];
        List<id> ids1 = new List<id>();
        ids1.add(c.Id);
        c.Lead_Status__c = 'Approved';
        c.Click_ID__c = 'test_id';
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new successMock());
        update c;
        PostbackWebHookFlowAction.postbackWebHookFlowAction(ids1);
        Test.stopTest();
        List<CronTrigger> queudJobs = [SELECT Id FROM CronTrigger where CronJobDetail.Name = 'test_id_client' or CronJobDetail.Name = 'test_id_lead'];
        for(CronTrigger ct : queudJobs){
            System.abortJob(ct.Id);
        } 
    }
    /*
    @isTest
    static void pendingLeadStatus() {
        Client__c c = [SELECT Id FROM Client__c WHERE Name = 'Test_webhook_Tywne' LIMIT 1];
        List<id> ids1 = new List<id>();
        ids1.add(c.Id);
        c.Lead_Status__c = 'Approved';
        c.Click_ID__c = 'test_id';
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new successMock());
        update c;
        PostbackWebHookFlowAction.postbackWebHookFlowAction(ids1);
        List<CronTrigger> testQueudJobs = [SELECT Id FROM CronTrigger where CronJobDetail.Name = 'test_id_client'];
        if (testQueudJobs.size() > 0) {
            System.assertEquals(1, testQueudJobs.size());
        }
        c.Lead_Status__c = 'Pending';
        update c;
        PostbackWebHookFlowAction.postbackWebHookFlowAction(ids1);
        testQueudJobs = [SELECT Id FROM CronTrigger where CronJobDetail.Name = 'test_id_client'];
        if (testQueudJobs.size() > 0) {
            System.assertEquals(1, testQueudJobs.size());
        }
        Test.stopTest();
        List<CronTrigger> queudJobs = [SELECT Id FROM CronTrigger where CronJobDetail.Name = 'test_id_client'];
        for(CronTrigger ct : queudJobs){
            System.abortJob(ct.Id);
        }  
    }
	*/
}