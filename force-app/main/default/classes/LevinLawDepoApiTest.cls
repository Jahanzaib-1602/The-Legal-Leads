@isTest
public class LevinLawDepoApiTest {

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
            testClients.add(new Client__c(Name = 'Test Client ' + i, First_Name__c = 'Test' + i, Last_Name__c = 'Client' + i, 
            Phone__c = '323000000' + i, Mobile__c = '310000000' + i, 
            Email__c = 'test.client' + i + '@gmail.com', 
            Street__c = '0000 ' + i + ' Street', 
            City__c = 'Inglewood', State__c = 'CA', Zip_Code__c ='9000' + i, 
            Best_Contact_Time__c = i + ':00pm'));
        }
       
        insert testClients;
    }

    // Creating leads Test
    @isTest
    static void testLevinLawLeadCreation() {
        // Query the clients
        List<Client__c> clients = [SELECT Name, First_Name__c, Last_Name__c, Phone__c, Mobile__c, Email__c, Street__c, City__c, State__c, Zip_Code__c, Best_Contact_Time__c FROM Client__c];
		
        // Assert the number of clients
        System.assertEquals(10, clients.size(), 'Ten clients should be created.');
    }
    
   	@isTest
    static void testLevinLawLeadEmail() {
        // Query the clients
        List<Client__c> clients = [SELECT Email__c FROM Client__c];
        // Define a regex pattern for a basic email format
        String emailPattern = '^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$';
		
        Boolean isValidEmailFormat = Pattern.matches(emailPattern, clients[0].Email__c);
        // Assert that the email format is valid
        System.assert(isValidEmailFormat, 'Email format is invalid: ' + clients[0].Email__c);
    }
    
    
    @isTest
    static void testCampaignLevinLawFuture() {
        Test.setMock(HttpCalloutMock.class, new Mock());
        List<Id> clientIds = new List<Id>();
        List<Client__c> clients = [SELECT Id, Name FROM Client__c LIMIT 1];
        
        for(Client__c client : clients) {
            clientIds.add(client.Id);
        }
        Test.startTest();
        LevinLawDepoApi.campaignLevinLawDepo(clientIds);
        Test.stopTest();
        
        // Additional assertions for request validation
        // For example, if you're testing that the correct endpoint was hit, you can check the request:
    }
}