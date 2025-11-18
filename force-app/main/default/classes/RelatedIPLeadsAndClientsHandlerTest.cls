/**
* @File Name : RelatedIPLeadsAndClientsHandlerTest.cls
* @Description : Related IP Leads and Clients Handler Test class
* @Author : Shrey Patel
* @Last Modified By : Shrey Patel
* @Last Modified On : September 4, 2024
* @Modification Log : 
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 4, 2024 |   | Initial Version
**/
@isTest
public class RelatedIPLeadsAndClientsHandlerTest {
	 @isTest
    public static void testGetLead() {
        // Create a Client record
        Client__c clientRec1 = new Client__c(
            First_Name__c = 'John',
            Last_Name__c = 'Doe',
            Email__c = 'johndoe@example.com',
            Phone__c = '1234567890',
            Birth_Date__c = '01/01/1800',
			IP_ADDRESS__c = 'test'

        );
        insert clientRec1;
        
        Lead leadRec1 = new Lead(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'johndoe@example.com',
            Phone = '1234567890',
            Company = 'Test',
            Birth_Date__c = '01/01/1800',
			IP_ADDRESS__c = 'test'
        );
        insert leadRec1;

        
        // Query for the Lead record created in test setup
        List<Client__c> clientRec = [SELECT Id, Email__c, Phone__c, Name, Birth_Date__c FROM Client__c where Email__c = 'johndoe@example.com'];
        
        List<RelatedIPLeadsAndClientsHandler.ClientOrLeadWrapper> results = RelatedIPLeadsAndClientsHandler.getClientsAndLeads(clientRec[0].Id, 'Client__c');
        List<RelatedIPLeadsAndClientsHandler.ClientOrLeadWrapper> results1 = RelatedIPLeadsAndClientsHandler.getClientsAndLeads(leadRec1.Id, 'Lead');
        System.assertEquals(results.size()>0, true);
		System.assertEquals(results1.size()>0, true);
    }

	 @isTest
    public static void testCheckRelatedIP() {
        // Create Lead records with the same IP address
        Lead leadRec1 = new Lead(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'johndoe@example.com',
            Phone = '1234567890',
            Company = 'Test',
            IP_ADDRESS__c = '192.168.1.1'
        );
        insert leadRec1;

        Lead leadRec2 = new Lead(
            FirstName = 'Jane',
            LastName = 'Smith',
            Email = 'janesmith@example.com',
            Phone = '0987654321',
            Company = 'Test',
            IP_ADDRESS__c = '192.168.1.1'
        );
        insert leadRec2;

        // Call the invocable method
        List<Boolean> result = RelatedIPLeadsAndClientsHandler.checkRelatedIP(new List<Id>{leadRec1.Id});
        
        // Assert that the result is true since there are related leads with the same IP
        System.assertEquals(result.size(), 1);
        System.assertEquals(result[0], true);
    }

    @isTest
    public static void testCheckRelatedIP_NoMatch() {
        // Create a Lead record with a unique IP address
        Lead leadRec1 = new Lead(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'johndoe@example.com',
            Phone = '1234567890',
            Company = 'Test',
            IP_ADDRESS__c = '192.168.2.1'
        );
        insert leadRec1;

        // Call the invocable method
        List<Boolean> result = RelatedIPLeadsAndClientsHandler.checkRelatedIP(new List<Id>{leadRec1.Id});
        
        // Assert that the result is false since there are no related leads with the same IP
        System.assertEquals(result.size(), 1);
        System.assertEquals(result[0], false);
    }
}