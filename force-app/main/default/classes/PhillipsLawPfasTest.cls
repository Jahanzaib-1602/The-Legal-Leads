@isTest
public class PhillipsLawPfasTest {

    private class Mock implements HttpCalloutMock
    {       
        public HTTPResponse respond(HTTPRequest request)
        {     
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody('{"success": true,"intakeId": "a01Ui000008uYATIA2"}');
            return res;
        }
    }

    @testSetup
    public static void setup()
    {
        Integer X = 10;
        // store test clients
        List<Client__c> testClients = new List<Client__c>();
        
        // create X number of records to test, Modify var X to Increase or Decrease
        for (Integer i = 1; i <= X; i++) {
            testClients.add(new Client__c(First_Name__c = 'Test' + i, Last_Name__c = 'Client' + i,
                 						  Email__c = 'test.client' + i + '@test.com', Phone__c = '323000000' + i,
                                         Best_Contact_Method__c = 'Email', State_of_Accident__c = 'AZ'));
        }
       
        insert testClients;
    }

    // Creating leads Test
    @isTest
    static void testPhillipsLawLeadCreation() {
        // Query the clients
        List<Client__c> clients = [SELECT Phone__c, Received_Treatment__c, Best_Contact_Time__c, Where_was_the_injured_party_exposed__c, 
        Emergency_contact_relationship__c, Qualifier_Recording__c, Calling_for_yourself_or_someone_else__c, Where_diagnosed_name__c, 
        Deceased_State__c, How_long_was_IP_exposed__c, Type_of_treatment_received__c, City__c, When_last_exposed_used__c, Zip_Code__c, 
        Relationship_to_the_Deceased__c, Date_Diagnosed_Injury_Date__c, Where_treated_address__c, Where_diagnosed_phone__c, 
        Proof_of_Residency_in_Specific_ZIP_Code__c, Email__c, Gender__c, Where_diagnosed_address__c, State__c, Diagnosis__c, 
        Street__c, Name, Age_at_Signup__c, Name_of_Medical_Provider_Doctor__c, Emergency_contact_phone__c, 
        Name_of_Claimant_if_calling_for_someone__c, Emergency_contact_name__c, Birth_Date__c, Date_Deceased__c, 
        Treatment_Date_s__c, Where_treated_name__c, Age_at_Diagnosis__c, Notes__c, When_1st_exposed_used__c, Where_treated_phone__c, 
        Best_Contact_Method__c, State_of_Accident__c FROM Client__c];
		
        // Assert the number of clients
        System.assertEquals(10, clients.size(), 'Ten clients should be created.');
    }
        
    @isTest
    static void testCampaignPhillipsLawFuture() {
        Test.setMock(HttpCalloutMock.class, new Mock());
        List<Id> clientIds = new List<Id>();
        List<Client__c> clients = [SELECT Id, Name FROM Client__c LIMIT 1];
        
        for(Client__c client : clients) {
            clientIds.add(client.Id);
        }
        Test.startTest();
        PhillipsLawPfas.campaignPhillips(clientIds);
        Test.stopTest();
        
        // Additional assertions for request validation
        // For example, if you're testing that the correct endpoint was hit, you can check the request:
    }
}