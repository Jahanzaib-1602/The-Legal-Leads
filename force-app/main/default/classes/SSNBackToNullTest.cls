@isTest
public class SSNBackToNullTest {
// MockHttpResponseGenerator to simulate HTTP callouts
    
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        private Integer statusCode;
        private String response;
    
        public MockHttpResponseGenerator(Integer statusCode, String response) {
            this.statusCode = statusCode;
            this.response = response;
        }
    
        public HTTPResponse respond(HTTPRequest request) {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(statusCode);
            res.setBody(response);
            return res;
        }
    }
	@isTest
    static void testSSNBackToZero_Success() {
        // Create a test Lead record
        // Create test accoutn 
        Account testAccount = new Account(
        name = 'testOne'
          );
        insert testAccount;
        
        Lead testLead = new Lead(
            FirstName = 'John',
            LastName = 'Doe',
            Phone = '1234567890',
            Email = 'test@example.com',
            Company = 'PLM',
            USE_THIS_LEAD_ORDER__c ='test',
            USE_THIS_RETAINER_TEMPLATE__c ='TestRe',
            Campaign_Type__c = 'Talcum',
            Law_Firm_Group__c = 'Wilhite',
            firm__C = testAccount.id,
            Date_Sent_Contract__c = Date.newInstance(1960, 2, 17),
            Social_Security__c = '0',
            Street__c = '1212 This Street',
            City__c = 'That CIty',
            State__c = 'CA',
            Zip_Code__c = '92614',
            Birth_Date__c = '05/22/1937',
            Date_of_incident__c = Date.newInstance(1960, 6, 17),
            Name_of_Claimant__c = 'Claimant',
            Date_Diagnosed_Injury_Date__c = '03/21/1988',
            When_last_exposed__c = 'Last Year',
            When_1st_exposed_used__c = '10 years ago',
            // cannot find this filed:
            Driver_s_License_Number__c = 'X546872',
            Disclaimer_ID__c = 'oaKyQvdRkw88XLWsZDv4eb',
            document__c = 'o8p98zQ6kuRHpXf4GNu5gg'
        );
           system.Debug(testLead);
        insert testLead;
 
        ApexPages.StandardController controller = new ApexPages.StandardController(testLead);
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(200, '{"Response":"Success"}'));
        Test.startTest();
        List<id> ids1 = new List<id>();
        ids1.add(testLead.Id);
        SSNBackToNull.backToZero(ids1);
        Test.stopTest();
    }
}