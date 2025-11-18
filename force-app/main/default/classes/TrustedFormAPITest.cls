@IsTest
public class TrustedFormAPITest {

    // Mock HTTP response for callout
    private class TrustedFormAPIMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody('{' +
                '"insights": {' +
                    '"properties": {' +
                        '"browser": {"full": "Chrome 123"},' +
                        '"os": {"full": "Windows 11"},' +
                        '"page_url": "https://example.com/page",' +
                        '"ip": "192.168.1.1",' +
                        '"seconds_on_page": 60,' +
                        '"created_at": "2025-03-12T14:30:00Z",' +
                        '"approx_ip_geo": {' +
                            '"city": "Los Angeles",' +
                            '"state": "CA"' +
                        '}' +
                    '}' +
                '}' +
            '}');
            return res;
        }
    }

    @isTest
    static void testTrustedFormAPI() {
        // Insert a Lead to test with
        Lead testLead = new Lead(
            FirstName = 'Test',
            LastName = 'User',
            Company = 'Test Company',
            Email = 'test@example.com',
            Phone = '1234567890',
            TF_Certificate_ID__c = 'abc123'
        );
        insert testLead;

        // Register the mock callout
        Test.setMock(HttpCalloutMock.class, new TrustedFormAPIMock());

        // Wrap lead ID in a list
        List<Id> prospectId = new List<Id>{ testLead.Id };

        Test.startTest();
        TrustedFormAPI.TrustedFormAPI(prospectId);
        Test.stopTest(); // Ensures future method completes

        // Fetch updated lead
        Lead updatedLead = [SELECT Browser__c, Operating_System__c, Landing_Page_URL__c,
                                   Remote_IP_Address__c, Time_Spent_on_Page__c, Visit_Date__c,
                                   Visit_Time__c, LP_Verification_ID__c, Geographic_Location__c
                            FROM Lead WHERE Id = :testLead.Id];

        // Debug statements to ensure fields are updated
        System.debug('Updated Browser: ' + updatedLead.Browser__c);
        System.debug('Updated OS: ' + updatedLead.Operating_System__c);
        System.debug('Updated URL: ' + updatedLead.Landing_Page_URL__c);
        System.debug('Updated IP: ' + updatedLead.Remote_IP_Address__c);
        System.debug('Updated Time on Page: ' + updatedLead.Time_Spent_on_Page__c);
        System.debug('Updated Visit Date: ' + updatedLead.Visit_Date__c);
        System.debug('Updated Visit Time: ' + updatedLead.Visit_Time__c);
        System.debug('Updated Location: ' + updatedLead.Geographic_Location__c);

        // Assert values were updated
        System.assertEquals('Chrome 123', updatedLead.Browser__c);
        System.assertEquals('Windows 11', updatedLead.Operating_System__c);
        System.assertEquals('https://example.com/page', updatedLead.Landing_Page_URL__c);
        System.assertEquals('192.168.1.1', updatedLead.Remote_IP_Address__c);
        System.assertEquals('60', updatedLead.Time_Spent_on_Page__c);
        System.assertEquals(Date.newInstance(2025, 3, 12), updatedLead.Visit_Date__c);
        System.assertEquals('02:30 PM', updatedLead.Visit_Time__c); // Adjusted for PST
        System.assertEquals('abc123', updatedLead.LP_Verification_ID__c);
        System.assertEquals('Los Angeles,CA', updatedLead.Geographic_Location__c);
    }
}