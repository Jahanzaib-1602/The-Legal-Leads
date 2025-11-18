@isTest
public class BroughtonCampaignBardCatheterTest {
    @testSetup
    static void setup() {
        // Create a mock Client__c record
        Client__c client = new Client__c(
            City__c = 'Test City',
            Best_Contact_Method__c = 'Email',
            // Product_Type__c = 'AFFF',
            Date_received_Implant__c = '01/02/2007',
            Name = 'John Doe',
            Emergency_contact_phone__c = '1234567890',
            Type_of_Corrective_Treatment__c = 'Revision Scheduled',
            Name_of_Medical_Provider_Doctor__c = 'Dr. Smith',
            Corrective_Hospital_Phone__c = '0987654321',
            Relationship_to_the_Deceased__c = 'Other',
            State_of_revision_removal__c = 'CA',
            Copy_of_court_docs_appointing_your_rep__c = 'Yes',
            Secondary_treatment_date__c = '01/02/2024',
            Secondary_company_name__c = 'Test Company',
            Complication__c = 'Blood clots',
            Best_Contact_Time__c = 'Morning',
            Deceased__c = 'No',
            Notes__c = 'Test Notes',
            Name_of_doctor_who_treated_IP__c = 'Dr. Johnson',
            Birth_Date__c = '03/23/1995',
            Alternative_Contact_Email__c = 'test@example.com',
            Reason_for_implant__c = 'Test Reason',
            Implant_Hospital_Phone__c = '1231231234',
            Corrective_Hospital_Name__c = 'Test Hospital',
            Mobile__c = '3213213210',
            Deceased_State__c = 'None',
            Was_there_a_removal_surgery__c = 'No',
            Corrective_Hospital_Address__c = '123 Test St',
            Qualifier_Recording__c = 'Test Recording',
            Gender__c = 'Male',
            Street__c = '456 Test Ave',
            Emergency_contact_name__c = 'Jane Doe',
            Emergency_contact_relationship__c = 'Spouse',
            When_last_seen_doctor_regarding_mesh__c = Date.today().addDays(-60),
            How_long_were_you_hospitalized_for__c = '3 days',
            Calling_for_yourself_or_someone_else__c = 'Myself',
            Name_of_Claimant_if_calling_for_someone__c = 'N/A',
            Implant_Hospital_Address__c = '789 Test Blvd',
            Secondary_hospital_address__c = '101 Test Rd',
            Phone__c = '5555555555',
            Date_Deceased__c = null,
            Willing_to_provide_copy_of_med_records__c = 'Yes',
            Date_received_revision_or_removal__c = '03/12/2018',
            Zip_Code__c = '12345',
            Date_Diagnosed_Injury_Date__c = '01/02/2015',
            Implant_Hospital_Name__c = 'Test Implant Hospital',
            Email__c = 'john.doe@example.com',
            How_many_surgeries_has_the_IP_had__c = '2',
            State__c = 'CA',
            Salesforce_Response__c = '12345'
        );
        insert client;
    }
    
    @isTest
    static void testCampaignBPBardPowerPortCatheterSuccess() {
        // Mock the API response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(true, 'success', '12345'));
        
        // Retrieve the mock Client__c record
        Client__c client = [SELECT Id FROM Client__c LIMIT 1];
        
        // Call the method to be tested
        Test.startTest();
        BroughtonCampaignBardCatheter.campaignBPBardPowerPortCatheter(new List<Id>{ client.Id });
        Test.stopTest();
        
        // Verify the expected outcomes
        Client__c updatedClient = [SELECT Salesforce_Response__c FROM Client__c WHERE Id = :client.Id];
        System.assertEquals(
            '12345',
            updatedClient.Salesforce_Response__c,
            'Salesforce_Response__c should be 12345'
        );
    }
    
    @isTest
    static void testCampaignBPBardPowerPortCatheterErrorCode() {
        // Mock the API response with an error code
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(false, 'errorCode', null));
        
        // Retrieve the mock Client__c record
        Client__c client = [SELECT Id FROM Client__c LIMIT 1];
        
        // Call the method to be tested
        Test.startTest();
        String result = BroughtonCampaignBardCatheter.campaignBPBardPowerportCatheterProcess(client.Id);
        Test.stopTest();
        
        // Verify the expected outcomes
        System.assert(result.contains('errorCode'), 'Result should contain errorCode');
    }
    
    @isTest
    static void testCampaignBPBardPowerPortCatheterNoSuccessField() {
        // Mock the API response without a success field
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(false, null, null));
        
        // Retrieve the mock Client__c record
        Client__c client = [SELECT Id FROM Client__c LIMIT 1];
        
        // Call the method to be tested
        Test.startTest();
        String result = BroughtonCampaignBardCatheter.campaignBPBardPowerportCatheterProcess(client.Id);
        Test.stopTest();
        
        // Verify the expected outcomes
        System.assert(
            result.contains('success not received'),
            'Result should contain success not received'
        );
    }
    
    @isTest
    static void testCampaignBPBardPowerPortCatheterSuccessNotTrue() {
        // Mock the API response with success field not equal to 'true'
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(false, 'success', 'false'));
        
        // Retrieve the mock Client__c record
        Client__c client = [SELECT Id FROM Client__c LIMIT 1];
        
        // Call the method to be tested
        Test.startTest();
        String result = BroughtonCampaignBardCatheter.campaignBPBardPowerportCatheterProcess(client.Id);
        Test.stopTest();
        
        // Verify the expected outcomes
        System.assert(
            result.contains('Success is not True'),
            'Result should contain Success is not True'
        );
    }
    
    @isTest
    static void testCampaignBPBardPowerPortCatheterIntakeId() {
        // Mock the API response with an IntakeId
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(true, 'IntakeId', '12345'));
        
        // Retrieve the mock Client__c record
        Client__c client = [SELECT Id FROM Client__c LIMIT 1];
        
        // Call the method to be tested
        Test.startTest();
        String result = BroughtonCampaignBardCatheter.campaignBPBardPowerportCatheterProcess(client.Id);
        Test.stopTest();
        
        // Verify the expected outcomes
        Client__c updatedClient = [SELECT Salesforce_Response__c FROM Client__c WHERE Id = :client.Id];
        System.assertEquals('12345', updatedClient.Salesforce_Response__c, 'Salesforce_Response__c should be 12345');
        
        // Verify that the API logs were inserted
        List<Api_Log__c> apiLogs = [SELECT Id FROM Api_Log__c];
        System.assert(apiLogs.size() > 0, 'API logs should be inserted');
    }
    
    // Mock HTTP response generator class
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        private Boolean isSuccess;
        private String key;
        private String value;
        
        public MockHttpResponseGenerator(Boolean isSuccess, String key, String value) {
            this.isSuccess = isSuccess;
            this.key = key;
            this.value = value;
        }
        
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            if (isSuccess) {
                res.setStatusCode(200);
                res.setBody('{"' + key + '": "' + value + '"}');
            } else {
                res.setStatusCode(400);
                res.setBody('{"' + key + '": "' + value + '"}');
            }
            return res;
        }
    }
}