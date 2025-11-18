@isTest
public class Add_Remove_in_Five9ListTest {
    private class successMock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody('{"success": true, "query": "SELECT Id FROM Lead WHERE LastName = \'TEST\'"}');
            return res;
        }
    }
    @isTest
    public static void testGetListNames() {
        Test.startTest();
        List<Map<String,String>> test = Add_Remove_in_Five9List.getListNames();
    }
    @isTest
    public static void testGetFive9ListName() {
        Five9LSP__Five9_List__c testl = new Five9LSP__Five9_List__c();
        testl.Five9LSP__Five9_Domain__c = 'TEST';
        testl.Five9LSP__Five9_User_Name__c = 'TEST';
        testl.Five9LSP__Five9_User_Password__c = 'TEST';
        testl.Name = 'TEST_LIST_NAME';
        insert testl;
        Test.startTest();
        List<Map<String,String>> test = Add_Remove_in_Five9List.getFive9ListName();
    }
    @isTest
    public static void testGetReportNames() {
        Test.startTest();
        List<Map<String,String>> test = Add_Remove_in_Five9List.getReportNames();
    }
    @isTest
    public static void testReport() {
        Test.startTest();
        Add_Remove_in_Five9List.report('TEST','TEST');
        Test.stopTest();
    }
    public static string getScheduleTime(Integer givenSeconds) {
        Datetime dt = Datetime.now().addSeconds(givenSeconds);
        // Datetime dt = Datetime.now().addMinutes(2);
        String seconds = String.valueOf(dt.second());
        String minutes = String.valueOf(dt.minute());
        String hours = String.valueOf(dt.hour());
        String day = String.valueOf(dt.day());
        String month = String.valueOf(dt.month());
        String year = String.valueOf(dt.year());
        String cronStr = seconds + ' ' + minutes + ' ' + hours + ' ' + day + ' ' + month + ' ? ' + year;
        return cronStr;
    }
    @isTest
    public static void testUpdateField() {
        Test.setMock(HttpCalloutMock.class, new successMock());


        Five9LSP__Five9_List__c test = new Five9LSP__Five9_List__c();
        test.Five9LSP__Five9_Domain__c = 'TEST';
        test.Five9LSP__Five9_User_Name__c = 'TEST';
        test.Five9LSP__Five9_User_Password__c = 'TEST';
        test.Name = 'TEST_LIST_NAME';
        insert test;

        Lead testLead = new Lead();
        testLead.LastName = 'TEST';
        testLead.Company = 'TEST';
        insert testLead;
        
        //Test.startTest();
        Add_Remove_in_Five9List.updateLeads('TEST','TEST_LIST_NAME','TEST_USER');
        //Test.stopTest();
    }
    @isTest
    public static void testCleanJobs() {
        Test.startTest();
        Add_Remove_in_Five9List.cleanJobs();
        Test.stopTest();
    }
    @isTest
    public static void testRemoveFive9Leads() {
        Five9LSP__Five9_List__c test = new Five9LSP__Five9_List__c();
        test.Five9LSP__Five9_Domain__c = 'TEST';
        test.Five9LSP__Five9_User_Name__c = 'TEST';
        test.Five9LSP__Five9_User_Password__c = 'TEST';
        test.Name = 'TEST_LIST_NAME';
        insert test;

        Lead testLead = new Lead();
        testLead.LastName = 'TEST';
        testLead.Company = 'TEST';
        testLead.Number_3__c = '1234567890';
        insert testLead;

        
        // Five9LSP__Five9_List_Item__c testItem = new Five9LSP__Five9_List_Item__c();
        // testItem.Five9LSP__Five9_List__c = test.Id;
        // testItem.Five9LSP__Lead__c = testLead.Id;
        // insert testItem;

        
        testLead.Add_to_f9list_id__c = test.Id;
        update testLead;


        Add_Remove_in_Five9List.removeFive9Leads(test.Id);
    }
    @isTest
    public static void testRemoveField() {
        Five9LSP__Five9_List__c test = new Five9LSP__Five9_List__c();
        test.Five9LSP__Five9_Domain__c = 'TEST';
        test.Five9LSP__Five9_User_Name__c = 'TEST';
        test.Five9LSP__Five9_User_Password__c = 'TEST';
        test.Name = 'TEST_LIST_NAME';
        insert test;

        Lead testLead = new Lead();
        testLead.LastName = 'TEST';
        testLead.Company = 'TEST';
        testLead.Number_3__c = '1234567890';
        insert testLead;

        testLead.Delete_from_f9list_id__c = test.Id;
        update testLead;

        Add_Remove_in_Five9List.removeField(testLead.Id,test.Id);

    }
}