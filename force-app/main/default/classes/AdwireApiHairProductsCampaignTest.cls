@isTest
public class AdwireApiHairProductsCampaignTest{
	@isTest
    static void testAdwireSend() {
        // Create test data as needed
        Account testAccount = new Account(Name = 'Test Account');
        // Insert testAccount;
		insert testAccount;
        
        // Create a list of Ids to simulate the clientIds
        List<Id> clientIds = new List<Id>();
		Client__c testClient = new Client__c(
            First_Name__c = 'Test',
            Last_Name__c = 'NumberOne',
            Phone__c = '1234567890',
            Email__c = 'test@example.com',
            Zip_Code__c = '12345',
            Type_of_Cancer_Diagnosed_with_Hair_Produ__c = 'Ovarian Cancer'
        );        
        
        Client__c testClient2 = new Client__c(
            Name = 'Test Client2',
            Phone__c = '0000000000',
            Email__c = 'test2@example.com',
            
            Zip_Code__c = '91033',
            Type_of_Cancer_Diagnosed_with_Hair_Produ__c = 'Uterine Cancer'
        );  
        clientIds.add(testClient.Id);
        clientIds.add(testClient2.Id);
        
        Test.startTest();
        AdwireApiCatheterCampaign.adwireSendFuture(clientIds);
        // system.debug('This is the response from adwiresendrelay' + response);
        Test.stopTest();

    }
}