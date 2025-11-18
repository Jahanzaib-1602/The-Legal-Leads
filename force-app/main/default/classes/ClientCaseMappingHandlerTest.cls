@isTest
public class ClientCaseMappingHandlerTest {

    @isTest
    static void testUpdateClientsReplacement() {
        Client__c testClient = new Client__c(
        	Name = 'Test'
        );
        insert testClient;
        
        // Create test data
        Case testCase = new Case(
            Subject = 'Test Case',
            Reason__c = 'REPLACEMENT REQUESTS',
            Lead_Name__c = testClient.Id
        );
        insert testCase;

        // Set up the trigger context
        List<Case> newCases = new List<Case>{testCase};
        
        Test.startTest();
        ClientCaseMappingHandler.UpdateClients(newCases);
        Test.stopTest();

    }

}