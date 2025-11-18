@isTest
public class GeneratePLMLinkControllerTest {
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
    static void testSendSMSMessage_Success() {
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
            firm__C = testAccount.Id,
            Date_Sent_Contract__c = Date.newInstance(1960, 2, 17),
            // Name = 'John Doe', Field is not writeable: Lead.Name
            Social_Security__c = '00000000',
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
            Driver_s_License_Number__c = 'X546872'
        );
        System.Debug(testLead);
        
        insert testLead;
       // Set up a mock HTTP callout to simulate successful API response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(200, '{"unixtime": 1738888813, "error": false, "message": "Success - Shortcode retrieved. (Check if expired)","info": "https://sign.onlyclassactions.com/DBC/IYBTuEH"}'));

        Test.startTest();
        GeneratePLMLinkController.Details result = GeneratePLMLinkController.generatePLMLinkAura(testLead.Id);
        Test.stopTest();

        // Verify the results
        System.assertEquals('PLM Link has been generated. Please refresh the page.', result.SuccessMessage);
        System.assertEquals(null, result.ErrorMessage);
    }
    @isTest
    static void testGeneratePLMLinkAura_Success() {
        // Create a test Account record
        Account testAccount = new Account(
            Name = 'Test Firm'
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
            firm__C = testAccount.Id,
            Date_Sent_Contract__c = Date.newInstance(1960, 2, 17),
            // Name = 'John Doe', Field is not writeable: Lead.Name
            Social_Security__c = '00000000',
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
            Driver_s_License_Number__c = 'X546872'
        );
        insert testLead;

        // Set up a mock HTTP callout to simulate successful API response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(200, '{"unixtime": 1738888813, "error": false, "message": "Success - Shortcode retrieved. (Check if expired)","info": "https://sign.onlyclassactions.com/DBC/IYBTuEH"}'));

        Test.startTest();
        GeneratePLMLinkController.Details result = GeneratePLMLinkController.generatePLMLinkAura(testLead.Id);
        Test.stopTest();

        // Verify the results
        System.assertEquals('PLM Link has been generated. Please refresh the page.', result.SuccessMessage);
    }

    @isTest
    static void testGeneratePLMLinkAura_Error() {
        // Create a test Account record
        Account testAccount = new Account(
            Name = 'Test Firm'
        );
        insert testAccount;

        // Create a test Lead record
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
            firm__C = testAccount.Id,
            Date_Sent_Contract__c = Date.newInstance(1960, 2, 17),
            // Name = 'John Doe', Field is not writeable: Lead.Name
            Social_Security__c = '00000000',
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
            Driver_s_License_Number__c = 'X546872'
        );
        insert testLead;

        // Set up a mock HTTP callout to simulate error API response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(400, '{"message":"Error occurred"}'));

        Test.startTest();
        GeneratePLMLinkController.Details result = GeneratePLMLinkController.generatePLMLinkAura(testLead.Id);
        Test.stopTest();

        System.assertEquals('Ensure a Success message appears from PLM Send Email/SMS before generating PLM Link.', result.ErrorMessage);
    }
}