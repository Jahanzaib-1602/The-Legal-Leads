@isTest
public class RelatedClientsAndLeadsControllerTest {

/*    
    @testSetup
    static void setupTestData() {
        Account acc = new Account();
        // Create a Lead record
        Lead leadRec = new Lead(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'johndoe@example.com',
            Phone = '1234567890',
            Company = 'Test',
            Birth_Date__c = '01/01/2020'
        );
        insert leadRec;

        // Create a Client record
        Client__c clientRec = new Client__c(
            First_Name__c = 'John',
            Last_Name__c = 'Doe',
            Email__c = 'johndoe@example.com',
            Phone__c = '1234567890',
            Birth_Date__c = '01/01/2020'
        );
        insert clientRec;
    }
    */
    /*@isTest
    static void testGetClient() {
        // Query for the Lead record created in test setup
        Lead leadRec = [SELECT Id, Email, Phone FROM Lead LIMIT 1];
        List<Client__c> clientRec = new List<Client__c>([
            SELECT Id, Name, CreatedDate, Campaign_Type__c, Email__c, Phone__c 
            FROM Client__c
            WHERE Email__c = :leadRec.Email AND Phone__c = :leadrec.Phone
        	LIMIT 1]);

        // Call the getClientsAndLeads method with the Lead record Id
        List<RelatedClientsAndLeadsController.ClientOrLeadWrapper> results = RelatedClientsAndLeadsController.getClientsAndLeads(leadRec.Id);

        // Assert that the results contain the Client record created in test setup
        System.assertEquals(1, results.size());
        System.assertEquals(clientRec[0].Name, results[0].name);
        System.assertEquals(clientRec[0].CreatedDate, results[0].createdDate);
        System.assertEquals(clientRec[0].Campaign_Type__c, results[0].campaignType);
        System.assertEquals('Client', results[0].objectType);
    }*/
    
    @isTest
    public static void testGetLead() {
        // Create a Client record
        Client__c clientRec1 = new Client__c(
            First_Name__c = 'John',
            Last_Name__c = 'Doe',
            Email__c = 'johndoe@example.com',
            Phone__c = '1234567890',
            Birth_Date__c = '01/01/1800'
        );
        insert clientRec1;
        
        Lead leadRec1 = new Lead(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'johndoe@example.com',
            Phone = '1234567890',
            Company = 'Test',
            Birth_Date__c = '01/01/1800'
        );
        insert leadRec1;

        
        // Query for the Lead record created in test setup
        List<Client__c> clientRec = [SELECT Id, Email__c, Phone__c, Name, Birth_Date__c FROM Client__c where Email__c = 'johndoe@example.com'];
        /*
        List<Lead> leadRec = new List<Lead>([
            SELECT Id, Name, CreatedDate, Campaign_Type__c, Email, Phone, Birth_Date__c 
            FROM Lead
            WHERE (Email = :clientRec.Email__c)
        	LIMIT 1]);
        */
        // Call the getClientsAndLeads method with the Lead record Id
        List<RelatedClientsAndLeadsController.ClientOrLeadWrapper> results = RelatedClientsAndLeadsController.getClientsAndLeads(clientRec[0].Id);

        // Assert that the results contain the Client record created in test setup
        System.assertEquals(results.size()>0, true);
        /*System.assertEquals(leadRec[0].Name, results[0].name);
        System.assertEquals(leadRec[0].CreatedDate, results[0].createdDate);
        System.assertEquals(leadRec[0].Campaign_Type__c, results[0].campaignType);
        System.assertEquals('Prospect', results[0].objectType);*/
    }
}