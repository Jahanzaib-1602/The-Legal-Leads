@isTest
public class AdwireApiCatheterCampaignTest {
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
            Street__c = '123 Main St',
            City__c = 'Test City',
            State__c = 'CA',
            Zip_Code__c = '12345',
            Date_received_Implant__c = '05/27/2021',
            Type_of_implant__c = 'BardPort',
            Implant_injury__c = 'Break',
            // Reason_for_prescription__c = 'Prescription Reason1',
            Complications_due_to_implant__c = 'Death',
            Date_Diagnosed_Injury_Date__c = '05/12/2021',
            Type_of_treatment_received__c = 'Hysterectomy',
            Treatment_Date_s__c = '06/10/2021',
            How_long_were_you_hospitalized_for__c = '5 months',
            When_did_you_know_causes_cancer__c = '05/19/2021',
            Notes__c = 'Test Case Notes  Number 1'
        );        
        
        Client__c testClient2 = new Client__c(
            Name = 'Test Client2',
            Phone__c = '0000000000',
            Email__c = 'test2@example.com',
            Street__c = '111 Second St',
            City__c = 'Test City',
            State__c = 'CA',
            Zip_Code__c = '91033',
            Date_received_Implant__c = '05/27/2022',
            Type_of_implant__c = 'BardPort',
            Implant_injury__c = 'Break',
            // Reason_for_prescription__c = 'Prescription Reason',
            Complications_due_to_implant__c = 'Death',
            Date_Diagnosed_Injury_Date__c = '05/12/2022',
            Type_of_treatment_received__c = 'Hysterectomy',
            Treatment_Date_s__c = '06/10/2022',
            How_long_were_you_hospitalized_for__c = '2 months',
            When_did_you_know_causes_cancer__c = '05/19/2022',
            Notes__c = 'Test Case Notes Number 2'
        );  
        clientIds.add(testClient.Id);
        clientIds.add(testClient2.Id);
        
        Test.startTest();
        AdwireApiCatheterCampaign.adwireSendFuture(clientIds);
        // system.debug('This is the response from adwiresendrelay' + response);
        Test.stopTest();

    }
}