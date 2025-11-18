@isTest
public class OnlyCarAccidentsControllerTest {
    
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
    static void testOnlyCarAccidentsMessage_Success() {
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
            Campaign_Type__c = 'PI - Live Transfer',
            Law_Firm_Group__c = 'Wilhite',
            firm__C = testAccount.id,
            Date_Sent_Contract__c = Date.newInstance(1960, 6, 17),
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
            // cannot find this filed:
            Driver_s_License_Number__c = 'X546872',
            Date_Deceased__c = '08/11/2022'             
        );
           system.Debug(testLead);
        insert testLead;
 
        // Set up the test data for the ApexPages.StandardController
        ApexPages.StandardController controller = new ApexPages.StandardController(testLead);
     // SendSmsMessageController smsController = new SendSmsMessageController(controller);
        
        // Set up a mock HTTP callout to simulate successful API response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(200, '{"Response":"Success"}'));
        
        //Perform action to be tested
        Test.startTest();
        OnlyCarAccidentsController.Details result = OnlyCarAccidentsController.OnlyCarAccidentsAura(testLead.Id);
        Test.stopTest();
        // Assert the results
       // System.assertEquals(null, result);

    }

    @isTest
    static void testOnlyCarAccidentsMessage_Success2() {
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
            USE_THIS_LEAD_ORDER__c ='WA-MVA-10/09/23',
            USE_THIS_RETAINER_TEMPLATE__c ='No Retainer',
            Campaign_Type__c = 'PI - Live Transfer',
            Law_Firm_Group__c = 'Walker Advertising',

            Date_Sent_Contract__c = Date.newInstance(1960, 6, 17),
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
            // cannot find this filed:
            Driver_s_License_Number__c = 'X546872',
            Date_Deceased__c = '08/11/2022'             
        );
        system.Debug(testLead);
        insert testLead;
 
        // Set up the test data for the ApexPages.StandardController
        ApexPages.StandardController controller = new ApexPages.StandardController(testLead);
     // SendSmsMessageController smsController = new SendSmsMessageController(controller);
        
        // Set up a mock HTTP callout to simulate successful API response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(200, '{"Response":"Success"}'));
        
        //Perform action to be tested
        Test.startTest();
        OnlyCarAccidentsController.Details result = OnlyCarAccidentsController.OnlyCarAccidentsAura(testLead.Id);
        Test.stopTest();
        // Assert the results
       // System.assertEquals(null, result);

    }    
    
	@isTest
    static void testSendSMSMessage_APIError() {
        Account testAccount = new Account(
        name = 'testOne'
          );
        // Create a test Lead record
        Lead testLead = new Lead(
            FirstName = 'John',
            LastName = 'Doe',
            Phone = '1234567890',
            Email = 'test@example.com',
            Company = 'PLM',
            USE_THIS_LEAD_ORDER__c =NULL,
            USE_THIS_RETAINER_TEMPLATE__c ='TestRe',
            Campaign_Type__c = 'Talcum',
            Law_Firm_Group__c = 'Wilhite',
            firm__C = testAccount.id,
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
            // cannot find this filed:
            Driver_s_License_Number__c = 'X546872',
            Date_Deceased__c = '08/11/2022'             
        );
        insert testLead;
        
        // Set up the test data for the ApexPages.StandardController
        ApexPages.StandardController controller = new ApexPages.StandardController(testLead);
    //    SendSmsMessageController smsController = new SendSmsMessageController(controller);
        
        // Set up a mock HTTP callout to simulate API error response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(500, 'Error response'));
        
        // Perform the action to be tested (sendSMSMessage)
        Test.startTest();
    //    PageReference result = smsController.sendSMSMessage();
        Test.stopTest();
        
        // Assert the results
    //  System.assertEquals(null, result);
      
    }
}