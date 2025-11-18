@isTest
public class OptInSmsControllerTest {
    private class Mock1 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(202);
            res.setBody('{"success": true}');
            return res;
        }
    }

    private class Mock2 implements HttpCalloutMock{
        public HTTPResponse respond(HttpRequest request){
            HttpResponse res = new HttpResponse();
            res.setStatusCode(300);
            res.setBody('{"success": false}');
            return res;
        }
    }

    @testSetup
    public static void setup()
    {
        Lead newLead1 = new Lead();
        newLead1.FirstName = 'Test1';
        newLead1.LastName = 'Lead1';
        newLead1.Phone = '1234567890';
        newLead1.SMS_Opt_In__c = 'Yes';
        newLead1.Campaign_Type__c = 'AFFF';
        newLead1.Company = 'Test Company';
        insert newLead1;

        Lead newLead2 = new Lead();
        newLead2.FirstName = 'Test2';
        newLead2.LastName = 'Lead2';
        newLead2.Phone = '1234567891';
        newLead2.SMS_Opt_In__c = 'Yes';
        newLead2.Campaign_Type__c = 'AFFF';
        newLead2.Company = 'Test Company';
        insert newLead2;

        Client__c clientRecord = new Client__c();
        clientRecord.Last_Name__c = 'Test1';
        clientRecord.First_Name__c = 'Duplicate';
        clientRecord.Email__c = 'testclass@gmail.com';
        clientRecord.Phone__c = '7778884521';
        clientRecord.Campaign_Type__c = 'AFFF';
        clientRecord.SMS_Opt_In__c = 'Yes';
        insert clientRecord;
    }

    @isTest
    static void testOptInSendSmsAuraLeadSuccessCall() {
        Test.setMock(HttpCalloutMock.class, new Mock1());
        List<Lead> leads = [SELECT Id FROM Lead where Phone = '1234567890' LIMIT 1];

        Test.startTest();
        OptInSmsController.Details details = OptInSmsController.OptInSendSmsAura(leads[0].Id,'Lead');
        Test.stopTest();
    }

    @isTest
    static void testOptInSendSmsAuraLeadFailureCall() {
        Test.setMock(HttpCalloutMock.class, new Mock2());
        List<Lead> leads = [SELECT Id FROM Lead where Phone = '1234567891' LIMIT 1];

        Test.startTest();
        OptInSmsController.Details details = OptInSmsController.OptInSendSmsAura(leads[0].Id, 'Lead');
        Test.stopTest();
    }

    @isTest
    static void testOptInSendSmsAuraClientSuccessCall() {
        Test.setMock(HttpCalloutMock.class, new Mock1());
        List<Client__c> leads = [SELECT Id FROM Client__c where Phone__c = '7778884521' LIMIT 1];

        Test.startTest();
        OptInSmsController.Details details = OptInSmsController.OptInSendSmsAura(leads[0].Id,'Client__c');
        Test.stopTest();
    }

    @isTest
    static void testOptInSendSmsAuraClientFailureCall() {
        Test.setMock(HttpCalloutMock.class, new Mock2());
        List<Client__c> leads = [SELECT Id FROM Client__c where Phone__c = '7778884521' LIMIT 1];

        Test.startTest();
        OptInSmsController.Details details = OptInSmsController.OptInSendSmsAura(leads[0].Id, 'Client__c');
        Test.stopTest();
    }
}