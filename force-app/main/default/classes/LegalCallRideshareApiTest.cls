@isTest
public class LegalCallRideshareApiTest {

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
        Integer X = 5;
        // store test clients
        List<Client__c> testClients = new List<Client__c>();
        
        // create X number of records to test, Modify var X to Increase or Decrease
        for (Integer i = 1; i <= X; i++) {
            testClients.add(new Client__c(First_Name__c = 'Test' + i, Last_Name__c = 'Client' + i, 
            Phone__c = '323000000' + i, Email__c = 'test.client' + i + '@gmail.com', DOB_Of_Caller__c = Date.newInstance(1996, 10, 24), Street__c = '0000 ' + i + ' Street', 
            City__c = 'Inglewood', State__c = 'CA', Zip_Code__c ='9000' + i, Date_of_incident__c = Date.newInstance(2007, 02, 24), Verification_ID__c='https://cert.trustedform.com/0dbb36926c9c3c3c84acac666564b390e4716388' ));
        }
       
        insert testClients;
    }

    // Creating leads Test
    @isTest
    static void testLegalCallRideshareLeadCreation() {
        // Query the clients
        List<Client__c> clients = [SELECT First_Name__c, Last_Name__c, Phone__c, Email__c, DOB_Of_Caller__c, Street__c, City__c, State__c, Zip_Code__c, Date_of_incident__c, Verification_ID__c FROM Client__c];
		
        // Assert the number of clients
        System.assertEquals(5, clients.size(), 'Five clients should be created.');
    }
    
    @isTest
    static void testLegalCallRideshareApiFuture() {
        Test.setMock(HttpCalloutMock.class, new Mock());
        List<Id> clientIds = new List<Id>();
        List<Client__c> clients = [SELECT Id, Name FROM Client__c LIMIT 1];
        
        for(Client__c client : clients) {
            clientIds.add(client.Id);
        }
        Test.startTest();
        LegalCallRideshareApi.campaignLegalLawRideshare(clientIds);
        Test.stopTest();
        
        // Additional assertions for request validation
        // For example, if you're testing that the correct endpoint was hit, you can check the request:
    }
}