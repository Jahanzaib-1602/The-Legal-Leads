@IsTest
public class BPLeadZipCodePFASTest {
    private class Mock implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody('{"is_pfas_zipcode": true}');
            return res;
        }
    }

    private class Mock1 implements HttpCalloutMock
    {
        public HTTPResponse respond(HTTPRequest request)
        {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(201);
            res.setBody('{"is_pfas_zipcode": false}');
            return res;
        }
    }

    @testSetup
    public static void setup()
    {
        Lead newLead = new Lead();
        newLead.FirstName = 'Test';
        newLead.LastName = 'Lead';
        newLead.Phone = '1234567890';
        newLead.Company = 'Test Company';
        newLead.Status = 'New';
        insert newLead;
    }

    @isTest
    static void testLeadZipCodePFAS()
    {
        Test.setMock(HttpCalloutMock.class, new Mock());
        Test.startTest();
        Lead leads = [SELECT Id from Lead Limit 1];
        BPLeadZipCodePFAS.leadZipCodePFASFuture(leads.Id);
        Test.stopTest();
    }

    @isTest
    static void testLeadZipCodePFASFailed()
    {
        Test.setMock(HttpCalloutMock.class, new Mock1());
        Test.startTest();
        Lead leads = [SELECT Id from Lead Limit 1];
        BPLeadZipCodePFAS.leadZipCodePFASFuture(leads.Id);
        Test.stopTest();
    }
}