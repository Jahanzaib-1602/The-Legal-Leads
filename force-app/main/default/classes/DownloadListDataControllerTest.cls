@isTest
public class DownloadListDataControllerTest {
    @testSetup
    static void setup() {
        // Create test data for objects referenced in list views
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < 5; i++) {
            accounts.add(new Account(Name = 'Test Account ' + i));
        }
        insert accounts;
        /*
        ListView listView = new ListView();
        listView.fullName  = 'Test';
        listView.label = 'Test';
        listView.filterScope = 'Everything';
        listView.SobjectType = 'Account';
        listView.IsSoqlCompatible = true;
        insert listView;
*/
        
        // Create an Api_Log__c record to use in the tests
        Api_Log__c apiLog = new Api_Log__c(Body__c = 'SELECT Id, Name FROM Account');
        insert apiLog;
    }

    
    @isTest
    static void testGetListViews() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Test.startTest();
        List<DownloadListDataController.ListViewInfo> listViewInfos = DownloadListDataController.getListViews();
        Test.stopTest();

        System.assertNotEquals(null, listViewInfos);
        System.assert(listViewInfos.size() > 0, 'ListViewInfo list should not be empty');
    }
    

    @isTest
    static void testGetSessionId() {
        Test.startTest();
        String sessionId = DownloadListDataController.getSessionId();
        Test.stopTest();

        System.assertNotEquals(null, sessionId);
        System.assert(sessionId.startsWith('00D'), 'Session ID should start with "00D"');
    }
/*
    @isTest
    static void testGetListViewFields() {
        // Query an existing ListView record
        List<ListView> listViews = [SELECT Id, SObjectType FROM ListView WHERE SObjectType = 'Account' LIMIT 1];

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
        String apiId = DownloadListDataController.getListViewFields('Test', 'TEST');
        Test.stopTest();

        //System.assertNotEquals(null, apiId);
    }
    */
    @isTest
    static void testMakeHttpRequest() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        List<Api_Log__c> apiLogs = [SELECT Id, Body__c FROM Api_Log__c LIMIT 1];
        Test.startTest();
        DownloadListDataController.makeHttpRequest('test',apiLogs[0].Id);
        Test.stopTest();
    }

    @isTest
    static void testGetRecords() {
        // Use an existing Api_Log__c record created in @testSetup
        List<Api_Log__c> apiLogs = [SELECT Id, Body__c FROM Api_Log__c LIMIT 1];

        Test.startTest();
        List<SObject> records = DownloadListDataController.getRecords(apiLogs[0].Id);
        Test.stopTest();

        System.assertNotEquals(null, records);
        System.assert(records.size() > 0, 'Records list should not be empty');
    }

    // Mock HTTP response generator
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"query":"SELECT Id, Name FROM Account"}');
            res.setStatusCode(200);
            return res;
        }
    }
}