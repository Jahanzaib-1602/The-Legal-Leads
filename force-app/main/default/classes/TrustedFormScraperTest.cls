@IsTest
public class TrustedFormScraperTest {

    // Mock class to simulate HTTP responses
    private class MockHttpResponse implements HttpCalloutMock {
        public HTTPResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            if (req.getEndpoint().contains('aps.expressmarketinginc.com')) {
                res.setStatusCode(200);
                res.setBody('{"data": {'
                    + '"browser": "Chrome",'
                    + '"certificate_id": "abc123",'
                    + '"geographic_location": "California, USA",'
                    + '"operating_system": "Windows",'
                    + '"page_url": "https://example.com",'
                    + '"remote_ip": "192.168.0.1",'
                    + '"time_on_page": "300",'
                    + '"visit_date": "November 20, 2024",'
                    + '"visit_time": "10:30:00"'
                    + '}}');
            } else {
                res.setStatusCode(404);
                res.setBody('{"error": "Endpoint not found"}');
            }
            return res;
        }
    }

    @IsTest
    static void testTrustedFormScraper() {
        // Insert a mock lead
        Lead testLead = new Lead(
            LastName = 'Test',
            Company = 'Test Company',
            TF_Certificate_ID__c = 'https://cert.trustedform.com/test-cert'
        );
        insert testLead;

        // Verify the lead is inserted
        System.assertNotEquals(null, testLead.Id, 'Test lead was not inserted.');

        // Register the mock HTTP callout
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse());

        // Call the method to test
        List<Id> leadIds = new List<Id>{ testLead.Id };
        TrustedFormScraper.TrustedFormScraper(leadIds);

        // Perform the asynchronous future method
        Test.startTest();
        // Enqueue callout execution
        Test.stopTest();

        // Query the updated lead
        Lead updatedLead = [SELECT Browser__c, LP_Verification_ID__c, Geographic_Location__c, 
                            Operating_System__c, Landing_Page_URL__c, Remote_IP_Address__c, 
                            Time_Spent_on_Page__c, Visit_Date__c, Visit_Time__c 
                            FROM Lead WHERE Id = :testLead.Id];

        // Assert the updated fields
        System.assertEquals('Chrome', updatedLead.Browser__c, 'Browser was not updated correctly.');
        System.assertEquals('abc123', updatedLead.LP_Verification_ID__c, 'Certificate ID was not updated correctly.');
        System.assertEquals('California, USA', updatedLead.Geographic_Location__c, 'Geographic Location was not updated correctly.');
        System.assertEquals('Windows', updatedLead.Operating_System__c, 'Operating System was not updated correctly.');
        System.assertEquals('https://example.com', updatedLead.Landing_Page_URL__c, 'Landing Page URL was not updated correctly.');
        System.assertEquals('192.168.0.1', updatedLead.Remote_IP_Address__c, 'Remote IP Address was not updated correctly.');
        System.assertEquals('300', updatedLead.Time_Spent_on_Page__c, 'Time Spent on Page was not updated correctly.');
        System.assertNotEquals(null, updatedLead.Visit_Date__c, 'Visit Date was not updated correctly.');
        System.assertEquals('10:30:00', updatedLead.Visit_Time__c, 'Visit Time was not updated correctly.');
    }
}